#!/usr/bin/env bash
set -euo pipefail

# Preserve the Android crash reason even if instrumentation exits unexpectedly.
collect_diagnostics() {
  local status=$?
  adb logcat -d -v threadtime > android-logcat.txt 2>&1 || true
  adb shell dumpsys activity processes > android-processes.txt 2>&1 || true
  adb shell dumpsys activity services com.iqbot.demo.lab > android-services.txt 2>&1 || true
  exit "$status"
}
trap collect_diagnostics EXIT

adb logcat -c || true
adb shell locksettings set-disabled true
adb install app/build/outputs/apk/debug/app-debug.apk
adb install -t app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
adb shell pm grant com.iqbot.demo.lab android.permission.POST_NOTIFICATIONS
adb shell am instrument -w -r com.iqbot.demo.lab.test/com.iqbot.demo.ReplayInstrumentation | tee android-test-results.txt
grep -Fq 'PASS: Android replay, screen off, and notification stop' android-test-results.txt
grep -Fq 'INSTRUMENTATION_CODE: -1' android-test-results.txt
