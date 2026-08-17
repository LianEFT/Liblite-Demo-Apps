# Scan to Pay Lib Lite Demo Apps

Reference iOS and Android applications for integrating, testing, and diagnosing the Scan to Pay Lib Lite SDK checkout flow.

## Demo applications

| Platform | Demo | Demo version | Included SDK | Requirements |
| --- | --- | --- | --- | --- |
| iOS | [MasterPassKit demo](ios/README.md) | 1.0 | MasterPassKit 1.44 build 131 | Xcode 26.6 or compatible; iOS 13.4+ |
| Android | [Lib Lite demo](android/README.md) | 1.0 | Lib Lite V1.4.72 | Android Studio with JDK 17; Android 6.0+ |

Each project includes setup instructions, Test and Live environment selection, safe diagnostic logging, input validation, and SDK result handling. Tokens are not persisted or written to the diagnostic logs.

## Download

- [Download both demo applications as a ZIP](https://github.com/LianEFT/Liblite-Demo-Apps/archive/refs/heads/main.zip)
- Or clone the repository:

  ```sh
  git clone https://github.com/LianEFT/Liblite-Demo-Apps.git
  ```

Read each platform's README before running the demo. A transaction code and Lib Lite token created for the same selected environment are required.

## Documentation

For integration instructions, SDK downloads, test cards, and supporting documentation, visit the [Scan to Pay Developer Documentation](https://developer.scantopay.io/).

## Security

Do not commit or share live Lib Lite tokens, signing certificates, provisioning profiles, keystores, or customer payment data. Payment success reported by an SDK must be verified by the integrating backend before fulfilment.
