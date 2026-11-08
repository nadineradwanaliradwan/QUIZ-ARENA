# Quiz Arena: Trivia Challenge Platform

A competitive Flutter trivia game built for **CSE 431 / CSE 442 Mobile Programming, Fall 2026** (Ain Shams University, iCHEP), Major Task Option 2.

Players pick a category and difficulty, then answer timed multiple-choice questions from the [Open Trivia Database](https://opentdb.com/). They earn points for correct and fast answers and build answer streaks. Friends can play pass-and-play on one phone, challenge each other remotely with the same question set, and compete on global and weekly leaderboards. Players can also create and share their own question packs. Cached questions and custom packs work offline, and scores upload when the connection comes back.

## Tech stack

- **Flutter** (Android emulator target), Material 3 light and dark themes
- **Dio** REST client with environment config (`--dart-define`) and interceptors: logging (dev only), session-token, error mapping, retry with backoff / rate limiting
- **Firebase** (free Spark plan): Authentication and Cloud Firestore
- **SQLite** (encrypted while the app is inactive) for caching and the offline queue of pending changes
- **Provider or Bloc** for state management, **MVVM** architecture
- Text-to-speech, speech recognition, and local notifications

## Screens

1. Splash and authentication (login, registration, password recovery, guest mode)
2. Home (daily challenge, streak, game modes)
3. Game setup (category, difficulty, number of questions, pass-and-play players)
4. Question (timer, score, 50/50 and skip lifelines)
5. Results and review
6. Leaderboards and profile
7. Question packs (create, edit, share)

## Project structure (planned)

```
lib/
  core/          # theme, env config, constants, utils
  data/
    api/         # Dio client and interceptors
    firebase/    # Auth and Firestore data sources
    local/       # SQLite database and DAOs
    models/
    repositories/
  viewmodels/
  views/
test/            # unit and widget tests
integration_test/
scripts/         # adb auto-test script
```

## Team

| Name | Role |
| ---- | ---- |
|      |      |
