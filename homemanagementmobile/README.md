# ANeighbour mobile app

Flutter app for iPhone, Android and the browser. Address search and home
details come from the Spring Boot backend. My homes and bookings are still held
in memory until mobile login is added.

- Run in Chrome: `flutter run -d chrome --web-port 5050`
- The port must be 5050, because the backend only accepts known web addresses
- Use another backend: add `--dart-define=API_URL=https://example.com/api`
- Check: `flutter analyze && flutter test`

Screens are in `lib/screens`. Data comes through `lib/repository.dart`, and
`lib/api_repository.dart` talks to the backend.
