# Session Log — 2026-05-09

## Session 1: 4-part implementation & fix

[11:56] Started session — read CLAUDE.md, SESSION.md, TASK.md, explored codebase structure
[12:04] Task #8 — Added `batch` field to UserModel (fromFirestore, toFirestore, copyWith)
[12:05] Task #3 — Added `batch` param to AuthService.createUserAccount and updateProfile
[12:06] Task #4 — Updated create_student_account.dart: years → Roman numerals I-IV, added batch dropdown (2022-2025)
[12:07] Task #5 — Updated student_profile_page.dart: years → Roman numerals I-IV, added batch dropdown, safe value validation
[12:08] Task #7 — Added batch display in view_student_list_page.dart expanded details
[12:09] Task #2 — Faculty profile: replaced TextFormField for department/designation with DropdownButtonFormField + safe value loading
[12:12] Task #1 — Resource management: added index-building fallback (client-side sort), improved error UI messages
[12:14] Task #6 — DashboardStatsController: faculty counts filtered by uploadedByUid, student counts global
[12:15] Updated Faculty_HomePage to pass uid, Student_HomePage to call without uid
[12:20] Flutter analyze clean — 0 errors, 0 warnings

[DONE] All 4 updates implemented:
1. Student structure: batch field + Roman numeral year across model, creation, profile, student list
2. Faculty profile: department/designation now proper dropdowns with safe value loading
3. Resource management: fallback query when indexes still building, clear error UI
4. Dashboard: faculty sees only their uploads, student sees global counts

## Session 2: Dropdown reactivity, faculty restructure, student list refresh

[12:30] Task #9/#10 — Fixed all dropdowns across student/faculty profile pages: removed post-frame callback override, added ValueKey for reactive rebuild, explicit sync after save
[12:31] Task #9 — Added ValueKey to creation page dropdowns
[12:33] Task #11 — Restructured Faculty homepage: "Resource Upload Center" and "Management Tools" sections
[12:34] Task #13 — Converted student list to real-time Firestore snapshots
[12:38] Flutter analyze clean

[DONE] All 3 fixes:
1. Dropdowns: reactive ValueKey, no post-frame override
2. Faculty homepage: two labeled sections
3. Student list: real-time snapshots

## Session 3: Auth session fix — student list real-time bug

[12:40] Root cause: `FirebaseAuth.createUserWithEmailAndPassword()` in `createUserAccount` silently replaces the faculty's auth session with the new student's session
[12:41] Task #15 — Added credential storage + re-auth in AuthService: save faculty email/password on login, re-authenticate after student creation, clear on logout
[12:42] Task #14 — Guarded student list snapshot listener: waits for valid faculty UID before querying, uses reactive `currentUser` listen
[12:45] Flutter analyze clean — 0 errors, 0 warnings

[DONE] Auth session fix:
1. AuthService stores creator credentials, re-auths after account creation
2. Student list waits for valid UID before starting listener
3. Faculty stays logged in — no logout/login required after creating students
