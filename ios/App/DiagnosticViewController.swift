import MasterPassKit
import UIKit

final class DiagnosticViewController: UIViewController, MPMasterPassDelegate {
    private let masterpass = MPMasterPass()
    private let logger = DiagnosticLogger()
    private let watchdog = CheckoutInvocationWatchdog()

    private let environmentControl = UISegmentedControl(items: ["Test", "Live"])
    private let codeField = UITextField()
    private let tokenField = UITextField()
    private let preMSISDNField = UITextField()
    private let statusLabel = UILabel()
    private let checkoutButton = UIButton(type: .system)
    private let resetButton = UIButton(type: .system)
    private let logTextView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "SDK Diagnostic"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .always
        configureUI()
        configureLogging()
        recordEnvironment()
    }

    private func configureUI() {
        environmentControl.selectedSegmentIndex = 0

        configureField(codeField, placeholder: "10-digit transaction code", keyboardType: .numberPad)
        configureField(tokenField, placeholder: "Lib Lite token", keyboardType: .asciiCapable)
        tokenField.isSecureTextEntry = true
        tokenField.textContentType = .password
        tokenField.autocapitalizationType = .allCharacters

        configureField(preMSISDNField, placeholder: "Optional, e.g. +27821234567", keyboardType: .phonePad)
        preMSISDNField.textContentType = .telephoneNumber

        let tokenVisibilitySwitch = UISwitch()
        tokenVisibilitySwitch.addTarget(self, action: #selector(tokenVisibilityChanged(_:)), for: .valueChanged)

        statusLabel.text = "Ready"
        statusLabel.font = .preferredFont(forTextStyle: .subheadline)
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0

        checkoutButton.setTitle("Start checkout", for: .normal)
        checkoutButton.setTitleColor(.white, for: .normal)
        checkoutButton.backgroundColor = .systemBlue
        checkoutButton.layer.cornerRadius = 10
        checkoutButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        checkoutButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        checkoutButton.addTarget(self, action: #selector(checkoutTapped), for: .touchUpInside)

        resetButton.setTitle("Reset SDK registration", for: .normal)
        resetButton.layer.cornerRadius = 10
        resetButton.layer.borderWidth = 1
        resetButton.layer.borderColor = UIColor.systemBlue.cgColor
        resetButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        resetButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        resetButton.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)

        logTextView.isEditable = false
        logTextView.isSelectable = true
        logTextView.backgroundColor = UIColor.secondarySystemGroupedBackground
        logTextView.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        logTextView.layer.cornerRadius = 12
        logTextView.layer.borderWidth = 1
        logTextView.layer.borderColor = UIColor.separator.cgColor
        logTextView.heightAnchor.constraint(equalToConstant: 260).isActive = true

        let copyButton = UIButton(type: .system)
        copyButton.setTitle("Copy log", for: .normal)
        copyButton.addTarget(self, action: #selector(copyLogTapped), for: .touchUpInside)

        let clearButton = UIButton(type: .system)
        clearButton.setTitle("Clear log", for: .normal)
        clearButton.addTarget(self, action: #selector(clearLogTapped), for: .touchUpInside)

        let logActions = UIStackView(arrangedSubviews: [copyButton, clearButton])
        logActions.axis = .horizontal
        logActions.spacing = 16
        logActions.distribution = .fillEqually

        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        let contentStack = UIStackView()
        contentStack.axis = .vertical
        contentStack.spacing = 18
        contentStack.isLayoutMarginsRelativeArrangement = true
        contentStack.layoutMargins = UIEdgeInsets(top: 20, left: 20, bottom: 36, right: 20)

        let intro = makeMessageLabel(
            "Tests the public MasterPassKit 1.44 build 131 distribution directly. This build includes alert recovery and 60-second timeout handling. The backend-generated code owns the amount, so checkout is called with amount 0.0."
        )

        let inputStack = UIStackView(arrangedSubviews: [
            makeFieldGroup(title: "Environment", content: environmentControl),
            makeFieldGroup(title: "Transaction code", content: codeField),
            makeFieldGroup(title: "Lib Lite token", content: tokenField),
            makeInlineRow(label: "Show token", control: tokenVisibilitySwitch),
            makeFieldGroup(title: "Pre-filled mobile number", content: preMSISDNField)
        ])
        inputStack.axis = .vertical
        inputStack.spacing = 14

        let inputCard = makeCard(containing: inputStack)
        let buttonStack = UIStackView(arrangedSubviews: [checkoutButton, resetButton])
        buttonStack.axis = .vertical
        buttonStack.spacing = 10

        contentStack.addArrangedSubview(intro)
        contentStack.addArrangedSubview(inputCard)
        contentStack.addArrangedSubview(statusLabel)
        contentStack.addArrangedSubview(buttonStack)
        contentStack.addArrangedSubview(makeSectionTitle("Diagnostic log"))
        contentStack.addArrangedSubview(logTextView)
        contentStack.addArrangedSubview(logActions)

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

    private func configureLogging() {
        logger.onChange = { [weak self] text in
            guard let self else { return }
            self.logTextView.text = text
            if !text.isEmpty {
                self.logTextView.layoutIfNeeded()
                let bottomOffset = CGPoint(
                    x: 0,
                    y: max(
                        -self.logTextView.adjustedContentInset.top,
                        self.logTextView.contentSize.height
                            - self.logTextView.bounds.height
                            + self.logTextView.adjustedContentInset.bottom
                    )
                )
                self.logTextView.setContentOffset(bottomOffset, animated: false)
            }
        }
    }

    private func recordEnvironment() {
        let sdkBundle = Bundle(for: MPMasterPass.self)
        let sdkVersion = sdkBundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown"
        let sdkBuild = sdkBundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "unknown"
        logger.append("Demo launched on \(UIDevice.current.model), iOS \(UIDevice.current.systemVersion).")
        logger.append("SDK package: MasterpassKit_1.44_build_131; embedded metadata version \(sdkVersion), build \(sdkBuild).")
    }

    @objc private func tokenVisibilityChanged(_ sender: UISwitch) {
        tokenField.isSecureTextEntry = !sender.isOn
    }

    @objc private func checkoutTapped() {
        view.endEditing(true)

        do {
            let input = try InputValidator.checkoutInput(
                code: codeField.text ?? "",
                token: tokenField.text ?? "",
                preMSISDN: preMSISDNField.text ?? ""
            )

            if selectedSystem == .live {
                confirmLiveCheckout(input)
            } else {
                runCheckout(input)
            }
        } catch {
            showAlert(title: "Check the input", message: error.localizedDescription)
        }
    }

    private func confirmLiveCheckout(_ input: ValidatedCheckoutInput) {
        let alert = UIAlertController(
            title: "Run a live checkout?",
            message: "This will submit code \(input.code) to the live Scan to Pay environment.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Continue", style: .destructive) { [weak self] _ in
            self?.runCheckout(input)
        })
        present(alert, animated: true)
    }

    private func runCheckout(_ input: ValidatedCheckoutInput) {
        let environment = selectedSystem == .live ? "LIVE" : "TEST"
        statusLabel.text = "Starting \(environment) checkout…"
        checkoutButton.isEnabled = false

        logger.append("Starting \(environment) checkout for code \(input.code), token \(InputValidator.maskedToken(input.token)), amount 0.0.")
        if let preMSISDN = input.preMSISDN {
            logger.append("Using preMSISDN ending in \(preMSISDN.suffix(4)).")
        }

        let run = watchdog.start(logger: logger)
        let startedAt = ProcessInfo.processInfo.systemUptime

        if let preMSISDN = input.preMSISDN {
            masterpass.checkout(
                withCode: input.code,
                amount: 0.0,
                apiKey: input.token,
                system: selectedSystem,
                controller: self,
                delegate: self,
                preMSISDN: preMSISDN
            )
        } else {
            masterpass.checkout(
                withCode: input.code,
                amount: 0.0,
                apiKey: input.token,
                system: selectedSystem,
                controller: self,
                delegate: self
            )
        }

        watchdog.stop(run)
        let duration = ProcessInfo.processInfo.systemUptime - startedAt
        logger.append(String(format: "checkout() returned after %.3f seconds.", duration))
        statusLabel.text = "SDK flow is active. Complete or cancel it to receive a delegate callback."
    }

    @objc private func resetTapped() {
        let alert = UIAlertController(
            title: "Reset SDK registration?",
            message: "This clears the SDK's local registration state and is useful for intentionally testing the first-time activation path.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            guard let self else { return }
            self.logger.append("Resetting the SDK's local registration state.")
            self.masterpass.reset()
        })
        present(alert, animated: true)
    }

    @objc private func copyLogTapped() {
        UIPasteboard.general.string = logger.snapshot()
        statusLabel.text = "Diagnostic log copied."
    }

    @objc private func clearLogTapped() {
        logger.clear()
        statusLabel.text = "Diagnostic log cleared."
    }

    func masterpassInvalidCode() {
        finish("Delegate: masterpassInvalidCode")
    }

    func masterpassError(_ error: MPError) {
        finish("Delegate: masterpassError(\(name(for: error)), rawValue: \(error.rawValue))")
    }

    func masterpassPaymentFailed(withTransactionReference transactionReference: String!) {
        finish("Delegate: payment failed; reference \(transactionReference ?? "nil")")
    }

    func masterpassPaymentSucceeded(withTransactionReference transactionReference: String!) {
        finish("Delegate: payment succeeded; reference \(transactionReference ?? "nil"). Verify this server-side before fulfilment.")
    }

    func masterpassUserDidCancel() {
        finish("Delegate: user cancelled")
    }

    func masterpassUserRegistered() {
        finish("Delegate: user registered")
    }

    func masterpassUserCompletedWallet() {
        finish("Delegate: user completed wallet management")
    }

    private func finish(_ event: String) {
        logger.append(event)
        DispatchQueue.main.async { [weak self] in
            self?.checkoutButton.isEnabled = true
            self?.statusLabel.text = event
        }
    }

    private func name(for error: MPError) -> String {
        switch error {
        case .networkError: return "networkError"
        case .exceptionOccored: return "exceptionOccored"
        case .paymentError: return "paymentError"
        case .otpError: return "otpError"
        case .invalidCodeParameter: return "invalidCodeParameter"
        case .invalidApiKeyParameter: return "invalidApiKeyParameter"
        case .secureCodeNotSupported: return "secureCodeNotSupported"
        case .codeNotVariableAmount: return "codeNotVariableAmount"
        @unknown default: return "unknown"
        }
    }

    private var selectedSystem: MPSystem {
        environmentControl.selectedSegmentIndex == 1 ? .live : .test
    }

    private func configureField(_ field: UITextField, placeholder: String, keyboardType: UIKeyboardType) {
        field.placeholder = placeholder
        field.keyboardType = keyboardType
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.borderStyle = .roundedRect
        field.clearButtonMode = .whileEditing
        field.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
    }

    private func makeFieldGroup(title: String, content: UIView) -> UIStackView {
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [label, content])
        stack.axis = .vertical
        stack.spacing = 6
        return stack
    }

    private func makeInlineRow(label text: String, control: UIView) -> UIStackView {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .subheadline)
        let stack = UIStackView(arrangedSubviews: [label, control])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .equalSpacing
        return stack
    }

    private func makeCard(containing content: UIView) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16
        card.addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        return card
    }

    private func makeMessageLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }

    private func makeSectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .headline)
        return label
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
