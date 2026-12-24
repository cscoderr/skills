#!/bin/zsh
# capture.sh <app folder> <study folder> <frames> [simulator udid]
#   capture.sh ~/dev/my_app study 0:600:15,33
# Analyzes, builds the demo, installs it on a booted simulator and saves the
# exact frames to <study>/app. Stops at the first failure, and the previous
# frames are set aside first, so a stale build can never be compared by mistake.
set -e
[[ -f "$1/pubspec.yaml" && -d "$2" && -n "$3" ]] || { sed -n '2,7p' "$0"; exit 1; }
app=${1:a}; study=${2:a}; want=$3
booted=(${(f)"$(xcrun simctl list devices booted | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}')"})
if [[ -n "$4" ]]; then dev=$4
elif (( ${#booted} == 1 )); then dev=$booted[1]
else echo "Give the simulator's udid: ${#booted} are booted."; exit 1; fi
run=run$(date +%s)$RANDOM
[[ ! -e "$study/app" ]] || { mkdir -p "$study/old"; mv "$study/app" "$study/old/$run"; }
cd "$app"
flutter analyze || exit 1
flutter build ios --simulator --debug --dart-define=DEMO=true > "$study/build.log" 2>&1 || { tail -30 "$study/build.log"; exit 1; }
bundle=build/ios/iphonesimulator/Runner.app
id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' $bundle/Info.plist)
xcrun simctl terminate $dev $id 2>/dev/null || true
xcrun simctl install $dev $bundle
box=$(xcrun simctl get_app_container $dev $id data)
mkdir -p "$box/tmp"
print -r -- "{\"run\":\"$run\",\"frames\":\"$want\"}" > "$box/tmp/capture_request.json"
xcrun simctl launch $dev $id >/dev/null
for i in {1..240}; do [[ -f "$box/tmp/capture/$run/done" ]] && break; sleep .25; done
[[ -f "$box/tmp/capture/$run/done" ]] || { echo "The capture did not finish. Look at the simulator for an error."; exit 1; }
cp -R "$box/tmp/capture/$run" "$study/app"
echo "$(ls "$study"/app/*.png | wc -l | tr -d ' ') frames in $study/app"
