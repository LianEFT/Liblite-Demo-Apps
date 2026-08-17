import Foundation

enum DemoInputError: LocalizedError, Equatable {
    case invalidCode
    case missingToken

    var errorDescription: String? {
        switch self {
        case .invalidCode:
            return "Enter the 10-digit transaction code created by the backend."
        case .missingToken:
            return "Enter the Lib Lite token for the selected environment."
        }
    }
}

struct ValidatedCheckoutInput: Equatable {
    let code: String
    let token: String
    let preMSISDN: String?
}

enum InputValidator {
    static func checkoutInput(code: String, token: String, preMSISDN: String) throws -> ValidatedCheckoutInput {
        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMSISDN = preMSISDN.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedCode.count == 10,
              trimmedCode.unicodeScalars.allSatisfy(CharacterSet.decimalDigits.contains) else {
            throw DemoInputError.invalidCode
        }

        guard !trimmedToken.isEmpty else {
            throw DemoInputError.missingToken
        }

        return ValidatedCheckoutInput(
            code: trimmedCode,
            token: trimmedToken,
            preMSISDN: trimmedMSISDN.isEmpty ? nil : trimmedMSISDN
        )
    }

    static func maskedToken(_ token: String) -> String {
        guard token.count > 4 else { return "••••" }
        return "••••\(token.suffix(4))"
    }
}
