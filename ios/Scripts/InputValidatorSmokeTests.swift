import Foundation

@main
enum InputValidatorSmokeTests {
    static func main() throws {
        let valid = try InputValidator.checkoutInput(
            code: " 0123456789 ",
            token: " ABC123 ",
            preMSISDN: " +27821234567 "
        )

        precondition(valid.code == "0123456789")
        precondition(valid.token == "ABC123")
        precondition(valid.preMSISDN == "+27821234567")
        precondition(InputValidator.maskedToken("0123456789ABCDEF0123456789ABCDEF") == "••••CDEF")

        do {
            _ = try InputValidator.checkoutInput(code: "123", token: "ABC123", preMSISDN: "")
            preconditionFailure("A short transaction code should fail validation.")
        } catch DemoInputError.invalidCode {
            // Expected.
        }

        do {
            _ = try InputValidator.checkoutInput(code: "0123456789", token: " ", preMSISDN: "")
            preconditionFailure("A blank token should fail validation.")
        } catch DemoInputError.missingToken {
            // Expected.
        }

        print("InputValidator smoke tests passed.")
    }
}
