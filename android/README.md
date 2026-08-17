# Lib Lite Android Diagnostic Demo

This is a small, standalone Android application for reproducing and diagnosing the Scan to Pay Lib Lite checkout flow.

## Requirements

- Android Studio with JDK 17
- Android SDK 34 (the app supports Android 6.0 / API 23 and later)
- A transaction code and Lib Lite token created for the same selected environment
- Internet access when Gradle resolves the SDK's public dependencies for the first time

## Included SDK

- AAR: `app/libs/liblite-masterpass-release-V1.4.72.aar`
- Canonical release: `V1.4.72`, downloaded from the Scan to Pay SDK downloads page
- SHA-256: `898f693c995bcb7060c47b2eddb3605e47a716841682c4b6b27f51f6af51d139`
- Checkout amount: `0.0`

Passing `0.0` leaves the backend-generated fixed-amount transaction code in control of the payment amount.

## What the demo records

- Selected environment (`TEST` or `LIVE`)
- Transaction code
- Only the final four characters of the Lib Lite token
- Device model and Android version
- Embedded Lib Lite version
- SDK result code and flow duration
- Error code and error location when supplied
- Transaction reference and trace ID when supplied

The full token is never written to the diagnostic log, saved in preferences, or preserved across app restarts.

## Run the demo

1. Open this folder in Android Studio.
2. Allow Gradle to sync.
3. Select an emulator or connected Android device and run the `app` configuration.
4. Choose **Test** or **Live**.
5. Enter the 10-digit transaction code and matching Lib Lite token.
6. Optionally enter a mobile number to pre-fill the SDK activation screen.
7. Keep the automatically generated SMS Retriever app hash unless your integration requires a different value.
8. Tap **Start checkout**.

The app asks for confirmation before submitting to the live environment.

## Capture a support report

1. Keep Logcat open with the tag `LibLiteDemo` while reproducing the problem.
2. After the SDK returns, tap **Copy log**.
3. Share the copied diagnostic log together with relevant Logcat output and a screen recording.
4. Do not include the full Lib Lite token in tickets, logs, or screenshots.

Payment success from the SDK must always be verified by the integrating backend before fulfilment.

## First-time activation testing

**Reset SDK registration** invokes the registration-reset operation exposed by the bundled V1.4.72 AAR and clears the SDK's local registration state. Use it only when intentionally testing the first-time activation path.

## Android 14 compatibility

The demo launches the unmodified V1.4.72 SDK through `LibLiteCompatActivity`. This host-app wrapper supplies the receiver export flag required when targeting Android 14, preventing the SDK activity from closing after mobile-number submission. The Google Play services SMS Retriever receiver is exported with its signature permission; unrelated runtime receivers remain private to the app.

## Command-line verification

```sh
./gradlew clean testDebugUnitTest assembleDebug lintDebug
```

## Distribution note

This package includes the proprietary Lib Lite AAR. Share it only with an approved integration partner.

## Verification

The packaged project was compiled, unit-tested, and linted with JDK 17 and Android SDK 34. The debug APK was installed and launched on a Pixel 3a API 34 emulator. Empty-input validation, responsive scrolling, Test/Live selection, and the live-checkout confirmation dialog were exercised. No checkout was submitted automatically; a valid environment-matched transaction code and token must be entered by the tester.
