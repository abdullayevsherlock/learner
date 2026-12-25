#!/bin/zsh
# Starts an empty Android 16 test phone without a window, the size of the owner's phone
# (1080 x 2412). It lives in a temporary folder; the emulators in Android Studio are not touched.
#
#   app/tool/test-phone.sh          start it and wait until it is ready (about 40 s)
#   app/tool/test-phone.sh stop     stop it and delete it
set -eu
sdk=~/Library/Android/sdk
adb=$sdk/platform-tools/adb
home=${TMPDIR:-/tmp}/learner-test-phone
image=system-images/android-36.1/google_apis_playstore/arm64-v8a/

if [[ ${1:-} == stop ]]; then
  $adb -s emulator-5580 emu kill || true
  sleep 3
  rm -rf "$home"
  exit
fi

mkdir -p "$home/learner.avd"
print "path=$home/learner.avd\ntarget=android-36.1" > "$home/learner.ini"
cat > "$home/learner.avd/config.ini" <<CONFIG
AvdId=learner
PlayStore.enabled=true
abi.type=arm64-v8a
disk.dataPartition.size=4G
hw.cpu.arch=arm64
hw.cpu.ncore=4
hw.gpu.enabled=yes
hw.gpu.mode=auto
hw.keyboard=no
hw.lcd.density=420
hw.lcd.height=2412
hw.lcd.width=1080
hw.ramSize=2048
image.sysdir.1=$image
tag.id=google_apis_playstore
CONFIG

ANDROID_AVD_HOME=$home nohup $sdk/emulator/emulator -avd learner -port 5580 \
  -gpu host -no-window -no-audio -no-boot-anim -no-snapshot > "$home/log.txt" 2>&1 &

for i in {1..90}; do
  if [[ "$($adb -s emulator-5580 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; then
    print "Ready: emulator-5580"
    exit
  fi
  sleep 1
done
print "It did not start. See $home/log.txt"
exit 1
