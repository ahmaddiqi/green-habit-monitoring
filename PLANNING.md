# EcoQuest — Comprehensive Development Plan

> **App Name:** EcoQuest (Green Habit Monitoring NFC)  
> **Status:** Planning Phase  
> **Last Updated:** 2026-05-03  
> **References:** [DESIGN.md](./DESIGN.md) · [mock-ui/](./mock-ui/)

---

## 1. Project Summary

A Flutter app (Android-first) with role-based access:
- **Teacher role** — reads NFC cards, selects eco actions, confirms submissions
- **Student role** — views XP dashboard, habit history, class leaderboard

Two conceptual apps, one Flutter codebase. Role determined at login.

---

## 2. Tech Stack

| Layer | Choice | Reason |
|---|---|---|
| UI | Flutter 3.x | Existing project, cross-platform |
| State | flutter_riverpod | Testable, scales cleanly |
| Navigation | go_router | Type-safe routes, nested nav |
| Backend | Firebase (Firestore + Auth + Functions) | Real-time listeners, easy auth, free tier |
| NFC | flutter_nfc_kit | Best maintained NFC package for Android |
| Fonts | google_fonts | Plus Jakarta Sans + Lexend (from DESIGN.md) |
| Charts | fl_chart | Streak progress bar, leaderboard |
| Calendar | table_calendar | GitHub-style streak heatmap in habit history |
| Notifications | firebase_messaging | Streak broken / bonus milestone push alerts |

---

## 3. Architecture

Feature-based Clean Architecture:

```
lib/
├── app/
│   ├── app.dart              # MaterialApp + theme + router
│   └── router.dart           # go_router all routes
├── core/
│   ├── theme/
│   │   ├── app_colors.dart   # All colors from DESIGN.md
│   │   ├── app_text.dart     # Plus Jakarta Sans + Lexend styles
│   │   └── app_theme.dart    # ThemeData
│   ├── constants/
│   │   └── action_types.dart # Eco action enum + XP values
│   └── firebase/
│       └── firebase_providers.dart
├── features/
│   ├── auth/
│   │   ├── data/auth_repository.dart
│   │   └── presentation/
│   │       └── login_screen.dart
│   ├── teacher/
│   │   ├── data/
│   │   │   └── tap_repository.dart
│   │   └── presentation/
│   │       ├── select_action_screen.dart   # Mock: select_action
│   │       ├── scan_nfc_screen.dart        # Mock: scan_nfc_card
│   │       └── tap_result_screen.dart      # Mock: tap_success
│   └── student/
│       ├── data/
│       │   ├── student_repository.dart
│       │   └── leaderboard_repository.dart
│       └── presentation/
│           ├── dashboard_screen.dart       # Mock: student_dashboard
│           ├── history_screen.dart         # Mock: habit_history
│           └── leaderboard_screen.dart     # Mock: class_leaderboard
└── main.dart
```

---

## 4. Firebase Firestore Structure

```
/students/{student_id}
  - uid_nfc: string           # NFC card UID
  - nama: string
  - kelas: string             # "8B"
  - role: string              # "student" | "teacher"
  - total_xp: number
  - level: number             # computed: floor(total_xp / 100) + 1
  - streak_tumbler: number
  - streak_last_date: timestamp | null
  - photo_url: string | null
  - is_active: bool           # false = card disabled (lost card case)

/action_logs/{log_id}
  - student_id: string
  - uid_nfc: string
  - action_type: string       # "bawa_tumbler" | "sampah_organik" | "matikan_listrik"
  - xp_earned: number
  - timestamp: timestamp
  - teacher_id: string
  - date_key: string          # "2026-05-03" for fast duplicate check
  - status: string            # "success" | "duplicate" | "card_not_found"

/leaderboard/{class_id}/entries/{student_id}
  - nama: string
  - total_xp: number
  - streak_tumbler: number
  - rank: number              # updated by Cloud Function
  - last_updated: timestamp
```

---

## 5. Data Models (Dart)

```dart
// StudentModel
class StudentModel {
  final String id;
  final String uidNfc;
  final String nama;
  final String kelas;
  final String role;
  final int totalXp;
  final int level;
  final int streakTumbler;
  final DateTime? streakLastDate;
  final String? photoUrl;
  final bool isActive;
}

// ActionLogModel
class ActionLogModel {
  final String id;
  final String studentId;
  final String uidNfc;
  final ActionType actionType;
  final int xpEarned;
  final DateTime timestamp;
  final String teacherId;
  final String dateKey;
  final TapStatus status;
}

// ActionType enum
enum ActionType {
  bawaTumbler(xp: 10, hasStreak: true),
  sampahOrganik(xp: 5, hasStreak: false),
  matikanListrik(xp: 8, hasStreak: false);
}
```

---

## 6. Business Logic (Cloud Function: `recordTap`)

HTTP callable function invoked after NFC card is read:

```
Input: { uid_nfc, action_type, teacher_id, timestamp }

1. Lookup student by uid_nfc
   → if not found: return { status: "card_not_found" }
   → if is_active == false: return { status: "card_disabled" }

2. Check duplicate: query action_logs where
   student_id == X AND action_type == Y AND date_key == today
   → if exists: return { status: "duplicate", student: {...} }

3. Firestore transaction:
   a. Add action_log document
   b. Update student.total_xp += xp
   c. Update student.level = floor(total_xp / 100) + 1
   d. If action_type == bawa_tumbler:
      - if streak_last_date == yesterday: streak += 1
      - else if streak_last_date < yesterday: streak = 1
      - update streak_tumbler + streak_last_date
   e. Check streak milestones (7 days: +50 XP, 30 days: +200 XP)
   f. Update leaderboard entry

4. Return { status: "success", student: {...}, xp_earned, streak_count, milestone_bonus }
```

---

## 7. Screens & Routes

| Route | Screen | Role |
|---|---|---|
| `/login` | LoginScreen | Both |
| `/teacher` | SelectActionScreen | Teacher |
| `/teacher/scan` | ScanNfcScreen | Teacher |
| `/teacher/result` | TapResultScreen | Teacher |
| `/student` | DashboardScreen | Student |
| `/student/history` | HistoryScreen | Student |
| `/student/leaderboard` | LeaderboardScreen | Student |

---

## 8. Mock UI Reference

All screens are in `mock-ui/extracted/stitch_green_habit_nfc_monitoring/`.

> **Note from design owner:** Mock UI is reference only — not all details need to be implemented exactly. Focus on core functionality; visual fidelity is secondary.

| Screen | File | Priority |
|---|---|---|
| student_dashboard | `student_dashboard/screen.png` | P1 — implement |
| select_action | `select_action/screen.png` | P1 — implement |
| scan_nfc_card | `scan_nfc_card/screen.png` | P1 — implement |
| tap_success | `tap_success/screen.png` | P1 — implement |
| habit_history | `habit_history/screen.png` | P2 — implement basic list |
| class_leaderboard | `class_leaderboard/screen.png` | P2 — implement |

Color palette, typography, and spacing MUST follow `DESIGN.md`.

---

## 9. Flutter Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  # Firebase
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0
  cloud_functions: ^5.0.0
  firebase_messaging: ^15.0.0
  # State
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0
  # Navigation
  go_router: ^14.0.0
  # NFC
  flutter_nfc_kit: ^3.4.0
  ndef: ^0.3.0
  # UI
  google_fonts: ^6.2.1
  fl_chart: ^0.68.0
  table_calendar: ^3.1.0
  # Utils
  intl: ^0.19.0
  uuid: ^4.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  build_runner: ^2.4.0
  riverpod_generator: ^2.4.0
```

---

## 10. Android Configuration Required

- `android/app/src/main/AndroidManifest.xml`: add NFC permission + intent filter
- `android/app/build.gradle.kts`: minSdk >= 21
- `google-services.json`: placed in `android/app/` after Firebase setup

---

## 11. What to Skip (Not Implementing for Prototype)

- Push notifications (FCM) — complex setup, demo without it
- Student photo upload — use placeholder avatar
- Admin panel (card registration UI) — seed data via Firestore console
- Offline mode — requires internet per DESIGN.md assumption
- Password reset flow — login only with pre-seeded accounts for demo
- Complex leaderboard filters (weekly/monthly) — implement all-time only

---

## 12. Implementation Roadmap (Subagent Tasks)

### Phase 1: Foundation (Sequential — must complete first)
**Subagent A** — `feature/foundation`
- Rename app, update pubspec with all deps
- Flutter theme from DESIGN.md (colors, fonts, ThemeData)
- Firebase initialization (requires google-services.json from user)
- go_router setup with all routes
- Riverpod providers
- Shared models (StudentModel, ActionLogModel, ActionType enum)
- Android manifest NFC permissions

### Phase 2: Parallel (after foundation merges)
**Subagent B** — `feature/teacher-app`
- SelectActionScreen (3 action cards matching mock)
- ScanNfcScreen (animated NFC waiting state)
- TapResultScreen (success/duplicate/error states)
- NFC reading logic (flutter_nfc_kit)
- Call Cloud Function after read

**Subagent C** — `feature/student-app`
- DashboardScreen (XP card, rank card, streak bar, quick action)
- HistoryScreen (list of action logs)
- LeaderboardScreen (real-time ranked list)
- Real-time Firestore listeners via Riverpod StreamProvider

**Subagent D** — `feature/gamification`
- Cloud Functions project (Node.js/TypeScript in `functions/`)
- `recordTap` callable function (full logic per Section 6)
- `onStudentUpdate` trigger to update leaderboard
- Firestore security rules
- Seed script for demo data (3 teachers, 20 students)

### Phase 3: Integration & Polish
- Main integration (resolve merge conflicts from worktrees)
- End-to-end testing on Android device
- Demo data seeding

---

## 13. Git Worktree Plan

```bash
# Create worktrees
git worktree add ../ecoquest-foundation feature/foundation
git worktree add ../ecoquest-teacher feature/teacher-app
git worktree add ../ecoquest-student feature/student-app
git worktree add ../ecoquest-gamification feature/gamification
```

Each subagent works in its worktree. Main branch (master) stays clean.
Integration happens after all Phase 2 subagents complete.

---

## 14. TDD Methodology (MANDATORY)

All subagents must follow **Red → Green → Refactor**:
1. Write failing test first
2. Write minimal code to pass
3. Refactor for clarity

Test structure mirrors `lib/`:
```
test/
├── core/
│   ├── theme/app_colors_test.dart
│   └── constants/action_types_test.dart
├── features/
│   ├── teacher/
│   │   ├── data/tap_repository_test.dart
│   │   └── presentation/select_action_screen_test.dart
│   │   └── presentation/scan_nfc_screen_test.dart
│   └── student/
│       ├── data/student_repository_test.dart
│       └── presentation/dashboard_screen_test.dart
│       └── presentation/leaderboard_screen_test.dart
```

Required coverage per feature:
- **Models:** 100% (immutable, simple — no excuse)
- **Repositories:** mock Firestore, test success + duplicate + error paths
- **Screens:** `pumpWidget`, verify key text/icon elements present
- **Business logic (XP calc, streak logic):** 100%

---

## 15. Key Decisions

| Decision | Choice |
|---|---|
| Backend | Firestore transactions (client-side Dart) — no Cloud Functions |
| Firebase setup | Firebase Local Emulator for dev; real project deferred |
| GitHub repo | `green-habit-monitoring` |
| Styling | **No Material Design defaults** — full custom from DESIGN.md |
| Commit policy | After each merge + passing tests → commit immediately |
