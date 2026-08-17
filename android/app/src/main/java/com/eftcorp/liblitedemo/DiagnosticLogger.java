package com.eftcorp.liblitedemo;

import android.os.Looper;
import android.util.Log;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.TimeZone;

final class DiagnosticLogger {
    private static final String LOG_TAG = "LibLiteDemo";

    interface Listener {
        void onChange(String value);
    }

    private final List<String> entries = new ArrayList<>();
    private Listener listener;

    synchronized void setListener(Listener listener) {
        this.listener = listener;
        notifyListener();
    }

    synchronized void append(String message) {
        String thread = Looper.myLooper() == Looper.getMainLooper() ? "main" : "background";
        String entry = String.format(
                Locale.ROOT,
                "[%s] [%s] %s",
                timestamp(),
                thread,
                message
        );
        entries.add(entry);
        Log.i(LOG_TAG, entry);
        notifyListener();
    }

    synchronized void clear() {
        entries.clear();
        notifyListener();
    }

    synchronized String snapshot() {
        return joinedEntries();
    }

    private String timestamp() {
        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS Z", Locale.ROOT);
        format.setTimeZone(TimeZone.getDefault());
        return format.format(new Date());
    }

    private void notifyListener() {
        if (listener != null) {
            listener.onChange(joinedEntries());
        }
    }

    private String joinedEntries() {
        StringBuilder builder = new StringBuilder();
        for (int index = 0; index < entries.size(); index++) {
            if (index > 0) {
                builder.append('\n');
            }
            builder.append(entries.get(index));
        }
        return builder.toString();
    }
}
