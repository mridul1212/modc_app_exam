# MODC EXAM App — Implementation Documentation

## Overview

**MODC EXAM** (MODC App) is a Flutter MCQ exam client. It connects to the backend API at `http://192.168.10.4:7009`. It provides:

- Bangla UI throughout
- MODC branding (logo + app name)

It provides:
- Login (no persistent credential cache)
- Post-login guidelines screen with strict exam rules
- Exam countdown (wait for start → exam duration)
- MCQ display with answer switching
- Bangla submit confirmation popup
- Auto-submit when time ends
- App-wide screenshot blocking + screen-on during exam
- API error handling with Bangla messages

---

## Project Structure

```
lib/
├── main.dart                         # App entry, Provider setup, screenshot protection
├── config/
│   └── api_config.dart               # Single base URL + endpoints
├── l10n/
│   └── app_strings.dart              # All Bangla UI strings
├── models/
│   ├── candidate.dart                # Login response model
│   ├── exam.dart                     # Exam, window, question models
│   └── submit_payload.dart           # Submit request body model
├── services/
│   ├── api_client.dart               # HTTP client + error parsing
│   ├── auth_service.dart             # Login API
│   ├── exam_service.dart             # Fetch exam + submit result
│   └── user_session.dart             # In-memory user id + roll storage
├── providers/
│   ├── auth_provider.dart            # Login state (no disk cache)
│   └── exam_provider.dart            # Exam, timer, answers, submit
├── screens/
│   ├── login_screen.dart             # Login form
│   ├── guidelines_screen.dart        # Post-login rules + exam status
│   ├── exam_screen.dart              # MCQ list + timer + submit
│   └── submit_result_screen.dart     # Success / auto-submit screen
├── widgets/
│   ├── app_security_wrapper.dart     # Re-apply security on app resume
│   ├── exam_guidelines_panel.dart    # Highlighted Bangla rules panel
│   ├── exam_timer_bar.dart           # Timer + user info header
│   ├── question_card.dart            # Single MCQ card
│   ├── submit_confirm_dialog.dart    # Bangla submit confirmation popup
│   └── error_view.dart               # Reusable error screen
└── utils/
    ├── secure_exam_mode.dart         # Screenshot block + screen on
    └── time_formatter.dart           # Countdown + date formatting
```

---

### App Branding

| Item | Value |
|------|-------|
| **App name (launcher)** | `MODC EXAM` |
| **In-app subtitle** | `MODC App` |
| **Logo** | `assets/images/modc_logo.png` |
| **Launcher icons** | Generated via `flutter_launcher_icons` |

To regenerate icons after logo change:
```bash
dart run flutter_launcher_icons
```

---

## API Configuration

All URLs are defined in one place — `lib/config/api_config.dart`:

| Setting | Value |
|---------|-------|
| **Base URL** | `http://192.168.10.4:7009` |
| **Login** | `POST /candidates/login` |
| **Districts** | `GET /candidates/districts` |
| **Current Exam** | `GET /exams/current-exam` |
| **Submit Result** | `POST /result` |

To change the server IP, edit only `ApiConfig.baseUrl`.

---

## 1. Login (No Credential Cache)

### Request Body
```json
{
  "district": "BAGERHAT",
  "roll_number": "144",
  "full_name": "MD. MUSFIQUR RAHMAN BABU"
}
```

### Success Response (Example)
```json
{
  "success": true,
  "statusCode": 201,
  "message": "Candidate login successful",
  "data": {
    "id": "2af6a5a4-819a-43b5-a9b4-04fa310ed37e",
    "full_name": "MD. MUSFIQUR RAHMAN BABU",
    "district": "BAGERHAT",
    "roll_number": "144",
    "status": "attended"
  }
}
```

### Behavior
- Login form data is **never saved** to SharedPreferences or disk.
- On success, `UserSession` saves in memory:
  - `candidateId` → `data.id`
  - `rollNumber` → `data.roll_number`
  - `fullName`, `district`, `status`
- Session is cleared on logout.
- Multiple login clicks are blocked while a request is in progress.
- Login errors show in a **red inline box** with API `message` + status code.

### Flow
1. App loads district list from `GET /candidates/districts`
2. User selects district from dropdown (default: `DHAKA`)
3. User fills Roll Number, Full Name
4. `AuthService.login()` calls the API
5. On success → `UserSession.save()` → navigate to `GuidelinesScreen`
6. On failure → show Bangla error in login screen

---

## 2. Guidelines Screen (After Login)

### Purpose
Ensures the user reads and accepts exam rules before entering the exam.

### Bangla Rules Shown
Highlighted in red (strict warnings):
- স্ক্রিনশট / স্ক্রিন রেকর্ডিং নিষিদ্ধ
- স্ক্রিন শেয়ার ও অন্য অ্যাপ ব্যবহার নিষিদ্ধ
- পরীক্ষার সময় অ্যাপ ছেড়ে যাওয়া নিষিদ্ধ
- কারো সাহায্য নেওয়া বেআইনি

Other rules:
- স্ক্রিন সচল থাকবে
- নির্ধারিত সময়ে জমা দিতে হবে
- সময় শেষে স্বয়ংক্রিয় জমা
- জমা দেওয়ার আগে উত্তর বদলানো যাবে

### Exam Status Banner

| Server State | Banner Color | Message |
|--------------|--------------|---------|
| Before `window.start_time` | Orange | `পরীক্ষা এখনো শুরু হয়নি` + countdown |
| After start time | Green | `পরীক্ষা ইতিমধ্যে শুরু হয়েছে` |

### User Must Accept
- Checkbox: `আমি সব নিয়ম পড়েছি এবং মেনে চলতে সম্মত`
- Button: `পরীক্ষায় প্রবেশ করুন` (disabled until checked)
- Exam data is pre-loaded here via `ExamProvider.loadExam()`

---

## 3. MCQ Exam Screen

### API
`GET http://192.168.10.4:7009/exams/current-exam`

### Behavior by Exam State

| State | What User Sees |
|-------|----------------|
| **Waiting** (`window.start_time` not reached) | Countdown + guidelines panel — **questions hidden** |
| **Running** (exam started) | All MCQ questions — **answers enabled** |
| **Ended** (past `exam_end_time`) | Error: `পরীক্ষার সময় শেষ হয়ে গেছে` |

### Question Display
Each question shows:
- Question number (circle badge)
- Question text (Bangla supported)
- Radio-style option buttons
- Selected option highlighted
- User can **switch answers** freely before submit

### Header Shows
- Exam name
- User name + roll (`রোল: 144`)
- Timer label + countdown
- Answered count (`উত্তর দেওয়া: 5 / 20`)

### Restrictions During Exam
- Back button disabled
- App leave warning dialog if user switches away
- Screenshot blocked (app-wide)
- Screen stays on (exam mode)

---

## 4. Timer & Countdown

| Phase | Bangla Label | Logic |
|-------|--------------|-------|
| **Before start** | `পরীক্ষা শুরু হতে বাকি` | `window.start_time` − now |
| **After start** | `সময় বাকি` | `duration_minutes` or time until `exam_end_time` |
| **Exam ended** | Error screen | `পরীক্ষার সময় শেষ হয়ে গেছে` |

| Feature | Implementation |
|---------|----------------|
| Display format | `MM:SS` or `HH:MM:SS` if over 1 hour |
| Start time shown | `পরীক্ষা শুরু হবে: DD/MM/YYYY HH:MM AM/PM` |
| Low time warning | Timer turns red when < 5 minutes |
| Auto submit | Timer `00:00` → submit selected answers only |
| Unanswered | **Not included** in submit payload |

When waiting countdown reaches zero, exam timer starts automatically and questions become active.

---

## 5. Submit Exam

### Submit Confirmation Popup (Bangla)

When user taps `পরীক্ষা জমা দিন`, a popup appears:

| Element | Bangla Text |
|---------|-------------|
| Title | `পরীক্ষা জমা দেবেন?` |
| Message | `আপনি কি নিশ্চিত...` |
| Answered | `উত্তর দেওয়া প্রশ্ন: X / Y টি` |
| Unanswered | `উত্তর দেননি: Z টি` |
| Time left | `সময় বাকি: MM:SS` |
| Warning | `জমা দেওয়ার পর আর কোনো উত্তর পরিবর্তন করা যাবে না` |
| Cancel | `না, ফিরে যাই` |
| Confirm | `হ্যাঁ, জমা দিন` |

- Popup cannot be dismissed by tapping outside (`barrierDismissible: false`)
- Orange warning shown if unanswered questions exist

### Submit API
`POST http://192.168.10.4:7009/result`

### Request Body
```json
{
  "exam_id": "0da747d2-995a-4e68-8094-e6a28c473f85",
  "candidate_id": "2af6a5a4-819a-43b5-a9b4-04fa310ed37e",
  "exam_batch_id": "5dab016f-2566-429b-94fc-56a09e9f6c71",
  "is_incognito": false,
  "results": [
    {
      "question_id": "a88df1da-ae7d-496b-86b2-5bcc5fd7111b",
      "answer": "শাপলা"
    }
  ]
}
```

**Important:** `answer` sends the **option text** (e.g. `"শাপলা"`), not `option_key`. Only **answered** questions are included — unanswered are omitted.  
`candidate_id` comes from `UserSession.candidateId` (login `data.id`).

### Submit Triggers
1. User taps submit → Bangla confirmation popup → submit
2. Timer reaches zero → auto submit (no popup)

### Double-click Protection
- `_isActionLocked` in providers blocks duplicate API calls
- Submit button shows spinner while submitting
- Answer selection disabled during submit

---

## 6. Exam Security

### Screenshot Block (Entire App)

| Layer | Implementation |
|-------|----------------|
| Android `FLAG_SECURE` | Native block — screenshot shows black |
| `MainActivity.onResume` | Re-applies `FLAG_SECURE` if cleared |
| `AppSecurityWrapper` | Re-applies protection on app resume |

Enabled at app start in `main()` — active on all screens.

### Screen Always On (Exam Flow Only)

| Method | When Active |
|--------|-------------|
| `WakelockPlus` | Guidelines accept → until submit/result |
| Android `FLAG_KEEP_SCREEN_ON` | Same period |

### Security Flow
```
App Start           → Screenshot block ON
Login Screen        → Screenshot block ON
Guidelines Screen   → Screenshot block ON
User accepts rules  → Screenshot block ON + Screen ON
Exam Screen         → Screenshot block ON + Screen ON
Submit Result       → Screenshot block ON, Screen ON off
Back to Login       → Screenshot block ON
```

### Android Native (`MainActivity.kt`)
MethodChannel `com.example.modc_project/secure`:
- `enableScreenshotBlock` — `FLAG_SECURE`, re-applied on `onResume`
- `enableKeepScreenOn` — `FLAG_KEEP_SCREEN_ON`
- `disableKeepScreenOn` — clears keep-screen-on flag

---

## 7. State Management

Uses **Provider** (`ChangeNotifier`):

| Provider / Service | Responsibility |
|--------------------|----------------|
| `AuthProvider` | Login, logout, error state |
| `ExamProvider` | Load exam, timer, answers, submit |
| `UserSession` | Shared in-memory `candidateId`, `rollNumber` |

Single `UserSession` instance is shared between `AuthProvider` and `ExamProvider` via `main.dart`.

---

## 8. Error Handling

API errors use server `message` field. Bangla fallbacks when needed.

| Scenario | Bangla Message / Action |
|----------|-------------------------|
| No internet | `ইন্টারনেট সংযোগ নেই` |
| Timeout | `সার্ভারে সংযোগ সময় শেষ` |
| HTTP 401 | `লগইন ব্যর্থ। তথ্য সঠিক নয়` |
| HTTP 403 | `প্রবেশের অনুমতি নেই` |
| HTTP 404 | `তথ্য পাওয়া যায়নি` |
| HTTP 500 | `সার্ভার ত্রুটি` |
| Invalid JSON | `সার্ভার থেকে ভুল তথ্য এসেছে` |
| Login fails | Red inline error box + status code |
| Exam load fails | `ErrorView` with retry button |
| Exam time ended | `পরীক্ষার সময় শেষ হয়ে গেছে` |
| Submit fails | SnackBar + status code, can retry |
| App minimized during exam | Bangla warning dialog |

Status code shown as `(কোড: 401)` where applicable.

---

## 9. Bangla UI

All user-facing text is in `lib/l10n/app_strings.dart`.  
App locale: `bn_BD` in `MaterialApp`.

To change any UI text, edit only `app_strings.dart`.

---

## 10. Dependencies

```yaml
http: ^1.2.2              # API calls
provider: ^6.1.2          # State management
wakelock_plus: ^1.2.8     # Keep screen awake during exam
shared_preferences: ^2.3.3 # Persist exam submitted flag (block re-login)
```

---

## 11. Android Setup

### AndroidManifest.xml
- `INTERNET` permission
- `WAKE_LOCK` permission
- `android:usesCleartextTraffic="true"` for HTTP

### gradle.properties (Windows build fix)
```
kotlin.incremental=false
org.gradle.parallel=false
org.gradle.caching=false
```
Prevents Kotlin incremental cache errors on Windows.

### MainActivity.kt
- `FLAG_SECURE` screenshot block
- `FLAG_KEEP_SCREEN_ON` during exam
- Flags re-applied in `onResume()`

---

## 12. Post-Submit Lock (No Back / No Re-Login)

After successful exam submit:

| Rule | Implementation |
|------|----------------|
| **No back** | `PopScope(canPop: false)` on result screen |
| **No login button** | Removed — only `অ্যাপ বন্ধ করুন` |
| **Cannot login again** | `SubmissionStorage` saves completion to device |
| **App reopen** | `AppEntryScreen` shows result screen directly |

Bangla notices:
- `পরীক্ষা জমা দেওয়ার পর পিছনে যাওয়া যাবে না`
- `আপনি ইতিমধ্যে পরীক্ষা জমা দিয়েছেন। আবার লগইন করা যাবে না`
- `আপনার পরীক্ষা জমা সম্পন্ন হয়েছে। আর লগইন বা পরীক্ষা দেওয়া যাবে না`

Stored via `shared_preferences` in `lib/services/submission_storage.dart`.

---

## 13. Screen Flow

```
AppEntryScreen  (check if exam already submitted)
    │
    ├── Already submitted → SubmitResultScreen (no back, no login)
    │
    └── Not submitted → LoginScreen
            │  (successful login)
            ▼
        GuidelinesScreen
            │  (user accepts rules)
            ▼
        ExamScreen
            │
            ├── Exam NOT started → countdown + guidelines
            │
            └── Exam started → MCQ questions
                    │
                    ├── (timer ends) ──► Auto Submit
                    │
                    └── (manual submit + Bangla popup)
                            ▼
                    SubmitResultScreen  (locked — exit app only)
```

---

## 13. How to Run

```bash
cd d:\App\modc_project
flutter pub get
flutter run
```

Device must be on the same network as `192.168.10.4:7009`.  
Test screenshot blocking on a **physical Android device** (emulators may behave differently).

---

## 14. Files Reference

### Core
| File | Purpose |
|------|---------|
| `lib/config/api_config.dart` | Base URL + endpoints |
| `lib/main.dart` | App entry, providers, security init |
| `lib/l10n/app_strings.dart` | All Bangla strings |

### Models
| File | Purpose |
|------|---------|
| `lib/models/candidate.dart` | Login response (`id`, `roll_number`, `status`) |
| `lib/models/exam.dart` | Exam, `ExamWindow`, questions, options |
| `lib/models/submit_payload.dart` | Submit request body |

### Services
| File | Purpose |
|------|---------|
| `lib/services/api_client.dart` | HTTP + Bangla error parsing |
| `lib/services/auth_service.dart` | Login API |
| `lib/services/exam_service.dart` | Exam fetch + submit |
| `lib/services/user_session.dart` | In-memory id + roll storage |
| `lib/services/submission_storage.dart` | Persist submitted exam — block re-login |

### Providers
| File | Purpose |
|------|---------|
| `lib/providers/auth_provider.dart` | Login/logout state |
| `lib/providers/exam_provider.dart` | Timer, answers, submit |

### Screens
| File | Purpose |
|------|---------|
| `lib/screens/login_screen.dart` | Login form |
| `lib/screens/guidelines_screen.dart` | Post-login rules + status |
| `lib/screens/exam_screen.dart` | MCQ + timer + submit |
| `lib/screens/app_entry_screen.dart` | Startup — login or result if submitted |
| `lib/screens/submit_result_screen.dart` | Result screen (no back, no login) |

### Widgets
| File | Purpose |
|------|---------|
| `lib/widgets/exam_guidelines_panel.dart` | Highlighted rules panel |
| `lib/widgets/submit_confirm_dialog.dart` | Bangla submit popup |
| `lib/widgets/exam_timer_bar.dart` | Timer + user info bar |
| `lib/widgets/question_card.dart` | MCQ question card |
| `lib/widgets/error_view.dart` | Error screen with retry |
| `lib/widgets/app_security_wrapper.dart` | Resume security re-apply |

### Utils
| File | Purpose |
|------|---------|
| `lib/utils/secure_exam_mode.dart` | Screenshot + screen-on control |
| `lib/utils/time_formatter.dart` | Countdown formatting |

### Android
| File | Purpose |
|------|---------|
| `android/.../MainActivity.kt` | Native security flags |
| `android/.../AndroidManifest.xml` | Permissions + cleartext HTTP |

---

## 15. Notes

1. **Login response** uses `data.id` as `candidate_id` for submit. Update `Candidate.fromJson()` if your API field name differs.

2. **Auth token**: If login returns a `token`, it is sent as `Authorization: Bearer <token>` on exam and submit requests.

3. **Base URL**: Change only `lib/config/api_config.dart` to point to a different server.

4. **iOS**: `screen_protector` provides screenshot blocking. Native `FLAG_SECURE` is Android-only.

5. **Guidelines screen** pre-loads exam data so the user sees start status before entering the exam.

6. **Questions hidden until start**: If exam has not started, `ExamScreen` shows countdown + rules instead of question list. Questions appear automatically when countdown ends.
