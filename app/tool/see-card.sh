#!/bin/zsh
# Shows html cards before they are sent: both sides, by day, by night, and on a small phone with big letters.
#
#   app/tool/see-card.sh cards.json [seconds…]     the same JSON as for the a2l skill; a picture for each moment
#                                                  of the animation
#
# Prints the paths of the pictures. They are in a temporary folder, because this repo is public and cards are not.
set -eu
json=${1:A}; shift
cd ${0:A:h}/..
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
out=$(mktemp -d)
CARD=$json OUT=$out flutter test --no-pub tool/see_card.dart > $out/log.txt 2>&1 || { cat $out/log.txt; exit 1 }

# Headless Chrome sometimes draws the picture and then does not close, or hangs: each one is closed after it.
shoot() {
  local page=$1 at=$2 picture=${1:r}-${2}s.png try pid
  for try in 1 2; do
    "$chrome" --headless=new --user-data-dir=$(mktemp -d $out/chrome.XXXX) --allow-file-access-from-files --hide-scrollbars \
      --window-size=2252,754 --virtual-time-budget=2000 --screenshot=$picture "file://$page#$at" >/dev/null 2>&1 &
    pid=$!
    repeat 150 { [[ -s $picture ]] && break; sleep .1 }
    sleep .3
    kill $pid 2>/dev/null || true
    [[ -s $picture ]] && { print $picture; return }
  done
  print -u2 "No picture of $page at $at s"
}

for page in $out/<->.html; do
  for at in ${@:-1}; do
    shoot $page $at &
    while (( ${#jobstates} >= 4 )); do sleep .1; done
  done
done
wait
