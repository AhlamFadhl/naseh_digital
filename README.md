# Naseh Digital (ناصح الرقمي)

Digital consulting & project evaluation mobile app for SMEs and entrepreneurs — built with **Flutter**, **Clean Architecture**, and **BLoC/Cubit**.

Naseh Digital helps small business owners and founders assess their project's strengths and challenges through guided evaluations and connect directly with specialized business advisors across multiple domains.

## Key Features

- **Guided Project Evaluation** — Multi-group diagnostic questionnaires with progress tracking and actionable results.
- **Specialized Consultations & Chat** — Browse advisory categories, submit consultation requests, and chat with experts (including attachments & links).
- **Advisor Directory** — Explore featured and specialized consultants with detailed profiles and search.
- **Authentication & Onboarding** — Email/OTP verification, password recovery, Google Sign-In, and project profile setup.
- **Notifications & Updates** — Push and local notifications via Firebase Cloud Messaging and remote config update prompts.
- **Arabic-First RTL Experience** — Custom typography (`Almarai`, `Alexandria`) and responsive layouts.

## Tech Stack & Architecture

- **Framework:** Flutter (Dart `^3.7.2`)
- **Architecture:** Feature-first Clean Architecture (`data` / `domain` / `presentation`) with `Result` & `Failure` error handling
- **State Management:** `flutter_bloc` (Cubit) + `equatable`
- **Dependency Injection:** `get_it`
- **Navigation:** `go_router` (`StatefulShellRoute` bottom navigation)
- **Networking & Storage:** `dio`, `hive`, `flutter_secure_storage`
- **Backend Services:** Firebase (`Auth`, `Messaging`, `Crashlytics`, `Remote Config`)
- **Testing:** `flutter_test`, `bloc_test`, `mocktail`

### Project Structure

```text
lib/
├── app/            # App root, GoRouter configuration & route names
├── core/           # DI, Dio network layer, Result/Failure, storage, theme & shared widgets
├── features/       # Feature modules (auth, evaluation, home, advisors, consultations, account, notifications, more)
├── layout/         # Main bottom-navigation shell
└── localization/   # App localization setup
```

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Analyze & run tests
flutter analyze
flutter test
```
