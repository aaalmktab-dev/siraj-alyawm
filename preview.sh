#!/usr/bin/env bash
# Private candidate build of «سِراج اليوم»: the Quran reader back, on the Amiri font
# and the same Uthmani text the app already bundled.
#   preview.sh build    restore + build + verify signing and version
#   preview.sh shots    install on an emulator, take before/after screenshots
#   preview.sh publish  attach the APK and screenshots to a DRAFT release (nothing published)
set -euo pipefail

PKG=com.annutqu.siraj_alyawm
APK=build/app/outputs/flutter-apk/app-release.apk
SHOTS=/tmp/shots
BASE_COMMIT=5b73c60
TAG=preview-quran-1.4.7
REPO=aaalmktab-dev/siraj-alyawm
CAND=/tmp/siraj-candidate-1.4.7.apk
SUMMARY=${GITHUB_STEP_SUMMARY:-/dev/null}

log() { echo; echo "########## $* ##########"; }
sum() { echo "$*" >> "$SUMMARY"; echo "SUMMARY: $*"; }

build_phase() {
  log "1/4 restore the Quran reader and its bundled Uthmani text (from $BASE_COMMIT = 1.4.3)"
  git show "$BASE_COMMIT:quran_screen.dart" > quran_screen.dart
  mkdir -p assets/data/quran
  for i in $(seq -w 1 114); do
    git show "$BASE_COMMIT:assets/data/quran/surah_$i.json" > "assets/data/quran/surah_$i.json"
  done
  echo "surah files: $(ls assets/data/quran | wc -l)"
  du -sh assets/data/quran

  echo "--- the bundled edition carries the basmala inside verse 1; strip it (all but 1 and 9) ---"
  python3 - <<'PYFIX'
import glob, json, unicodedata
BASE = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'
def norm(s):
    return ''.join(c for c in s if unicodedata.category(c) not in ('Mn', 'Cf'))
target = norm(BASE)
fixed = 0
for path in sorted(glob.glob('assets/data/quran/surah_*.json')):
    n = int(path.rsplit('_', 1)[1].split('.')[0])
    if n in (1, 9):
        continue
    data = json.load(open(path, encoding='utf-8'))
    first = data[0]['text']
    if not norm(first).startswith(target):
        continue
    seen = 0
    cut = 0
    for i, ch in enumerate(first):
        if unicodedata.category(ch) in ('Mn', 'Cf'):
            continue
        if seen < len(target):
            seen += 1
            cut = i + 1
    rest = first[cut:]
    i = 0
    while i < len(rest) and (unicodedata.category(rest[i]) in ('Mn', 'Cf') or rest[i].isspace()):
        i += 1
    data[0]['text'] = rest[i:]
    json.dump(data, open(path, 'w', encoding='utf-8'), ensure_ascii=False)
    fixed += 1
print('basmala stripped from verse 1 in', fixed, 'surahs')
left = 0
for path in sorted(glob.glob('assets/data/quran/surah_*.json')):
    n = int(path.rsplit('_', 1)[1].split('.')[0])
    if n in (1, 9):
        continue
    data = json.load(open(path, encoding='utf-8'))
    if norm(data[0]['text']).startswith(target):
        left += 1
print('surahs still carrying it:', left)
s2 = json.load(open('assets/data/quran/surah_002.json', encoding='utf-8'))
print('2:1 =', s2[0]['text'])
print('2:2 =', s2[1]['text'][:40])
assert left == 0, 'basmala still inside verse 1'
PYFIX
  sum "- Quran reader restored from 1.4.3 with $(ls assets/data/quran | wc -l) bundled surah files"

  log "2/4 version 1.4.7+21 and the tab label back to «القرآن»"
  python3 - <<'PY'
from pathlib import Path
def patch(path, old, new):
    p = Path(path)
    t = p.read_text(encoding='utf-8')
    if old not in t:
        raise SystemExit(f'not found in {path}: {old!r}')
    p.write_text(t.replace(old, new, 1), encoding='utf-8')
    print('patched', path)
patch('pubspec.yaml', 'version: 1.4.6+20', 'version: 1.4.7+21')
patch('update_service.dart', "currentVersion = '1.4.6';", "currentVersion = '1.4.7';")
patch('main_shell.dart', "label: 'قصص',", "label: 'القرآن',")
PY
  python3 - <<'PYQ'
from pathlib import Path
p = Path('pubspec.yaml')
t = p.read_text(encoding='utf-8')
if 'assets/data/quran/' in t:
    print('pubspec already declares assets/data/quran/')
else:
    if '    - assets/data/\n' not in t:
        raise SystemExit('pubspec asset block not found')
    t = t.replace('    - assets/data/\n', '    - assets/data/\n    - assets/data/quran/\n', 1)
    p.write_text(t, encoding='utf-8')
    print('pubspec: declared assets/data/quran/ so the surah files are packaged')
PYQ
  grep -n 'assets/data/quran/' pubspec.yaml || true
  grep -n '^version:' pubspec.yaml
  grep -n 'currentVersion =' update_service.dart
  grep -n "label: 'القرآن'" main_shell.dart

  log "3/4 build with the repository's own release steps"
  python3 -c 'import yaml' 2>/dev/null || python3 -m pip install --quiet pyyaml
  python3 - <<'PY'
import os, subprocess, sys, yaml
wf = yaml.safe_load(open('.github/workflows/build_apk.yml', encoding='utf-8'))
for step in wf['jobs']['build_android']['steps']:
    if 'run' not in step:
        continue
    print(f"\n===== repo build step: {step.get('name')} =====", flush=True)
    rc = subprocess.run(['bash', '-eo', 'pipefail', '-c', step['run']], env=os.environ).returncode
    if rc:
        sys.exit(f'step failed ({rc}): {step.get("name")}')
PY

  log "4/4 verify the built APK"
  set +e
  ls -l "$APK"
  BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
  echo "build-tools: $BT"
  "$BT/aapt2" dump badging "$APK" | grep -E '^package:' | head -1
  "$BT/apksigner" verify --print-certs "$APK" > /tmp/cert-candidate.txt
  grep -iE 'certificate (DN|SHA-256)' /tmp/cert-candidate.txt | head -4
  curl -fsSL -o /tmp/release-1.4.6.apk "https://github.com/$REPO/releases/download/v1.4.6/siraj-alyawm.apk"
  "$BT/aapt2" dump badging /tmp/release-1.4.6.apk | grep -E '^package:' | head -1
  "$BT/apksigner" verify --print-certs /tmp/release-1.4.6.apk > /tmp/cert-release.txt
  CAND_CERT=$(grep -im1 'SHA-256 digest' /tmp/cert-candidate.txt | awk '{print $NF}')
  REL_CERT=$(grep -im1 'SHA-256 digest' /tmp/cert-release.txt | awk '{print $NF}')
  echo "candidate certificate   : ${CAND_CERT:-NONE}"
  echo "released 1.4.6 cert     : ${REL_CERT:-NONE}"
  unzip -p "$APK" lib/arm64-v8a/libapp.so > /tmp/libapp.so
  echo "--- version constants inside the compiled snapshot ---"
  strings /tmp/libapp.so | grep -xE '1\.4\.[0-9]+' | sort | uniq -c
  QCOUNT=$(unzip -l "$APK" | grep -c 'assets/data/quran/surah_')
  echo "--- bundled Quran files in the APK: $QCOUNT"
  sum "- bundled surah files inside the APK: $QCOUNT"
  echo "--- source sha256 of surah_002.json: $(sha256sum assets/data/quran/surah_002.json | awk '{print $1}')"
  echo "--- surah 2 verse 1 as it sits inside the built APK:"
  unzip -p "$APK" assets/flutter_assets/assets/data/quran/surah_002.json > /tmp/apk_s2.json 2>/dev/null || unzip -p "$APK" assets/data/quran/surah_002.json > /tmp/apk_s2.json
  APK21=$(python3 -c "import json;d=json.load(open('/tmp/apk_s2.json',encoding='utf-8'));print(d[0]['text'])")
  echo "APK 2:1 = $APK21"
  sum "- 2:1 as packaged inside the APK: $APK21"
  unzip -l "$APK" | grep -E 'assets/fonts/(Amiri|Cairo)-Regular' | awk '{print $1, $4}'
  sum "- APK: $(ls -l "$APK" | awk '{print $5}') bytes"
  sum "- signing certificate SHA-256: ${CAND_CERT:-NONE}"
  sum "- released 1.4.6 certificate SHA-256: ${REL_CERT:-NONE}"
  if [ -n "$CAND_CERT" ] && [ "$CAND_CERT" = "$REL_CERT" ]; then
    echo "SIGNING OK: identical certificate, so Android accepts it as an update over 1.4.6"
    sum "- SIGNING OK: same certificate as 1.4.6, so it installs over it"
  else
    echo "SIGNING CHECK FAILED"
    sum "- SIGNING CHECK FAILED"
    exit 1
  fi
  cp "$APK" "$CAND"
  curl -fsSL -o /tmp/release-1.4.2.apk "https://github.com/$REPO/releases/download/v1.4.2/siraj-alyawm.apk"
  ls -l "$CAND" /tmp/release-1.4.6.apk /tmp/release-1.4.2.apk
  set -e
}

boot_emulator() {
  export ANDROID_HOME=${ANDROID_HOME:-/usr/local/lib/android/sdk}
  export ANDROID_SDK_ROOT=$ANDROID_HOME
  export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
  echo "=== host ==="
  nproc; free -g | head -2; df -h / | tail -1
  KVM=$(ls -l /dev/kvm 2>&1); echo "$KVM"; sum "- /dev/kvm: $KVM"
  FLAGS=$(grep -cE 'vmx|svm' /proc/cpuinfo); echo "vmx/svm flags: $FLAGS"; sum "- vmx/svm flags: $FLAGS"
  sudo chmod 666 /dev/kvm 2>/dev/null || echo "no kvm to chmod"
  command -v adb emulator sdkmanager avdmanager
  echo "=== install system image ==="
  export ANDROID_AVD_HOME=${ANDROID_AVD_HOME:-$HOME/.android/avd}
  mkdir -p "$ANDROID_AVD_HOME"
  SDKM=$(command -v sdkmanager || echo "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager")
  AVDM=$(command -v avdmanager || echo "$ANDROID_HOME/cmdline-tools/latest/bin/avdmanager")
  EMU=$(command -v emulator || echo "$ANDROID_HOME/emulator/emulator")
  echo "sdkmanager=$SDKM avdmanager=$AVDM emulator=$EMU"
  sum "- sdkmanager=$SDKM avdmanager=$AVDM"
  ( yes | "$SDKM" --licenses > /tmp/sdk.log 2>&1 ) || true
  ( yes | "$SDKM" --install "system-images;android-30;default;x86_64" "platform-tools" "emulator" >> /tmp/sdk.log 2>&1 ) || true
  echo "sdk tail: $(tail -3 /tmp/sdk.log | tr '\n' ' ')"
  sum "- sdk tail: $(tail -3 /tmp/sdk.log | tr '\n' ' ' | cut -c1-500)"
  echo no | "$AVDM" create avd -n siraj -k "system-images;android-30;default;x86_64" -d pixel_5 --force --path "$ANDROID_AVD_HOME/siraj.avd" > /tmp/avd.log 2>&1
  echo "avd rc=$?"; cat /tmp/avd.log
  sum "- avd create log: $(tail -5 /tmp/avd.log | tr '\n' ' ' | cut -c1-500)"
  ls -l "$ANDROID_AVD_HOME"
  sum "- avd dir: $(ls "$ANDROID_AVD_HOME" | tr '\n' ' ')"
  sum "- avd list: $("$AVDM" list avd 2>&1 | head -8 | tr '\n' ' ' | cut -c1-500)"
  echo "=== accel check ==="
  ACCEL=$("$EMU" -accel-check 2>&1 | tr '\n' ' '); echo "$ACCEL"; sum "- accel-check: $ACCEL"
  echo "=== launch ==="
  nohup "$EMU" -avd siraj -no-window -no-audio -no-boot-anim -no-snapshot -no-metrics -gpu swiftshader_indirect -camera-back none -camera-front none -memory 2048 -cores 2 > /tmp/emu.log 2>&1 &
  adb start-server
  local b=""
  sleep 15; echo "--- first emulator log lines ---"; head -20 /tmp/emu.log
  for i in $(seq 1 72); do
    b=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
    if [ "$b" = "1" ]; then echo "booted after $((i*5))s"; break; fi
    sleep 5
  done
  echo "boot_completed=${b:-NONE}"
  sum "- boot_completed: ${b:-NONE}"
  tail -25 /tmp/emu.log
  sum "- emulator log tail: $(tail -8 /tmp/emu.log | tr '\n' ' ' | cut -c1-900)"
  adb devices
  [ "$b" = "1" ] || return 1
  adb shell input keyevent 82 >/dev/null 2>&1
  sleep 3
  return 0
}

shots_phase() {
  set +e
  mkdir -p "$SHOTS"
  if ! boot_emulator; then
    echo "EMULATOR DID NOT BOOT"
    sum "- EMULATOR DID NOT BOOT (see log)"
    exit 1
  fi
  adb devices
  adb shell wm size
  adb shell wm density
  adb shell getprop ro.build.version.sdk
  adb shell settings get secure navigation_mode
  adb shell screencap -p /sdcard/s.png; adb pull /sdcard/s.png "$SHOTS/00-device.png" >/dev/null 2>&1
  for s in window_animation_scale transition_animation_scale animator_duration_scale; do
    adb shell settings put global "$s" 0 >/dev/null 2>&1
  done

  cat > /tmp/prefs.xml <<'XML'
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
    <boolean name="flutter.privacy_policy_accepted_v1" value="true" />
    <double name="flutter.reader_font_size" value="30.0" />
    <int name="flutter.reader_bg_mode" value="0" />
</map>
XML

  shot() { adb shell screencap -p /sdcard/s.png >/dev/null 2>&1; adb pull /sdcard/s.png "$SHOTS/$1.png" >/dev/null 2>&1; echo "  shot $1"; }
  tap() { adb shell input tap "$1" "$2" >/dev/null 2>&1; sleep 2; }
  swipe_up() { adb shell input swipe 540 1900 540 900 400 >/dev/null 2>&1; sleep 2; }
  back() { adb shell input keyevent 4 >/dev/null 2>&1; sleep 2; }
  dump_ui() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml "$SHOTS/$1.xml" >/dev/null 2>&1; echo "  ui dump $1: $(wc -c < "$SHOTS/$1.xml" 2>/dev/null) bytes"; }
  stop_app() { adb shell am force-stop "$PKG" >/dev/null 2>&1; sleep 1; }
  launch() { adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10; }
  grant_perms() {
    for p in ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION POST_NOTIFICATIONS; do
      adb shell pm grant "$PKG" "android.permission.$p" >/dev/null 2>&1
    done
  }
  write_prefs() {
    adb root >/dev/null 2>&1; sleep 3; adb wait-for-device
    adb push /tmp/prefs.xml /data/local/tmp/prefs.xml >/dev/null 2>&1
    adb shell "mkdir -p /data/data/$PKG/shared_prefs"
    adb shell "cp /data/local/tmp/prefs.xml /data/data/$PKG/shared_prefs/FlutterSharedPreferences.xml"
    adb shell "chown -R \$(stat -c '%u:%g' /data/data/$PKG) /data/data/$PKG/shared_prefs"
    adb shell "chmod 660 /data/data/$PKG/shared_prefs/FlutterSharedPreferences.xml"
    adb shell "restorecon -R /data/data/$PKG/shared_prefs" >/dev/null 2>&1
    echo "  prefs now: $(adb shell cat /data/data/$PKG/shared_prefs/FlutterSharedPreferences.xml | tr '\n' ' ')"
  }
  version() { adb shell dumpsys package "$PKG" | grep -E 'versionName|versionCode=' | head -2; }

  quran_sequence() {
    local p="$1"
    launch
    shot "$p-00-home"
    tap 762 2070
    tap 762 2070
    shot "$p-01-quran-list"
    tap 540 857
    sleep 3
    shot "$p-02-fatihah"
    back
    tap 540 641
    adb shell input text "2" >/dev/null 2>&1
    sleep 2
    shot "$p-03-search-2"
    tap 540 857
    sleep 3
    shot "$p-04-baqarah-top"
    tap 540 700
    sleep 3
    shot "$p-04b-tafsir-first-ayah"
    back
    swipe_up; shot "$p-05-baqarah-scroll1"
    swipe_up; shot "$p-06-baqarah-scroll2"
    swipe_up; shot "$p-07-baqarah-scroll3"
    back
    stop_app
  }

  log "BEFORE — released 1.4.2, the build where the marks collided (bundled mushaf on Cairo)"
  adb uninstall "$PKG" >/dev/null 2>&1
  adb install -r /tmp/release-1.4.2.apk
  version
  grant_perms
  write_prefs
  quran_sequence before

  log "UPGRADE TEST — install released 1.4.6, then the candidate over it, no uninstall"
  adb uninstall "$PKG" >/dev/null 2>&1
  adb install -r /tmp/release-1.4.6.apk
  version
  grant_perms
  write_prefs
  echo "--- adb install -r of the candidate (this is the upgrade) ---"
  if adb install -r "$CAND"; then
    echo "UPGRADE OK: candidate installed over 1.4.6"
    sum "- UPGRADE OK: candidate installed over released 1.4.6 with adb install -r"
  else
    echo "UPGRADE FAILED"
    sum "- UPGRADE FAILED"
    exit 1
  fi
  version | tee /tmp/version-after.txt
  sum "- after upgrade: $(tr '\n' ' ' < /tmp/version-after.txt)"
  echo "  prefs after upgrade: $(adb shell ls /data/data/$PKG/shared_prefs/ | tr '\n' ' ')"

  log "AFTER — candidate 1.4.7"
  adb shell pm clear "$PKG" >/dev/null 2>&1
  grant_perms
  write_prefs
  adb shell svc wifi disable >/dev/null 2>&1; adb shell svc data disable >/dev/null 2>&1
  adb shell settings put global airplane_mode_on 1 >/dev/null 2>&1
  adb shell am broadcast -a android.intent.action.AIRPLANE_MODE --ez state true >/dev/null 2>&1
  log "network OFF for the Quran screenshots: proves whether the page comes from the bundled file or the network"
  quran_sequence after
  adb shell settings put global airplane_mode_on 0 >/dev/null 2>&1
  adb shell am broadcast -a android.intent.action.AIRPLANE_MODE --ez state false >/dev/null 2>&1
  adb shell svc wifi enable >/dev/null 2>&1; adb shell svc data enable >/dev/null 2>&1
  sleep 3
  launch
  tap 93 2070
  sleep 2
  shot after-10-more-top
  swipe_up; shot after-11-more-2
  swipe_up; shot after-12-more-3
  swipe_up; shot after-13-more-4
  swipe_up; shot after-17-more-5
  tap 540 2070
  sleep 2
  shot after-14-adhkar
  tap 316 2070
  sleep 2
  shot after-15-habits
  tap 987 2070
  sleep 2
  shot after-16-prayer-times

  log "crash scan"
  adb logcat -d -b crash | tail -30
  echo "--- flutter errors ---"
  adb logcat -d | grep -E 'FATAL EXCEPTION|E/flutter' | tail -15
  ls -l "$SHOTS"
  sum "- screenshots: $(ls "$SHOTS"/*.png 2>/dev/null | wc -l)"
}

publish_phase() {
  log "publish the DRAFT preview (not published; the app's update check ignores drafts)"
  ls -l "$SHOTS" || true
  files=()
  if [ -f "$CAND" ]; then files+=("$CAND"); fi
  for f in "$SHOTS"/*.png; do if [ -f "$f" ]; then files+=("$f"); fi; done
  if [ ${#files[@]} -eq 0 ]; then echo "nothing to publish"; return 0; fi
  echo "assets: ${files[*]}"
  gh release create "$TAG" --draft --repo "$REPO" \
    --title "معاينة خاصة: القرآن بخط أميري — 1.4.7" \
    --notes "بناء خاص للمعاينة فقط، غير منشور." \
    "${files[@]}" || gh release upload "$TAG" "${files[@]}" --clobber --repo "$REPO"
  gh release view "$TAG" --repo "$REPO" --json url -q .url || true
}

case "${1:-}" in
  build) build_phase ;;
  shots) shots_phase ;;
  publish) publish_phase ;;
  *) echo "usage: $0 build|shots|publish"; exit 2 ;;
esac

# run-tag: r12
