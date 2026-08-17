package com.eftcorp.liblitedemo;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class ReceiverRegistrationPolicyTest {
    @Test
    public void exportsGooglePlayServicesSmsRetrieverBroadcast() {
        assertTrue(ReceiverRegistrationPolicy.requiresExportedReceiver(
                "com.google.android.gms.auth.api.phone.SMS_RETRIEVED"
        ));
    }

    @Test
    public void keepsUnrelatedBroadcastsPrivateToTheApp() {
        assertFalse(ReceiverRegistrationPolicy.requiresExportedReceiver(
                "com.eftcorp.liblitedemo.INTERNAL_EVENT"
        ));
    }
}
