import Foundation

final class DiagnosticLogger {
    private let lock = NSLock()
    private var entries: [String] = []
    private let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS ZZZZZ"
        return formatter
    }()

    var onChange: ((String) -> Void)?

    func append(_ message: String) {
        lock.lock()
        let timestamp = formatter.string(from: Date())
        let thread = Thread.isMainThread ? "main" : "background"
        let entry = "[\(timestamp)] [\(thread)] \(message)"
        entries.append(entry)
        let snapshot = entries.joined(separator: "\n")
        lock.unlock()

        print("[MasterPassKitDemo] \(entry)")
        DispatchQueue.main.async { [weak self] in
            self?.onChange?(snapshot)
        }
    }

    func clear() {
        lock.lock()
        entries.removeAll()
        lock.unlock()
        DispatchQueue.main.async { [weak self] in
            self?.onChange?("")
        }
    }

    func snapshot() -> String {
        lock.lock()
        defer { lock.unlock() }
        return entries.joined(separator: "\n")
    }
}

final class CheckoutInvocationWatchdog {
    private let lock = NSLock()
    private var activeRun: UUID?

    func start(logger: DiagnosticLogger) -> UUID {
        let run = UUID()
        lock.lock()
        activeRun = run
        lock.unlock()

        for delay in [5, 15, 30, 60] {
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + .seconds(delay)) { [weak self] in
                guard self?.isActive(run) == true else { return }
                logger.append("WATCHDOG: checkout() has not returned after \(delay) seconds.")
            }
        }
        return run
    }

    func stop(_ run: UUID) {
        lock.lock()
        if activeRun == run {
            activeRun = nil
        }
        lock.unlock()
    }

    private func isActive(_ run: UUID) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return activeRun == run
    }
}
