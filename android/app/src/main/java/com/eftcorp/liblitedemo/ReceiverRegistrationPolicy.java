package com.eftcorp.liblitedemo;

final class ReceiverRegistrationPolicy {
    static final String SMS_RETRIEVED_ACTION =
            "com.google.android.gms.auth.api.phone.SMS_RETRIEVED";
    static final String SMS_RETRIEVER_SEND_PERMISSION =
            "com.google.android.gms.auth.api.phone.permission.SEND";

    private ReceiverRegistrationPolicy() {
    }

    static boolean requiresExportedReceiver(String action) {
        return SMS_RETRIEVED_ACTION.equals(action);
    }
}
