# Employee Login – Flutter (mobile)

Same app as the React web version, built with Flutter for Android/iOS. Uses the **same Node auth API** (login/register). **No database** – data is not persisted.

## Setup

1. **Flutter SDK** – Install [Flutter](https://docs.flutter.dev/get-started/install).
2. **Environment** – Copy `.env.example` to `.env` and set `API_URL` (e.g. `http://localhost:5000`) for login/register.
3. **Run** – `flutter pub get` then `flutter run`.

## Notes

- Auth: login/register call `API_URL/api/auth/login` and `API_URL/api/auth/register`.
- No database: employees, attendance, leave, salary, and approvals use in-memory/empty data only.
