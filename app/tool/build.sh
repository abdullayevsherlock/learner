#!/bin/zsh
# Builds the APK for the owner's phone, with the key of the backend in it.
#
#   app/tool/build.sh                          the real one: the key is read from the monoblock, and saved nowhere
#   LRN_KEY=x LRN_URL=http://… app/tool/build.sh    a test one, for another backend
#
# Do not open the real one on the test phone: it would sync with the owner's real cards.
set -eu
cd ${0:A:h}/..
repo='~/131/github.com/abdullayevsherlock/m-sync-api'
key=${LRN_KEY:-$(ssh 10.42.0.1 "direnv exec $repo printenv LRN_KEY" 2>/dev/null)}
[[ -n $key ]] || { print -u2 "No key: is the MacBook on the monoblock's Wi-Fi?"; exit 1 }
flutter build apk --release --target-platform android-arm64 \
  --dart-define=LRN_KEY=$key ${LRN_URL:+--dart-define=LRN_URL=$LRN_URL}
