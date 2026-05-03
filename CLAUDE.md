# EcoQuest — Claude Code Rules

## References
- Visual design system: [DESIGN.md](./DESIGN.md)
- Technical architecture & roadmap: [PLANNING.md](./PLANNING.md)
- UI mockups: [mock-ui/extracted/stitch_green_habit_nfc_monitoring/](./mock-ui/extracted/stitch_green_habit_nfc_monitoring/)

## App Name
EcoQuest (Green Habit Monitoring NFC)

---

## TDD — MANDATORY
- Write tests BEFORE implementation (Red → Green → Refactor)
- Every feature must have tests in `test/features/<feature_name>/`
- Unit tests: models, repositories, use cases
- Widget tests: every screen
- No feature merges without passing tests
- Run: `flutter test` and `flutter analyze` before every commit

---

## Architecture
- Feature-based Clean Architecture (see PLANNING.md §3)
- Each feature: `data/` + `presentation/` layers
- State: `flutter_riverpod` only — no `setState` in screens
- Navigation: `go_router` only
- All routes defined in `lib/app/router.dart`

---

## Code Style
- Dart: follow `analysis_options.yaml` (flutter_lints)
- No comments unless WHY is non-obvious
- Models: immutable with `copyWith`
- Riverpod: use `@riverpod` annotation + `build_runner`
- No magic strings: use enums and constants in `lib/core/constants/`
- File naming: snake_case, feature-first (e.g. `select_action_screen.dart`)

---

## Design System — IGNORE MATERIAL DESIGN DEFAULTS

> **DO NOT use any default Material Design styling.**  
> Override everything. The app follows DESIGN.md exclusively.

- No M3 defaults, no default elevations, no default button styles
- ThemeData must be fully overridden (see `lib/core/theme/app_theme.dart`)
- **Colors:** use `AppColors` (mapped from DESIGN.md) — no Material ColorScheme defaults
- **Fonts:** Plus Jakarta Sans (headings) + Lexend (body) via `google_fonts` — override textTheme entirely
- **Border radius:** 16px cards, 24px large containers, full (9999px) for chips/badges
- **Spacing:** 4px base unit → xs=4, sm=8, md=16, lg=24, xl=32, xxl=48
- **Shadows:** ambient only — `BoxShadow(color: Color(0x0D1B2631), blurRadius: 20, offset: Offset(0, 4))`
- No borders for depth — use tonal background layering
- **Buttons:** custom tactile widget with 3px bottom press effect — not ElevatedButton
- **Cards:** `Container` with custom `BoxDecoration` — not Material Card
- **Bottom nav:** custom widget — not `BottomNavigationBar`
- **Reference:** check `mock-ui/` HTML + `screen.png` per screen for exact fidelity

---

## Firebase
- Firestore structure: see PLANNING.md §4
- All tap validation via Firestore transaction in `TapRepository` (client-side)
- **In debug mode:** use Firebase Local Emulator
  - `useFirestoreEmulator('localhost', 8080)`
  - `useAuthEmulator('localhost', 9099)`
- Security rules in `firestore.rules`

---

## Testing Commands
```bash
flutter test              # unit + widget tests
flutter test --coverage   # with coverage
flutter analyze           # lint check
```

---

## Screens Reference

| Screen | Mock file | Route |
|---|---|---|
| Student Home | `student_dashboard/screen.png` | `/student` |
| Habit History | `habit_history/screen.png` | `/student/history` |
| Leaderboard | `class_leaderboard/screen.png` | `/student/leaderboard` |
| Select Action | `select_action/screen.png` | `/teacher` |
| Scan NFC | `scan_nfc_card/screen.png` | `/teacher/scan` |
| Tap Result | `tap_success/screen.png` | `/teacher/result` |
