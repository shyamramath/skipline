# ANeighbour mobile app

Flutter app for iPhone, Android and the browser. It currently uses sample data
held in memory; nothing is sent to the backend.

- Run in Chrome: `flutter run -d chrome`
- Check: `flutter analyze && flutter test`

Screens are in `lib/screens`. Data comes through `lib/repository.dart`, which is
where the Spring Boot backend will be connected.
