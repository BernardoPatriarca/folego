#!/usr/bin/env bash
# Retakes the README screenshots on an Android emulator, with demo data only.
#
# - Builds a profile APK with --dart-define=FOLEGO_DEMO=true (the demo history
#   in lib/core/db/demo_data.dart only exists in that build).
# - Sets the emulator clock to Monday 2026-11-30 12:00, wipes the app data
#   (`pm clear`) and opens the app, which then loads the fictional data.
# - Turns on Android demo mode (clock 12:00, full battery, no notifications).
# - Opens each screen and saves docs/screenshots/NN-name.png.
#
# Usage: start an emulator (e.g. `emulator -avd folego_demo`), then run
#   docs/screenshots/capture.sh          (SKIP_BUILD=1 reuses the last APK)
# It refuses to run against a physical phone, so real data is never touched.
set -euo pipefail

PKG=com.bernardopatriarca.folego
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/docs/screenshots"
APK="$ROOT/build/app/outputs/flutter-apk/app-profile.apk"
UI=$(mktemp)
export PATH="$HOME/development/flutter/bin:$HOME/Android/Sdk/platform-tools:$PATH"

SERIAL=$(adb devices | awk '/^emulator-[0-9]+\tdevice/{print $1; exit}')
[ -n "$SERIAL" ] || { echo "No emulator running." >&2; exit 1; }
export ANDROID_SERIAL=$SERIAL

dump() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb shell cat /sdcard/ui.xml > "$UI"; }

# tap "text" [n]: taps the n-th element whose text/content-desc contains "text".
tap() {
  dump
  local xy
  xy=$(python3 - "$UI" "$1" "${2:-1}" <<'PY'
import re, sys, html
ui, target, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
hits = []
for m in re.finditer(r'<node [^>]*>', open(ui).read()):
    t = m.group(0)
    label = html.unescape(' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"', t)))
    if target in label:
        b = list(map(int, re.findall(r'\d+', re.search(r'bounds="([^"]*)"', t).group(1))))
        hits.append(f"{(b[0] + b[2]) // 2} {(b[1] + b[3]) // 2}")
print(hits[n - 1] if len(hits) >= n else '')
PY
)
  [ -n "$xy" ] || { echo "Not found on screen: $1" >&2; return 1; }
  adb shell input tap $xy
}

# wait_for "text": waits up to 3 minutes for the text to show up.
wait_for() {
  for _ in $(seq 1 60); do
    dump
    grep -q "$1" "$UI" && return 0
    sleep 3
  done
  echo "Timed out waiting for: $1" >&2
  return 1
}

shot() { sleep "${2:-2}"; adb exec-out screencap -p > "$OUT/$1.png"; echo "saved $1.png"; }

demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }

if [ "${SKIP_BUILD:-0}" != 1 ]; then
  (cd "$ROOT" && flutter build apk --profile --dart-define=FOLEGO_DEMO=true)
fi

# Fixed clock so the demo history always lands on the same weeks.
adb root >/dev/null; sleep 2; adb wait-for-device
adb shell cmd alarm set-timezone America/Sao_Paulo
adb shell settings put global auto_time 0
adb shell date 113012002026.00 >/dev/null

adb install -r "$APK" >/dev/null
adb shell pm clear "$PKG" >/dev/null
adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS

adb shell settings put global sysui_demo_allowed 1
demo enter
demo clock -e hhmm 1200
demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4 -e fully true -e mobile hide
demo notifications -e visible false

adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
wait_for "Bora, Marina"
shot 01-today 3

tap "Começar treino"; wait_for "Lançar série 1"
tap "Lançar série 1"
shot 02-workout 2
adb shell input keyevent 4; sleep 2

tap "Guia 3 de 5"; shot 03-body 3
tap "Guia 4 de 5"; shot 04-progress 3

tap "Guia 5 de 5"; sleep 2
tap "Extrato semanal"; wait_for "23/11 a 29/11"
tap "23/11 a 29/11"; shot 05-weekly-statement 3
adb shell input keyevent 4; sleep 1; adb shell input keyevent 4; sleep 2

tap "Ficha de treino"; shot 06-plan 3
adb shell input keyevent 4

demo exit
adb shell settings put global auto_time 1
rm -f "$UI"
echo "Done: $OUT"
