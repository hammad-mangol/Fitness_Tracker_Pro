# Fitness Tracker Pro — Flutter Project

This project is a Flutter/Dart implementation using the supplied Google Stitch design direction and the latest uploaded project archive as its base.

## Included in this revision

- Workout tracking no longer starts automatically when the Workout tab is constructed. The session stopwatch starts only after the user presses **Start Workout**.
- Users can choose an exercise, edit the suggested sets/reps and working weight, log each completed set, add another exercise, and finish the session.
- The rest timer starts after a set is completed and plays the bundled alarm when the rest period ends while the app is open.
- Workout summaries show the recorded exercises and set values. **Save Workout** saves the session and immediately returns to the previous screen; **Remove Workout** discards the unsaved session and returns.
- Workout records persist the set-by-set log as well as session duration, exercise names and total sets. Older saved records remain readable.
- Exercise details show target muscles, equipment, suggested volume, execution cues, training-level/goal tags and an editable session-time setting. Suggestions use the profile's activity level, goal, available training environment and selected time. Body measurements are not used to guess a working weight.
- The Exercise Library uses blurred glass-style search and translucent exercise cards, with local exercise photography bundled in the app.
- The dashboard and history charts now use saved workout records. Fake heart-rate, step-count and calorie values have been removed rather than presented as live sensor data.
- Cinematic Dark Mode is persisted and switches the app's dark/light color palette.
- After logout, the Sign In back button returns to the app's entry screen instead of doing nothing.
- Forgot Password remains a three-step UI preview; real email OTP/password reset still requires backend integration.

## Run

Open this project folder in VS Code and run:

```powershell
flutter pub get
flutter run
```

To run in Chrome:

```powershell
flutter run -d chrome
```

## Important integration limits

- `AppConfig.firebaseEnabled` is still `false`. Workout history and profile settings use SharedPreferences on the current device/browser. Firebase sign-in and cloud sync are not active in this preview project.
- The stopwatch, set logging and rest alarm work while the app remains open. Background alarms/notifications require platform notification integration.
- Heart rate, steps, GPS and physiological calorie measurements are not simulated. They require compatible phone sensors, Health Connect/Apple Health or a supported wearable integration.
- Exercise suggestions are general editable starting points based on the selected activity level, goal, training environment and session time. They do not calculate a working weight from body measurements.

## Build verification

The source archive and Dart bracket structure were checked in the preparation environment. A Flutter SDK was not available there, so a Flutter compile/build could not be run in this environment. Run the commands above on a machine with Flutter installed to perform the final platform build.
