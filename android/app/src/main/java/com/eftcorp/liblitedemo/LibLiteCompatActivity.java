package com.eftcorp.liblitedemo;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Build;

import androidx.annotation.Nullable;

import com.oltio.liblite.activity.LibLiteActivity;

import java.util.Iterator;

/**
 * Host-app compatibility wrapper for Lib Lite V1.4.72 on Android 14 and later.
 *
 * <p>The published SDK registers its SMS Retriever receiver through the legacy two-argument
 * overload. Apps targeting API 34 must explicitly state whether a context-registered receiver
 * is exported. The SMS Retriever broadcast comes from Google Play services, so that receiver is
 * exported and protected by Google's signature permission. Other SDK receivers remain private
 * to this app.</p>
 */
public final class LibLiteCompatActivity extends LibLiteActivity {
    @Nullable
    @Override
    public Intent registerReceiver(@Nullable BroadcastReceiver receiver, IntentFilter filter) {
        if (listensForSmsRetriever(filter)) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                return super.registerReceiver(
                        receiver,
                        filter,
                        ReceiverRegistrationPolicy.SMS_RETRIEVER_SEND_PERMISSION,
                        null,
                        Context.RECEIVER_EXPORTED
                );
            }

            return super.registerReceiver(
                    receiver,
                    filter,
                    ReceiverRegistrationPolicy.SMS_RETRIEVER_SEND_PERMISSION,
                    null
            );
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            return super.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED);
        }

        return super.registerReceiver(receiver, filter);
    }

    private static boolean listensForSmsRetriever(IntentFilter filter) {
        Iterator<String> actions = filter.actionsIterator();
        if (actions == null) {
            return false;
        }

        while (actions.hasNext()) {
            if (ReceiverRegistrationPolicy.requiresExportedReceiver(actions.next())) {
                return true;
            }
        }

        return false;
    }
}
