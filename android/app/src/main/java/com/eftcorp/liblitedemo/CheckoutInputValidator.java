package com.eftcorp.liblitedemo;

import java.util.Locale;

final class CheckoutInputValidator {
    enum Field {
        CODE,
        TOKEN,
        MSISDN,
        APP_HASH
    }

    static final class ValidationException extends Exception {
        private final Field field;

        ValidationException(Field field, String message) {
            super(message);
            this.field = field;
        }

        Field getField() {
            return field;
        }
    }

    static final class CheckoutInput {
        final String code;
        final String token;
        final String suggestedMsisdn;
        final String appHash;

        CheckoutInput(String code, String token, String suggestedMsisdn, String appHash) {
            this.code = code;
            this.token = token;
            this.suggestedMsisdn = suggestedMsisdn;
            this.appHash = appHash;
        }
    }

    private CheckoutInputValidator() {
    }

    static CheckoutInput validate(String rawCode, String rawToken, String rawMsisdn, String rawAppHash)
            throws ValidationException {
        String code = safeTrim(rawCode);
        String token = safeTrim(rawToken);
        String msisdn = safeTrim(rawMsisdn).replaceAll("[\\s()-]", "");
        String appHash = safeTrim(rawAppHash);

        if (!code.matches("\\d{10}")) {
            throw new ValidationException(Field.CODE, "Enter the 10-digit transaction code.");
        }
        if (token.isEmpty()) {
            throw new ValidationException(Field.TOKEN, "Enter the Lib Lite token for the selected environment.");
        }
        if (!msisdn.isEmpty()
                && !msisdn.matches("0\\d{9}")
                && !msisdn.matches("\\+?[1-9]\\d{6,14}")) {
            throw new ValidationException(
                    Field.MSISDN,
                    "Enter a valid mobile number, for example +27821234567."
            );
        }
        if (!appHash.isEmpty() && !appHash.matches("[A-Za-z0-9+/]{11}")) {
            throw new ValidationException(Field.APP_HASH, "The SMS Retriever app hash must be 11 characters.");
        }

        return new CheckoutInput(
                code,
                token,
                msisdn.isEmpty() ? null : msisdn,
                appHash.isEmpty() ? null : appHash
        );
    }

    static String maskedToken(String token) {
        String value = safeTrim(token);
        if (value.isEmpty()) {
            return "(empty)";
        }
        String suffix = value.substring(Math.max(0, value.length() - 4));
        return String.format(Locale.ROOT, "••••%s", suffix);
    }

    private static String safeTrim(String value) {
        return value == null ? "" : value.trim();
    }
}
