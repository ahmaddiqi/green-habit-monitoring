## Running EcoQuest Locally

### Prerequisites
- Flutter SDK
- Firebase CLI: `npm install -g firebase-tools`
- Node.js 18+

### Start Firebase Emulator
```bash
firebase emulators:start
```

This starts:
- Firestore emulator on port 8080
- Auth emulator on port 9099
- Emulator UI on port 4000 (http://localhost:4000)

### Seed Demo Data
```bash
dart run scripts/seed_data.dart
```

Seeds 3 teacher accounts, 20 students across classes 8A–8D, and 50 action logs
covering the last 7 days.

Demo teacher credentials:
- `guru1@ecoquest.dev` / `password123` (class 8A)
- `guru2@ecoquest.dev` / `password123` (class 8B)
- `guru3@ecoquest.dev` / `password123` (class 8C)

### Run App
```bash
flutter run --dart-define=USE_EMULATOR=true
```

### Run Tests
```bash
flutter test
flutter analyze
```
