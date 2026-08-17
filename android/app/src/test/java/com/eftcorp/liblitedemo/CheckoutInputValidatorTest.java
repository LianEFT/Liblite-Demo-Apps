package com.eftcorp.liblitedemo;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.fail;

import org.junit.Test;

public class CheckoutInputValidatorTest {
    @Test
    public void acceptsRequiredFieldsAndLeavesOptionalFieldsNull() throws Exception {
        CheckoutInputValidator.CheckoutInput input = CheckoutInputValidator.validate(
                "0123456789",
                "ABCDEF1234",
                "",
                ""
        );

        assertEquals("0123456789", input.code);
        assertEquals("ABCDEF1234", input.token);
        assertNull(input.suggestedMsisdn);
        assertNull(input.appHash);
    }

    @Test
    public void normalisesReadableMobileNumberFormatting() throws Exception {
        CheckoutInputValidator.CheckoutInput input = CheckoutInputValidator.validate(
                "0123456789",
                "TOKEN",
                "+27 82 123 4567",
                "AbCdEf123+/"
        );

        assertEquals("+27821234567", input.suggestedMsisdn);
        assertEquals("AbCdEf123+/", input.appHash);
    }

    @Test
    public void rejectsTransactionCodeWithWrongLength() {
        try {
            CheckoutInputValidator.validate("123", "TOKEN", "", "");
            fail("Expected validation to fail");
        } catch (CheckoutInputValidator.ValidationException error) {
            assertEquals(CheckoutInputValidator.Field.CODE, error.getField());
        }
    }

    @Test
    public void rejectsMissingToken() {
        try {
            CheckoutInputValidator.validate("0123456789", "", "", "");
            fail("Expected validation to fail");
        } catch (CheckoutInputValidator.ValidationException error) {
            assertEquals(CheckoutInputValidator.Field.TOKEN, error.getField());
        }
    }

    @Test
    public void rejectsInvalidOptionalMobileNumber() {
        try {
            CheckoutInputValidator.validate("0123456789", "TOKEN", "hello", "");
            fail("Expected validation to fail");
        } catch (CheckoutInputValidator.ValidationException error) {
            assertEquals(CheckoutInputValidator.Field.MSISDN, error.getField());
        }
    }

    @Test
    public void masksEverythingExceptFinalFourTokenCharacters() {
        assertEquals("••••1234", CheckoutInputValidator.maskedToken("ABCDEF1234"));
    }
}
