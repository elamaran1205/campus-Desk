# Campus Desk — Full Project Analysis

> **Project Name:** academic_project  
> **Package:** `com.example.academic_project`  
> **Firebase Project:** `campusdesk-3ad42`  
> **Platforms:** Android (primary), iOS, Web, Linux, macOS, Windows  
> **State Management:** GetX  
> **Backend:** Firebase (Firestore + Storage)  
> **SDK:** Dart `^3.10.1` / Flutter  

---

## 1. Architecture Overview

Campus Desk is a **dual-role academic resource management app** with two distinct portals:

| Role     | Capability                                      |
|----------|--------------------------------------------------|
| **Faculty** | Upload & manage academic resources             |
| **Student** | Browse, view, filter, and download resources    |

The app follows a **module-based folder structure** under `lib/`:

```
lib/
├── main.dart                          # App entry point
├── SplashScreen_Modules/              # Onboarding & auth
├── Faculty_Modules/                   # Faculty upload screens
│   ├── Add_Circular/
│   ├── Add_LabManual/
│   ├── Add_Lost_and_Found/
│   ├── Add_QustionPaper_Modules/
│   ├── Add_SubjectMaterial/
│   └── HomePage_Modules/
├── Student_Modules/                   # Student browse screens
│   ├── Circulars/
│   ├── Common/
│   ├── home_Page_Modules/
│   ├── Lab_Manuals/
│   ├── Lost_and_Found/
│   ├── Question_Papers/
│   └── Subject_Materials/
└── Utils/                             # Shared UI & theme
    ├── app_theme.dart
    ├── myColors.dart
    └── widgets/
```

---

## 2. Entry Point & Navigation (`main.dart`)

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();          // 🔥 Firebase init
  runApp(const MainApp());
}
```

- Uses `GetMaterialApp` (GetX) with Cupertino transitions (260ms).
- Theme is built via `buildAppTheme()` using Material 3 with a custom `ColorScheme`.
- Initial route: `SplashScreen`.

---

## 3. Splash & Authentication Flow

### 3.1 SplashScreen
- Displays a school icon with a `LinearProgressIndicator`.
- After **4 seconds**, auto-navigates to `UserType` page.
- Uses `AnimatedOpacity` + `AnimatedSlide` for a fade-in entrance.

### 3.2 UserType (Role Selector)
- Two gradient cards: **Faculty** (indigo) and **Student** (orange).
- Tapping navigates to the respective login page via `Get.to()`.

### 3.3 Faculty Login (`FacultyLoginPage`)
- Fields: **Phone Number**, **Password**, **Access ID**.
- **No actual authentication** — `_onLogin()` simply calls `Get.to(FacultyHomepage())` if form validates.
- "Change Password" shows a snackbar placeholder.

### 3.4 Student Login (`StudentLoginPage`)
- Identical structure to Faculty login.
- Password label says "Password (Register Number)".
- Also **no real authentication** — navigates directly to `StudentHomepage`.

> ⚠️ **Note:** Authentication is not implemented. Login is a UI-only placeholder.

---

## 4. Faculty Module (Content Upload)

Each faculty upload module follows the same **MVC-like pattern** using GetX:
- **View:** StatefulWidget with form fields + file picker
- **Controller:** GetX controller handling file selection, Firebase upload logic
- **File picker:** `file_picker` package (PDF/images depending on module)

### 4.1 Faculty HomePage (`Faculty_Homepage`)
- AppBar with indigo gradient + hamburger menu for drawer.
- Greeting card with `AppSearchField` to filter modules.
- **GridView** of 5 `SubjectCard` widgets (same cards as student but with "Add" actions):

| Card Title              | Navigates To                          |
|-------------------------|---------------------------------------|
| Lab Manuals             | `AddLabmanualHomepage`                |
| Subject Materials/Notes | `AddSubjectmaterialHomepage`          |
| Question Papers         | `AddQuestionPaperHomePage`            |
| Circular                | `AddCircularHomePage`                 |
| Lost & Find             | `AddLostAndFoundHomePage`             |

### 4.2 Add Circular
- **Controller:** `AddCircularController`
- **Fields:** Title, Description, Department (dropdown), Year
- **File:** PDF or Image (JPG/PNG)
- **Firestore Collection:** `circulars`
- **Storage Path:** `circulars/{department}/{title}/{filename}`
- **Firestore Document:**
  ```json
  {
    "title", "description", "department", "year",
    "file": { "name", "url", "type" },
    "createdAt": serverTimestamp
  }
  ```

### 4.3 Add Lab Manual
- **Controller:** `AddLabManualController`
- **Fields:** Staff Name, Department, Semester (I-VIII), Year, Lab Manual Name, Subject Code
- **Optional:** Reference Link Name + Reference Link URL
- **File:** PDF only
- **Firestore Collection:** `lab_manuals`
- **Storage Path:** `lab_manuals/{department}/{manualName}/{filename}`

### 4.4 Add Subject Material
- **Controller:** `AddSubjectMaterialController`
- **Fields:** Staff Name, Department, Semester (I-VI), Year, Subject Material Name, Subject Code
- **Optional:** Reference Link Name + Reference Link URL
- **File:** PDF only
- **Firestore Collection:** `subject_material`
- **Storage Path:** `subject_materials/{department}/{materialName}/{filename}`

### 4.5 Add Question Paper
- **Controller:** `AddQuestionPaperController`
- **Fields:** Staff Name, Department, Semester (I-VI), Year, Question Paper Title, Subject Code
- **Optional:** Reference Link Name + Reference Link URL
- **File:** PDF or Image (JPG/PNG)
- **Firestore Collection:** `question_papers`
- **Storage Path:** `question_papers/{department}/{title}/{filename}`

### 4.6 Add Lost & Found
- **Controller:** `AddLostAndFoundController`
- **Fields:** Staff Name, Report Centre, Description
- **File:** Image only (JPG/PNG)
- **Firestore Collection:** `lost_and_found`
- **Storage Path:** `lost_and_found/{reportCentre}/{staffName}/{filename}`

### 4.7 Faculty Drawer
- Gradient header with "Campus Desk" branding.
- Menu items: Home, Favorites, Help, User Guide.
- Version label at bottom.

---

## 5. Student Module (Content Browsing)

Each student module follows a consistent **MVVM-like pattern**:
- **Model:** Plain Dart class with `fromFirestore()` factory
- **Controller:** GetX controller fetching from Firestore, managing filters
- **View:** StatelessWidget with search bar, filter dropdowns, and list

### 5.1 Student HomePage (`Student_Homepage`)
- AppBar with orange gradient + hamburger menu.
- Greeting card with search field.
- **GridView** of 5 `SubjectCard` widgets:

| Card Title              | Navigates To                          |
|-------------------------|---------------------------------------|
| Lab Manuals             | `LabmanualHomepage`                   |
| Subject Materials/Notes | `SubjectMaterialHomePage`             |
| Question Papers         | `QuestionPaperHomePage`               |
| Circular                | `CircularsHomePage`                   |
| Lost & Find             | `LostAndFoundPage`                    |

### 5.2 Circulars (Student View)
- **Model:** `CircularModel` — id, title, description, department, year, fileName, fileUrl, fileType
- **Controller:** `ControllerCirculars`
  - Fetches from `circulars` collection, ordered by `createdAt` descending.
  - Filters: Year (dropdown), Department (dropdown), Search (by title).
- **Detail Page:** `CircularDetailPage`
  - Shows info cards (Title, Department, Year, Description).
  - **View** button → `FileViewerPage` (PDF/image viewer).
  - **Download** button → uses `Dio` + `permission_handler` to save locally.

### 5.3 Lab Manuals (Student View)
- **Model:** `LabManualModel` — staffName, department, semester, year, labManualName, subjectCode, referenceName, referenceUrl, pdfName, pdfUrl
- **Controller:** `LabManualStudentController`
  - Fetches from `lab_manuals` collection.
  - Filters: Year, Department, Search.
- **Detail Page:** `LabManualDetailPage`
  - Shows info cards + optional reference link (opens via `url_launcher`).
  - View/Download PDF.

### 5.4 Subject Materials (Student View)
- **Model:** `SubjectMaterialModel` — same structure as LabManual
- **Controller:** `ControllerSubjectmaterial`
  - Fetches from `subject_material` collection.
- **Detail Page:** `SubjectMaterialDetailPage` — identical pattern.

### 5.5 Question Papers (Student View)
- **Model:** `QuestionPaperModel` — includes fileType (pdf/image)
- **Controller:** `ControllerQuestionPapers`
  - Fetches from `question_papers` collection.
- **Detail Page:** `QuestionPaperDetailPage` — view/download with file type detection.

### 5.6 Lost & Found (Student View)
- **Model:** `LostAndFoundModel` — staffName, description, reportCentre, imageName, imageUrl, createdAt
- **Controller:** `ControllerLostAndFound`
  - Fetches from `lost_and_found` collection.
  - No filters — displays all posts in a feed.
- **UI:** Instagram-style card with circular avatar header, square image, description, and report centre location.

### 5.7 Student Drawer
- Orange gradient header.
- Same menu items as faculty drawer.

---

## 6. Common Components

### 6.1 File Viewer (`file_viewer_page.dart`)
- Uses `syncfusion_flutter_pdfviewer` (`SfPdfViewer.network`) for PDFs.
- Uses `InteractiveViewer` + `Image.network` for images.
- Auto-detects file type from `fileType` parameter or URL extension.

### 6.2 Subject Model & Card
- **`Subject`** model: title, subtitle, imagePath, info, gradient, ontap callback.
- **`SubjectCard`**: Gradient card with asset image, title, subtitle. Uses `Hero` for shared element transitions and `AppPressable` for press animation.

---

## 7. Firebase Integration

### 7.1 Firebase Services Used

| Service              | Package              | Version  |
|----------------------|----------------------|----------|
| Firebase Core        | `firebase_core`      | ^4.3.0   |
| Cloud Firestore      | `cloud_firestore`    | ^6.1.1   |
| Firebase Storage     | `firebase_storage`   | ^13.0.5  |

### 7.2 Firestore Collections

| Collection           | Written By     | Read By        | Document Fields                                                                 |
|----------------------|----------------|----------------|---------------------------------------------------------------------------------|
| `circulars`          | Faculty        | Student        | title, description, department, year, file{name,url,type}, createdAt            |
| `lab_manuals`        | Faculty        | Student        | staffName, department, semester, year, labManualName, subjectCode, referenceLinkName, referenceLink, pdf{name,url}, createdAt |
| `subject_material`   | Faculty        | Student        | staffName, department, semester, year, subjectMaterialName, subjectCode, referenceLinkName, referenceLink, pdf{name,url}, createdAt |
| `question_papers`    | Faculty        | Student        | staffName, department, semester, year, questionPaperTitle, subjectCode, referenceLinkName, referenceLink, file{name,url,type}, createdAt |
| `lost_and_found`     | Faculty        | Student        | staffName, description, reportCentre, image{name,url,type}, createdAt           |

### 7.3 Firebase Storage Structure

```
/circulars/{department}/{title}/{filename}
/lab_manuals/{department}/{manualName}/{filename}
/subject_materials/{department}/{materialName}/{filename}
/question_papers/{department}/{title}/{filename}
/lost_and_found/{reportCentre}/{staffName}/{filename}
```

### 7.4 Upload Pattern (All Faculty Controllers)
1. User picks file via `FilePicker`.
2. File path is sanitized using a `safe()` helper (removes special chars, replaces spaces with underscores).
3. File is uploaded to Firebase Storage via `ref.putFile()`.
4. Download URL is retrieved via `ref.getDownloadURL()`.
5. A Firestore document is created with metadata + file URL.
6. On success, navigates back to `FacultyHomepage`.

### 7.5 Read Pattern (All Student Controllers)
1. On `onInit()`, fetches all documents from the collection, ordered by `createdAt` descending.
2. Stores in a reactive `RxList`.
3. `applyFilters()` method filters by year, department, and search query.
4. UI observes the filtered list via `Obx()`.

### 7.6 Firebase Configuration
- **Project ID:** `campusdesk-3ad42`
- **Storage Bucket:** `campusdesk-3ad42.firebasestorage.app`
- **Android Package:** `com.example.academic_project`
- **Google Services:** `android/app/google-services.json` (GMS plugin applied in `build.gradle.kts`)

---

## 8. Dependencies (pubspec.yaml)

| Package                          | Version   | Purpose                                    |
|----------------------------------|-----------|--------------------------------------------|
| `get`                            | ^4.7.3    | State management, navigation, dependency injection |
| `fluttertoast`                   | ^8.2.4    | Toast notifications (declared but not widely used) |
| `file_picker`                    | ^10.3.8   | File selection from device storage         |
| `firebase_core`                  | ^4.3.0    | Firebase initialization                    |
| `cloud_firestore`                | ^6.1.1    | NoSQL database for metadata                |
| `firebase_storage`               | ^13.0.5   | Cloud file storage for PDFs/images         |
| `url_launcher`                   | ^6.3.2    | Open reference links in browser            |
| `dio`                            | ^5.9.0    | HTTP client for file downloads             |
| `path_provider`                  | ^2.1.5    | Local file system paths for downloads      |
| `permission_handler`             | ^12.0.1   | Storage permission for saving files        |
| `syncfusion_flutter_pdfviewer`   | ^30.1.40  | In-app PDF viewing                         |

---

## 9. UI/UX Design System

### 9.1 Color Palette (`myColors.dart`)

| Token          | Color     | Hex       |
|----------------|-----------|-----------|
| `background`   | Off-white | `#F7F8FA` |
| `primary`      | Indigo    | `#3F51B5` |
| `primaryLight` | Light indigo | `#757DE8` |
| `accent`       | Green     | `#4CAF50` |
| `textPrimary`  | Near-black| `#1C1C1C` |
| `textSecondary`| Grey      | `#6B6B6B` |
| `surface`      | Light grey| `#E0E0E0` |
| `surface1`     | Lighter grey | `#F1F3F6` |

### 9.2 Theme (`app_theme.dart`)
- Material 3 with `ColorScheme.fromSeed(seedColor: MyColors.primary)`.
- Custom `AppBarTheme`, `CardTheme`, `InputDecorationTheme`, `ElevatedButtonTheme`, `TextTheme`.
- Rounded input fields (radius 14), rounded buttons (radius 16).

### 9.3 Role-Specific Gradients

| Role    | Gradient Colors                          |
|---------|------------------------------------------|
| Faculty | `#1E3C72` → `#2A5298` (dark blue)       |
| Student | `#EF6C00` → `#FFA726` (orange)          |

### 9.4 Shared Widgets (`Utils/widgets/`)

| Widget               | Purpose                                           |
|----------------------|---------------------------------------------------|
| `AppPressable`       | Animated scale-down press effect wrapper          |
| `AppSearchField`     | Search text field with search icon                |
| `AppDropdownField`   | Dropdown with label                               |
| `AppScaffold`        | Reusable scaffold with optional gradient header   |
| `AppSectionCard`     | Card with title + child content                   |
| `SlideFadeIn`        | Staggered slide + fade entrance animation         |
| `AnimatedBodySwitcher` | Wraps `AnimatedSwitcher` for smooth transitions |
| `EmptyState`         | Centered icon + title + subtitle for empty lists  |

---

## 10. Data Flow Summary

```
FACULTY (Upload)                          STUDENT (Browse)
     │                                         │
     │  FilePicker                              │
     ▼                                         │
  [Local File]                                  │
     │                                         │
     ▼                                         │
  Firebase Storage ──── URL ──────────────►    │
     │                                         │
     ▼                                         ▼
  Firestore Doc ──── Real-time ──────────►  GetX Controller
     │                                         │
     │                                         ▼
     │                                     Obx() → UI
     │                                         │
     │                                    ┌────┴────┐
     │                                    │ View    │ Download
     │                                    │ (PDF/   │ (Dio +
     │                                    │  Image) │ permission)
     │                                    └─────────┘
```

---

## 11. Known Gaps & Observations

1. **No Authentication:** Login screens exist but have no Firebase Auth integration. Any user can access any dashboard by filling the form.
2. **No Input Validation on Login:** `_onLogin()` checks `form.validate()` but there are no validators on the text fields — validation always passes.
3. **No Error Handling for Missing Data:** Some detail pages may crash if Firestore fields are missing (though `?? ""` null-coalescing is used in most models).
4. **No Pagination:** All collections fetch all documents at once — not scalable for large datasets.
5. **No Caching/Offline Support:** Firestore's `get()` is used instead of snapshots — no real-time updates or offline persistence.
6. **Lost & Found has no filters** unlike other student modules.
7. **Faculty modules lack semester filter** for Circulars (only department + year).
8. **`fluttertoast`** is declared in pubspec but not used in the codebase (Get.snackbar is used instead).
9. **No web-specific adaptations** despite web platform support in the project.

---

## 12. Build & Run

```bash
# Get dependencies
flutter pub get

# Run on Android
flutter run

# Build APK
flutter build apk

# Build App Bundle
flutter build appbundle
```

> **Note:** `google-services.json` is required for Android Firebase functionality. The file is present at `android/app/google-services.json`.

---

*Document generated from full source code analysis — May 2026*
