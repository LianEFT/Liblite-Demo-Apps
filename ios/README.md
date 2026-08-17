# MasterPassKit iOS Diagnostic Demo

This is a small, standalone Swift/UIKit application for reproducing and diagnosing the MasterPassKit checkout flow.

## Requirements

- Xcode 26.6 or a compatible recent Xcode release
- iOS 13.4 or later
- A transaction code and Lib Lite token created for the same selected environment
- An Apple Development team when running on a physical device

## Included SDK

- Package: `MasterpassKit_1.44_build_131.zip`
- Framework: `Frameworks/MasterPassKit.xcframework`
- Public download: [MasterPassKit 1.44 build 131](https://s3.eu-central-1.amazonaws.com/com.oltio.software/liblite/MasterpassKit_1.44_build_131.zip)
- ZIP SHA-256: `a076d0d5b9e0730995a2cc5c5870d6b1c9f15950714c4c8ddbe37298e1367967`
- Embedded framework metadata: version `1.44`, build `124`
- Demo checkout amount: `0.0`

Passing `0.0` leaves the backend-generated transaction code in control of the payment amount.

## Hotfix behavior

- `checkout()` establishes its network session off the main thread.
- Network requests time out after 60 seconds.
- Receipt polling stops after 60 seconds and enters the Retry/Cancel recovery flow.
- SDK alerts use the host application's active window instead of replacing its key window.
- A blocking progress overlay is removed before the connection alert is displayed.
- The activation country-code and mobile-number fields have matching height and vertical alignment, with both input values rendered in white.
- The activation screen's bottom gradient ribbon is constrained to the modal width without horizontal overflow.

These changes address the indefinite loading state, the checkout hang-risk warning, and the unresponsive screen seen after dismissing incorrect-OTP or connection-error alerts.

## What the demo records

- Selected environment (`TEST` or `LIVE`)
- Transaction code
- Only the final four characters of the Lib Lite token
- Device and iOS version
- SDK package and embedded framework metadata
- How long the synchronous `checkout()` invocation takes to return
- All `MPMasterPassDelegate` outcomes
- Watchdog messages after 5, 15, 30, and 60 seconds if `checkout()` has not returned

The full token is never written to the diagnostic log and input values are not persisted.

## Run the demo

1. Open `MasterPassKitDemo.xcodeproj` in Xcode.
2. Select the `MasterPassKitDemo` target.
3. For a physical device, choose your Apple Development team under **Signing & Capabilities**. Change the bundle identifier if your team requires a unique one.
4. Select an iPhone simulator or connected iPhone and run the app.
5. Choose **Test** or **Live**.
6. Enter the transaction code and the matching Lib Lite token.
7. Optionally enter a South African MSISDN in international format.
8. Tap **Start checkout**.

The app asks for confirmation before submitting to the live environment.

## Capture a support report

1. Keep the Xcode console open while reproducing the problem.
2. After the flow returns, tap **Copy log** in the demo.
3. Share the copied diagnostic log together with the Xcode console output and screen recording.
4. Do not include the full Lib Lite token in tickets or screenshots.

If the UI is stuck and the main thread is blocked, the on-screen log cannot refresh. The watchdog still prints its 5/15/30/60-second messages from a background queue to the Xcode console.

## First-time activation testing

The **Reset SDK registration** button calls the SDK's public `reset()` method to clear its local registration state. Use it only when intentionally testing first-time activation. Test and live checkout environments remain separate.

## SDK window compatibility

MasterPassKit still includes an older `SVProgressHUD` implementation that reads `UIApplication.shared.delegate.window` while submitting the activation mobile number. The demo intentionally mirrors its scene window through `AppDelegate.window`. Do not remove this compatibility bridge; without it, the SDK terminates with an `NSInvalidArgumentException` after the mobile number is submitted.

## Build from the command line

```sh
xcodebuild \
  -project MasterPassKitDemo.xcodeproj \
  -scheme MasterPassKitDemo \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Distribution note

This package includes the proprietary MasterPassKit binary. Share it only with an approved integration partner.

## Verification

The packaged project and SDK were generated and compiled with Xcode 26.6 for both generic iOS device and iOS Simulator destinations. Alert Cancel/Retry recovery was exercised on an iOS 26.5 simulator. Input validation and token-masking smoke tests also passed. No live or test checkout is executed automatically; a valid environment-matched code and token must be entered by the tester.
