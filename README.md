# Revon Fit AI – mobile app

Flutter app for Android and iPhone, in English and Spanish. It uses the live backend at `https://revon.fit/api/v1`, so everything you change in the admin panel shows up in the app.

You need Flutter 3.50 or newer (`flutter upgrade`), Android Studio and an Android phone or emulator with Android 8 or newer. For the iPhone version you also need a Mac with Xcode.

## 1. Connect Firebase (once)

The app signs people in with Firebase. Until this is done it only shows “Firebase is not set up yet”.

1. Open <https://console.firebase.google.com> and create a project.
2. Go to **Authentication > Sign-in method** and turn on **Google** and **Email/Password**. For iPhone also turn on **Apple**.
3. Open a terminal in this folder and run these four commands:

   ```
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android,ios --android-package-name=fit.revon.app --ios-bundle-id=fit.revon.app
   ```

   Choose your project. When it asks to overwrite `firebase_options.dart`, answer yes.
4. Google sign-in on Android needs the fingerprint of your computer. Show it with one of these:

   ```
   Windows:    keytool -list -v -alias androiddebugkey -storepass android -keystore "%USERPROFILE%\.android\debug.keystore"
   Mac/Linux:  keytool -list -v -alias androiddebugkey -storepass android -keystore ~/.android/debug.keystore
   ```

   If `keytool` is not found, it is in the `jbr/bin` folder of Android Studio. If the keystore is missing, run `flutter run` once first.
   Copy **SHA1** and **SHA256** to Firebase: **Project settings > Your apps > Android > Add fingerprint**. Then run the `flutterfire configure` command again.

## 2. Tell the backend about the same project (once)

1. In cPanel File Manager open `revon_app/.env` and set `FIREBASE_PROJECT_ID=` to your Firebase project ID (Project settings > General).
2. On GitHub run the deploy workflow once more, so the server reads the new value.
3. For push messages: **Project settings > Service accounts > Generate new private key**. Upload the file to `revon_app/storage/app/private/` with the name `firebase-service-account.json`. Never put it in this project or on GitHub.

## 3. Run

```
flutter pub get
flutter run
```

## 4. Android release

1. Create your upload key once, and keep the file and its password safe. Without them you cannot update the app.

   ```
   keytool -genkey -v -keystore android/upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties`. Git ignores this file.

   ```
   storeFile=upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```

3. Add the SHA-1 and SHA-256 of this key to Firebase, as in step 1.4.
4. Build:

   ```
   flutter build apk --release         # to install on a phone: build/app/outputs/flutter-apk/app-release.apk
   flutter build appbundle --release   # for Google Play: build/app/outputs/bundle/release/app-release.aab
   ```

5. After the first upload, also add the two fingerprints from **Play Console > App integrity** to Firebase. Google signs the app again, and without them Google sign-in fails for people who install from the store.

Google Play also asks for:
- The privacy policy: `https://revon.fit/privacy`. It works after you fill in the text in the admin panel under App settings.
- The page for deleting an account: `https://revon.fit/delete-account`.
- The health apps declaration: the app reads steps from Health Connect to show daily progress.

Raise `version:` in `pubspec.yaml` for every upload, for example `1.0.1+2`.

## 5. iPhone release

1. Open `ios/Runner.xcworkspace` in Xcode and choose your team under **Signing & Capabilities**. Push Notifications, Sign in with Apple and HealthKit are already set.
2. Google sign-in: open `ios/Runner/GoogleService-Info.plist`, copy `REVERSED_CLIENT_ID` and add it in Xcode under **Info > URL Types > URL Schemes**.
3. Push: create an APNs key in your Apple developer account and upload it in Firebase under **Project settings > Cloud Messaging**.
4. `flutter build ipa --release`, then upload the file with the Transporter app.

## Logo and texts

- Logo: replace `assets/icon/icon.png` and `assets/icon/foreground.png` (1024 × 1024), then run `dart run flutter_launcher_icons`. The logo inside the app comes from the admin panel (App settings) on the About screen and from `Wordmark` in `lib/widgets/common.dart` on the first screen.
- Texts: `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`. Every text must be in both files.

## Where things are

| Folder | What |
|---|---|
| `lib/core` | API, sign-in, session, steps, push messages, theme |
| `lib/screens` | All screens |
| `lib/widgets` | Shared parts and charts |
| `test` | Opens every screen in both languages with answers recorded from the backend |

Check the project with `flutter analyze` and `flutter test`.

## Good to know

- Steps come only from Health Connect or Apple Health. Without permission the card stays empty.
- Reminders are sent by the server, so the cPanel cron job must be running.
- The Android and iOS release is free-only. The app has no subscription screen or in-app purchase flow. Server-side access and legacy purchase rights must be verified before release.
- The AI key stays on the server. The app never sees it.
