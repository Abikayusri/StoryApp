# Dicoding Story

A Flutter app for sharing learning moments, backed by the
[Story API](https://story-api.dicoding.dev/v1/).

## Features

- Register, log in and log out, with the session kept in preferences
- Story list that loads the next page while scrolling
- Story detail with a map, and the address when the marker is tapped
- Add a story from the gallery or camera, with an optional location picked on a map
- English and Indonesian, switchable inside the app
- Declarative navigation with `RouterDelegate`

## Run

The maps need a Google Maps key with the Maps SDK for Android and iOS enabled.
Put it in `maps_key.xcconfig` in the project root:

```
MAPS_API_KEY=your_key
```

```bash
flutter pub get
flutter run
```

## Build variants

| Flavor | Command | Location when adding a story |
|---|---|---|
| paid (default) | `flutter run` | Yes |
| free | `flutter run --flavor free` | No |
