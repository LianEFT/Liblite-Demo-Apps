package com.eftcorp.liblitedemo;

import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.View;
import android.view.inputmethod.InputMethodManager;

import androidx.activity.result.ActivityResult;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.annotation.Nullable;
import androidx.appcompat.app.AppCompatActivity;

import com.oltio.liblite.activity.LibLiteActivity;
import com.oltio.liblite.activity.LibLiteErrors;
import com.eftcorp.liblitedemo.CheckoutInputValidator.CheckoutInput;
import com.eftcorp.liblitedemo.CheckoutInputValidator.ValidationException;
import com.eftcorp.liblitedemo.databinding.ActivityMainBinding;
import com.google.android.material.dialog.MaterialAlertDialogBuilder;
import com.google.android.material.textfield.TextInputLayout;

import java.lang.reflect.Method;
import java.util.Locale;

public final class MainActivity extends AppCompatActivity {
    private final DiagnosticLogger logger = new DiagnosticLogger();
    private ActivityMainBinding binding;
    private long checkoutStartedAt;

    private final ActivityResultLauncher<Intent> checkoutLauncher = registerForActivityResult(
            new ActivityResultContracts.StartActivityForResult(),
            this::handleCheckoutResult
    );

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        binding = ActivityMainBinding.inflate(getLayoutInflater());
        setContentView(binding.getRoot());

        configureLogging();
        configureActions();
        populateAppHash();
        recordEnvironment();
    }

    private void configureLogging() {
        logger.setListener(text -> runOnUiThread(() -> {
            binding.diagnosticLog.setText(text);
            binding.logScroll.post(() -> binding.logScroll.scrollTo(
                    0,
                    Math.max(0, binding.diagnosticLog.getHeight() - binding.logScroll.getHeight())
            ));
        }));
    }

    private void configureActions() {
        binding.startCheckoutButton.setOnClickListener(view -> checkoutTapped());
        binding.resetRegistrationButton.setOnClickListener(view -> confirmRegistrationReset());
        binding.copyLogButton.setOnClickListener(view -> copyLog());
        binding.clearLogButton.setOnClickListener(view -> {
            logger.clear();
            setStatus("Diagnostic log cleared.");
        });
    }

    private void populateAppHash() {
        String hash = AppSignatureHelper.getAppHash(this);
        binding.smsHashEdit.setText(hash);
    }

    private void recordEnvironment() {
        String manufacturerAndModel = (Build.MANUFACTURER + " " + Build.MODEL).trim();
        logger.append(String.format(
                Locale.ROOT,
                "Demo launched on %s, Android %s (API %d).",
                manufacturerAndModel,
                Build.VERSION.RELEASE,
                Build.VERSION.SDK_INT
        ));
        logger.append(String.format(
                Locale.ROOT,
                "SDK package: liblite-masterpass-release-V1.4.72.aar; embedded version %s.",
                LibLiteActivity.getVersion()
        ));
        String appHash = textOf(binding.smsHashEdit);
        logger.append(appHash.isEmpty()
                ? "SMS Retriever app hash could not be generated."
                : "SMS Retriever app hash generated for this signing certificate: " + appHash + ".");
    }

    private void checkoutTapped() {
        hideKeyboard();
        clearInputErrors();

        try {
            CheckoutInput input = CheckoutInputValidator.validate(
                    textOf(binding.transactionCodeEdit),
                    textOf(binding.apiTokenEdit),
                    textOf(binding.suggestedMsisdnEdit),
                    textOf(binding.smsHashEdit)
            );

            if (isLiveEnvironment()) {
                confirmLiveCheckout(input);
            } else {
                launchCheckout(input);
            }
        } catch (ValidationException error) {
            showValidationError(error);
        }
    }

    private void confirmLiveCheckout(CheckoutInput input) {
        setStatus("Awaiting live checkout confirmation.");
        new MaterialAlertDialogBuilder(this)
                .setTitle(R.string.live_dialog_title)
                .setMessage(getString(R.string.live_dialog_message, input.code))
                .setNegativeButton(
                        R.string.cancel,
                        (dialog, which) -> setStatus("Live checkout cancelled.")
                )
                .setPositiveButton(R.string.continue_action, (dialog, which) -> launchCheckout(input))
                .setOnCancelListener(dialog -> setStatus("Live checkout cancelled."))
                .show();
    }

    private void launchCheckout(CheckoutInput input) {
        String environment = isLiveEnvironment() ? "LIVE" : "TEST";
        logger.append(String.format(
                Locale.ROOT,
                "Starting %s checkout for code %s, token %s, amount 0.0.",
                environment,
                input.code,
                CheckoutInputValidator.maskedToken(input.token)
        ));
        if (input.suggestedMsisdn != null) {
            logger.append("Using suggested MSISDN ending in " + trailingFour(input.suggestedMsisdn) + ".");
        }
        if (input.appHash != null) {
            logger.append("Passing SMS Retriever app hash " + input.appHash + ".");
        }

        Intent intent = new Intent(this, LibLiteCompatActivity.class);
        intent.putExtra(LibLiteActivity.IN_CODE, input.code);
        intent.putExtra(LibLiteActivity.IN_API_KEY, input.token);
        intent.putExtra(LibLiteActivity.IN_SYSTEM, environment);
        intent.putExtra(LibLiteActivity.IN_AMOUNT, 0.0d);
        if (input.suggestedMsisdn != null) {
            intent.putExtra(LibLiteActivity.IN_SUGGESTED_MSISDN, input.suggestedMsisdn);
        }
        if (input.appHash != null) {
            intent.putExtra(LibLiteActivity.IN_HASH, input.appHash);
        }

        checkoutStartedAt = SystemClock.elapsedRealtime();
        binding.startCheckoutButton.setEnabled(false);
        setStatus("SDK checkout is active. Complete or cancel it to receive a result.");

        try {
            checkoutLauncher.launch(intent);
        } catch (RuntimeException error) {
            binding.startCheckoutButton.setEnabled(true);
            String message = "Unable to launch Lib Lite: " + error.getClass().getSimpleName();
            logger.append(message);
            setStatus(message);
        }
    }

    private void handleCheckoutResult(ActivityResult result) {
        binding.startCheckoutButton.setEnabled(true);
        long elapsed = checkoutStartedAt == 0L
                ? 0L
                : SystemClock.elapsedRealtime() - checkoutStartedAt;
        Intent data = result.getData();
        int resultCode = result.getResultCode();
        String location = integerExtra(data, LibLiteActivity.OUT_LOCATION);
        String reference = stringExtra(data, LibLiteActivity.OUT_TX_REFERENCE);
        String traceId = stringExtra(data, "OUT_TX_TRACE_ID");
        String traceDetail = "not provided".equals(traceId) ? "" : ", trace ID " + traceId;
        String event;

        switch (resultCode) {
            case LibLiteActivity.LIBLITE_USER_CANCELLED:
                event = "Result: user cancelled; location " + location + ".";
                break;
            case LibLiteActivity.LIBLITE_PAYMENT_FAILED:
                event = "Result: payment failed; reference " + reference + traceDetail + ".";
                break;
            case LibLiteActivity.LIBLITE_PAYMENT_SUCCESS:
                event = "Result: payment succeeded; reference " + reference
                        + traceDetail
                        + ". Verify the payment server-side before fulfilment.";
                break;
            case LibLiteActivity.LIBLITE_ERROR:
                int errorCode = intExtra(data, LibLiteActivity.OUT_ERROR_CODE, -1);
                int rejectedPermission = intExtra(data, LibLiteActivity.PERMISSION_REJECTED, -1);
                event = "Result: SDK error " + errorName(errorCode) + " (" + errorCode + ")"
                        + "; location " + location
                        + (rejectedPermission >= 0 ? "; rejected permission " + rejectedPermission : "")
                        + ".";
                break;
            case LibLiteActivity.LIBLITE_INVALID_CODE:
                event = "Result: invalid transaction code.";
                break;
            case LibLiteActivity.LIBLITE_REGISTRATION_SUCCESS:
                boolean silent = data != null
                        && data.getBooleanExtra(LibLiteActivity.OUT_SILENT_REGISTRATION, false);
                event = "Result: registration/wallet completed; silent registration " + silent + ".";
                break;
            case LibLiteActivity.LIBLITE_PERMISSION:
                event = "Result: required permission was not granted.";
                break;
            case LibLiteErrors.CODE_NOT_VARIABLE_AMOUNT:
                event = "Result: code does not support the requested amount mode.";
                break;
            case RESULT_CANCELED:
                event = "Result: activity closed without an SDK result.";
                break;
            default:
                event = "Result: unrecognised SDK result code " + resultCode + ".";
                break;
        }

        logger.append(event);
        logger.append(String.format(Locale.ROOT, "SDK flow returned after %.3f seconds.", elapsed / 1000.0));
        setStatus(event);
        checkoutStartedAt = 0L;
    }

    private void confirmRegistrationReset() {
        new MaterialAlertDialogBuilder(this)
                .setTitle(R.string.reset_dialog_title)
                .setMessage(R.string.reset_dialog_message)
                .setNegativeButton(R.string.cancel, null)
                .setPositiveButton(R.string.reset, (dialog, which) -> {
                    boolean success = resetSdkRegistration();
                    String message = success
                            ? "SDK registration data cleared."
                            : "SDK registration data could not be cleared.";
                    logger.append(message);
                    setStatus(message);
                })
                .show();
    }

    private boolean resetSdkRegistration() {
        // V1.4.72 is distributed as a minified AAR. Try the documented API name first,
        // then its public minified equivalent in this exact published artifact.
        for (String methodName : new String[]{"deregisterUser", "b"}) {
            try {
                Method method = LibLiteActivity.class.getMethod(methodName, Context.class);
                Object result = method.invoke(null, this);
                return Boolean.TRUE.equals(result);
            } catch (ReflectiveOperationException ignored) {
                // Try the next compatible method name.
            }
        }
        return false;
    }

    private void copyLog() {
        ClipboardManager clipboard = (ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE);
        clipboard.setPrimaryClip(ClipData.newPlainText("Lib Lite diagnostic log", logger.snapshot()));
        setStatus("Diagnostic log copied.");
    }

    private void showValidationError(ValidationException error) {
        TextInputLayout layout;
        switch (error.getField()) {
            case TOKEN:
                layout = binding.apiTokenLayout;
                break;
            case MSISDN:
                layout = binding.suggestedMsisdnLayout;
                break;
            case APP_HASH:
                layout = binding.smsHashLayout;
                break;
            case CODE:
            default:
                layout = binding.transactionCodeLayout;
                break;
        }
        layout.setError(error.getMessage());
        View field = layout.getEditText();
        if (field != null) {
            field.requestFocus();
        }
        setStatus(error.getMessage());
    }

    private void clearInputErrors() {
        binding.transactionCodeLayout.setError(null);
        binding.apiTokenLayout.setError(null);
        binding.suggestedMsisdnLayout.setError(null);
        binding.smsHashLayout.setError(null);
    }

    private boolean isLiveEnvironment() {
        return binding.environmentToggle.getCheckedButtonId() == R.id.buttonLive;
    }

    private void setStatus(String message) {
        binding.statusText.setText(message);
    }

    private void hideKeyboard() {
        View focused = getCurrentFocus();
        if (focused == null) {
            return;
        }
        InputMethodManager inputMethodManager =
                (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
        inputMethodManager.hideSoftInputFromWindow(focused.getWindowToken(), 0);
        focused.clearFocus();
    }

    private static String textOf(android.widget.TextView view) {
        return view.getText() == null ? "" : view.getText().toString().trim();
    }

    private static String trailingFour(String value) {
        return value.substring(Math.max(0, value.length() - 4));
    }

    private static int intExtra(@Nullable Intent data, String key, int fallback) {
        return data == null ? fallback : data.getIntExtra(key, fallback);
    }

    private static String integerExtra(@Nullable Intent data, String key) {
        int value = intExtra(data, key, Integer.MIN_VALUE);
        return value == Integer.MIN_VALUE ? "not provided" : Integer.toString(value);
    }

    private static String stringExtra(@Nullable Intent data, String key) {
        if (data == null) {
            return "not provided";
        }
        String value = data.getStringExtra(key);
        return value == null || value.isEmpty() ? "not provided" : value;
    }

    private static String errorName(int errorCode) {
        switch (errorCode) {
            case LibLiteErrors.NETWORK_ERROR:
                return "NETWORK_ERROR";
            case LibLiteErrors.EXCEPTION_OCCURRED:
                return "EXCEPTION_OCCURRED";
            case LibLiteErrors.PAYMENT_ERROR:
                return "PAYMENT_ERROR";
            case LibLiteErrors.OTP_ERROR:
                return "OTP_ERROR";
            case LibLiteErrors.INVALID_CODE_PARAMETER:
                return "INVALID_CODE_PARAMETER";
            case LibLiteErrors.INVALID_API_KEY_PARAMETER:
                return "INVALID_API_KEY_PARAMETER";
            case LibLiteErrors.SECURE_CODE_NOT_SUPPORTED:
                return "SECURE_CODE_NOT_SUPPORTED";
            case LibLiteErrors.PERMISSIONS_REJECTED:
                return "PERMISSIONS_REJECTED";
            case LibLiteErrors.REJECTED_TERMS_AND_CONDITIONS:
                return "REJECTED_TERMS_AND_CONDITIONS";
            case LibLiteErrors.CODE_NOT_VARIABLE_AMOUNT:
                return "CODE_NOT_VARIABLE_AMOUNT";
            default:
                return "UNKNOWN";
        }
    }
}
