# MasterPassKit 1.44 build 131

This public distribution packages the focused recovery hotfix based on `MasterpassKit_v1_44_build_123`.

## Fixed

- Runs session establishment outside the application's main thread so `checkout()` returns promptly.
- Applies a 60-second timeout to individual SDK network requests; the previous value was 3000 seconds.
- Stops receipt polling after 60 seconds instead of allowing an indefinite loading state.
- Routes network and polling timeouts into the existing Retry/Cancel recovery flow.
- Presents SDK alerts from the host application's active scene and window instead of creating a temporary key window.
- Dismisses the blocking progress overlay before presenting a connection-error alert.
- Restores interaction after incorrect-OTP and connection-error alerts are dismissed.
- Aligns the country-code and mobile-number fields to the same height and vertical centre, and renders both input values in white for consistent contrast.
- Pins the activation screen's bottom gradient ribbon to the modal edges so it does not overflow.

## Compatibility

- No changes to the public checkout method or required `MPMasterPassDelegate` methods.
- Minimum deployment target remains iOS 12.1.
- Includes device `arm64` and simulator `arm64`/`x86_64` slices.
- Public distribution package is build `131`; its embedded framework metadata is version `1.44`, build `124`.

## Validation

- Xcode 26.6 Debug simulator build passed.
- Xcode 26.6 Release device and simulator archives passed.
- Alert Cancel and Retry recovery passed on an iOS 26.5 simulator.
- The diagnostic demo recorded `checkout()` returning in 0.009 seconds during a test flow and received the user-cancelled delegate callback when the SDK was closed.
- The demo form, validation alert, scrolling, button states, copy, and clear controls were checked on an iPhone 17 Pro simulator.
- The activation phone-number row was rendered with populated input and visually checked on an iPhone 17 Pro simulator.
- `git diff --check` passed.

## Known API limitation

The existing `masterpassPaymentFailedWithTransactionReference` callback still exposes only the transaction reference. The receipt response consumed by this SDK contains a final status but no structured issuer decline code, so exposing codes such as `04` or `51` requires a corresponding backend response/API change.
