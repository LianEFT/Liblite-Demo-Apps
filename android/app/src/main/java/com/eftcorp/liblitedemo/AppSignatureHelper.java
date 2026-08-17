package com.eftcorp.liblitedemo;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.os.Build;
import android.util.Base64;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Arrays;

final class AppSignatureHelper {
    private AppSignatureHelper() {
    }

    static String getAppHash(Context context) {
        try {
            PackageManager packageManager = context.getPackageManager();
            PackageInfo packageInfo;
            Signature[] signatures;

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                packageInfo = packageManager.getPackageInfo(
                        context.getPackageName(),
                        PackageManager.GET_SIGNING_CERTIFICATES
                );
                signatures = packageInfo.signingInfo == null
                        ? new Signature[0]
                        : packageInfo.signingInfo.getApkContentsSigners();
            } else {
                packageInfo = packageManager.getPackageInfo(
                        context.getPackageName(),
                        PackageManager.GET_SIGNATURES
                );
                signatures = packageInfo.signatures == null ? new Signature[0] : packageInfo.signatures;
            }

            if (signatures.length == 0) {
                return "";
            }

            String signatureText = context.getPackageName() + " " + signatures[0].toCharsString();
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(signatureText.getBytes(StandardCharsets.UTF_8));
            byte[] truncatedHash = Arrays.copyOfRange(hash, 0, 9);
            String encoded = Base64.encodeToString(
                    truncatedHash,
                    Base64.NO_PADDING | Base64.NO_WRAP
            );
            return encoded.substring(0, Math.min(11, encoded.length()));
        } catch (Exception ignored) {
            return "";
        }
    }
}
