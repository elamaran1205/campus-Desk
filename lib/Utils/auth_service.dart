import 'dart:io';
import 'package:academic_project/Utils/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;

  /// Stored creator credentials so we can restore the admin/faculty session
  /// after creating another user via createUserWithEmailAndPassword
  /// (which would otherwise replace the current session).
  String? _creatorEmail;
  String? _creatorPassword;

  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        fetchUserProfile(user.uid);
      } else {
        currentUser.value = null;
        isLoggedIn.value = false;
      }
    });
  }

  Future<void> fetchUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection("users").doc(uid).get();
      if (doc.exists) {
        currentUser.value = UserModel.fromFirestore(doc.data()!, doc.id);
        isLoggedIn.value = true;
      }
    } catch (_) {}
  }

  Future<bool> loginWithEmail(String email, String password) async {
    isLoading.value = true;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Save creator credentials so we can restore this session
      // after creating subordinate accounts (faculty creates student, etc.).
      _creatorEmail = email.trim();
      _creatorPassword = password;
      await fetchUserProfile(cred.user!.uid);
      isLoading.value = false;
      return true;
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      Get.snackbar(
        "Login Failed",
        _friendlyAuthMessage(e.code),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF283593),
        colorText: Colors.white,
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        "Login Failed",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF283593),
        colorText: Colors.white,
      );
      return false;
    }
  }

  /// Creates a Firebase Auth account + Firestore profile.
  /// Returns `{success, error}` where error is null on success.
  ///
  /// IMPORTANT: `createUserWithEmailAndPassword` silently replaces the
  /// current Firebase Auth session.  After the new account is written to
  /// Firestore we immediately re-authenticate as the creator (admin /
  /// faculty) so the caller's session is preserved.
  Future<({bool success, String? error})> createUserAccount({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String role,
    required String department,
    String? designation,
    String? year,
    String? batch,
    String? createdBy,
    String? createdByFacultyUid,
  }) async {
    isLoading.value = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;

      final userModel = UserModel(
        uid: uid,
        name: name,
        email: email.trim(),
        phoneNumber: phoneNumber,
        role: role,
        department: department,
        designation: designation,
        year: year,
        batch: batch,
        createdBy: createdBy,
        createdByFacultyUid: createdByFacultyUid,
      );

      await _firestore
          .collection("users")
          .doc(uid)
          .set(userModel.toFirestore());

      // Restore the creator's session (createUserWithEmailAndPassword
      // replaced it with the newly created user).
      if (_creatorEmail != null && _creatorPassword != null) {
        await _auth.signInWithEmailAndPassword(
          email: _creatorEmail!,
          password: _creatorPassword!,
        );
        // Refresh local state with the creator's Firestore profile.
        await fetchUserProfile(_auth.currentUser!.uid);
      }

      isLoading.value = false;
      return (success: true, error: null);
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      return (success: false, error: _friendlyAuthMessage(e.code));
    } on FirebaseException catch (e) {
      isLoading.value = false;
      return (success: false, error: "Database error: ${e.message}");
    } catch (e) {
      isLoading.value = false;
      return (success: false, error: "Unexpected error: $e");
    }
  }

  /// Maps Firebase Auth error codes to user-friendly messages.
  String _friendlyAuthMessage(String code) {
    switch (code) {
      case "email-already-in-use":
        return "This email is already registered. Try a different email or login.";
      case "weak-password":
        return "Password is too weak. Use at least 6 characters with a mix of letters and numbers.";
      case "invalid-email":
        return "Please enter a valid email address.";
      case "user-not-found":
        return "No account found with this email.";
      case "wrong-password":
        return "Incorrect password. Please try again.";
      case "too-many-requests":
        return "Too many attempts. Please try again later.";
      case "network-request-failed":
        return "Network error. Please check your internet connection.";
      case "invalid-credential":
        return "Invalid email or password. Please try again.";
      default:
        return code.replaceAll("-", " ").capitalizeFirst ?? code;
    }
  }

  /// Updates the current user's profile fields in Firestore and refreshes local state.
  Future<({bool success, String? error})> updateProfile({
    String? name,
    String? phoneNumber,
    String? department,
    String? designation,
    String? year,
    String? batch,
    String? profileImageUrl,
  }) async {
    isLoading.value = true;
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        isLoading.value = false;
        return (success: false, error: "Not authenticated");
      }

      final updates = <String, dynamic>{};
      if (name != null) updates["name"] = name;
      if (phoneNumber != null) updates["phoneNumber"] = phoneNumber;
      if (department != null) updates["department"] = department;
      if (designation != null) updates["designation"] = designation;
      if (year != null) updates["year"] = year;
      if (batch != null) updates["batch"] = batch;
      if (profileImageUrl != null) updates["profileImageUrl"] = profileImageUrl;

      if (updates.isEmpty) {
        isLoading.value = false;
        return (success: true, error: null);
      }

      await _firestore.collection("users").doc(uid).update(updates);

      // Refresh local user model
      final doc = await _firestore.collection("users").doc(uid).get();
      if (doc.exists) {
        currentUser.value = UserModel.fromFirestore(doc.data()!, doc.id);
      }

      isLoading.value = false;
      return (success: true, error: null);
    } on FirebaseException catch (e) {
      isLoading.value = false;
      return (success: false, error: "Database error: ${e.message}");
    } catch (e) {
      isLoading.value = false;
      return (success: false, error: "Unexpected error: $e");
    }
  }

  /// Uploads a profile image to Firebase Storage and returns the download URL.
  Future<({bool success, String? url, String? error})> uploadProfileImage({
    required File imageFile,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        return (success: false, url: null, error: "Not authenticated");
      }

      final ref = _storage.ref("profile_images/$uid.jpg");
      await ref.putFile(imageFile);
      final downloadUrl = await ref.getDownloadURL();

      return (success: true, url: downloadUrl, error: null);
    } on FirebaseException catch (e) {
      return (success: false, url: null, error: "Upload error: ${e.message}");
    } catch (e) {
      return (success: false, url: null, error: "Unexpected error: $e");
    }
  }

  Future<void> logout() async {
    _creatorEmail = null;
    _creatorPassword = null;
    await _auth.signOut();
    currentUser.value = null;
    isLoggedIn.value = false;
  }

  String? get currentUid => _auth.currentUser?.uid;
  String? get currentName => currentUser.value?.name;
  String? get currentEmail => currentUser.value?.email;
  String? get currentPhone => currentUser.value?.phoneNumber;
  String? get currentDepartment => currentUser.value?.department;
  String? get currentRole => currentUser.value?.role;
}
