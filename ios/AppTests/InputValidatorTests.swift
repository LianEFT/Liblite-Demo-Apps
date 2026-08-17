import XCTest
@testable import MasterPassKitDemo

final class InputValidatorTests: XCTestCase {
    func testValidInputIsTrimmed() throws {
        let input = try InputValidator.checkoutInput(
            code: " 0123456789 ",
            token: " ABC123 ",
            preMSISDN: " +27821234567 "
        )

        XCTAssertEqual(input.code, "0123456789")
        XCTAssertEqual(input.token, "ABC123")
        XCTAssertEqual(input.preMSISDN, "+27821234567")
    }

    func testEmptyMSISDNIsOmitted() throws {
        let input = try InputValidator.checkoutInput(
            code: "0123456789",
            token: "ABC123",
            preMSISDN: "   "
        )

        XCTAssertNil(input.preMSISDN)
    }

    func testCodeMustBeTenDigits() {
        XCTAssertThrowsError(
            try InputValidator.checkoutInput(code: "123", token: "ABC123", preMSISDN: "")
        ) { error in
            XCTAssertEqual(error as? DemoInputError, .invalidCode)
        }

        XCTAssertThrowsError(
            try InputValidator.checkoutInput(code: "012345678A", token: "ABC123", preMSISDN: "")
        ) { error in
            XCTAssertEqual(error as? DemoInputError, .invalidCode)
        }
    }

    func testTokenIsRequired() {
        XCTAssertThrowsError(
            try InputValidator.checkoutInput(code: "0123456789", token: " ", preMSISDN: "")
        ) { error in
            XCTAssertEqual(error as? DemoInputError, .missingToken)
        }
    }

    func testMaskedTokenOnlyExposesFinalFourCharacters() {
        XCTAssertEqual(InputValidator.maskedToken("0123456789ABCDEF0123456789ABCDEF"), "••••CDEF")
    }
}
