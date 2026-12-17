# employee_directory - Flutter data handling mini project

An employee directory app that fetches a live list from a REST API, parses it into a model, shows a
loading state and a friendly error state, opens a details screen with the tapped employee, and keeps
the last list on the device so a restart still shows something.

Built with Flutter 3.50.3 (Dart 3.14.3), `dio` for networking, `http` for the phase 1 reference
implementation, and `shared_preferences` for the local cache.

## Run it

```bash
flutter --version          # 3.50.3 or newer
flutter pub get
flutter run
flutter analyze            # No issues found
flutter test               # 14 tests, all passing
dart format .              # already applied
```

The captured output of those commands is in `docs/command-output/`.

## What each phase delivers, and where it lives

| Phase | What it asks for | Where it is |
| --- | --- | --- |
| 1 HTTP fetch | A button on the main screen, a live call with `http`, JSON parsed into an `Employee` model, the list showing name and salary | `lib/services/employee_api.dart` (`fetchWithHttp`), `lib/models/employee.dart`, `lib/screens/employee_list_screen.dart` |
| 2 Dio and caching | Dio replaces http for the app's calls, `try`/`catch` error handling, a `CircularProgressIndicator` while loading, tappable rows that open a details screen with the employee passed in, and the list cached with `shared_preferences` and restored on start | `lib/services/employee_api.dart` (`fetchEmployees`), `lib/services/employee_cache.dart`, `lib/widgets/app_loading_indicator.dart`, `lib/widgets/error_message.dart`, `lib/screens/employee_details_screen.dart` |

## How the data flows

```
button tap
   -> EmployeeApi.fetchEmployees()        Dio GET /employees
   -> _parsePayload()                     reads the {status, data:[...]} envelope
   -> Employee.fromJson()                 one clean model with a factory constructor
   -> EmployeeCache.write()               the same list as JSON in shared_preferences
   -> setState                            list rebuilt, spinner removed

app start
   -> EmployeeCache.read()                cached list, if any
   -> list shown with "Showing the list saved on this device."
```

Errors are turned into one sentence a user can act on: a timeout says the server was slow, a
connection error says to check the network, a bad status reports the code. The screen shows that
sentence with a **Try again** button rather than a stack trace.

## Structure

```
lib/
├── main.dart                       entry point
├── app.dart                        MaterialApp, theme, home screen
├── models/employee.dart            the model, with fromJson and toJson
├── services/employee_api.dart      http and Dio implementations, error handling
├── services/employee_cache.dart    shared_preferences read, write, clear
├── screens/employee_list_screen.dart    fetch button, loading, error, list, cache on start
├── screens/employee_details_screen.dart name, position band, salary, id
└── widgets/                        employee tile, loading indicator, error panel
```

Every screen and widget is in its own file, names say what they do, and each file carries a short
comment where the data handling happens.

## Tests

`flutter test` runs fourteen tests with no network and no device:

* the model: field parsing, missing and stringly typed values, and a `toJson` round trip;
* the cache: empty, written and read back, and a corrupted entry that must not crash the app;
* the screen: the empty state, a fetch that fills the list and opens the details screen, a failed
  fetch that shows the error panel and the retry button, and cached employees appearing on start
  before any network call;
* four capture tests that render the list, the loading state, the details screen and the cached
  start into `docs/screenshots/`, which is where those images come from.

The API is injected into the screen for the tests, which is why no test touches the real endpoint.

## Honest notes

* The API is `https://dummy.restapiexample.com`, a public demo endpoint that rate-limits and is
  sometimes down. When it answers with an error the app shows the error panel, which is the behaviour
  the brief asks for, so a failed fetch during review is the app working, not broken.
* The screenshots in `docs/screenshots/` are rendered from the real widgets by Flutter's test
  renderer, not captured from a phone. No emulator was available while building this. Each image is
  the actual screen built from the actual widgets with sample data; the README for each shot says
  which state it shows.
* The employee "position" is not a field of the API, so the details screen shows the age band the
  API does provide as the position line, and says so instead of inventing a job title.
