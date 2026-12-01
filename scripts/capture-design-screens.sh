#!/bin/zsh
# Captures the built app's screens on a simulator for specs/ios/design/screens/built/.
#
#   scripts/capture-design-screens.sh                        # iPhone 17 Pro, iOS 26.5
#   scripts/capture-design-screens.sh "iPhone 17" 26.5       # another installed simulator
#
# Builds the Debug app, boots the simulator if needed, and launches the app once per screen with saved data
# seeded through launch arguments, as the accessibility audit does; nothing is written to the app's own storage.
# It sets the status bar to 9:41, switches the simulator's appearance for the dark set, and puts both back
# afterwards. Use a simulator you are not using. Screenshots are JPEG, scaled to 600 pixels wide.
set -euo pipefail

device_name="${1:-iPhone 17 Pro}"
os_version="${2:-26.5}"
root="${0:A:h:h}"
out="$root/specs/ios/design/screens/built"
derived=/tmp/FocusTimerDerivedData
bundle=com.ebochkarev.FocusTimer
app="$derived/Build/Products/Debug-iphonesimulator/FocusTimer.app"

udid=$(xcrun simctl list devices available | awk -v os="-- iOS $os_version --" -v name="$device_name (" '
    $0 ~ /^-- / { in_os = ($0 == os); next }
    in_os && index($0, name) == 5 { match($0, /\([0-9A-F-]+\)/); print substr($0, RSTART + 1, RLENGTH - 2); exit }')
if [[ -z "$udid" ]]; then
    echo "No available simulator named \"$device_name\" on iOS $os_version (see xcrun simctl list devices)." >&2
    exit 1
fi

xcodebuild -project "$root/ios/FocusTimer/FocusTimer.xcodeproj" -scheme FocusTimer -configuration Debug \
    -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath "$derived" \
    CODE_SIGNING_ALLOWED=NO -quiet build

xcrun simctl boot "$udid" 2>/dev/null || true
xcrun simctl bootstatus "$udid" >/dev/null
original_appearance=$(xcrun simctl ui "$udid" appearance)
restore() {
    xcrun simctl ui "$udid" appearance "$original_appearance" 2>/dev/null || true
    xcrun simctl status_bar "$udid" clear 2>/dev/null || true
    xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
}
trap restore EXIT
xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 \
    --wifiBars 3 --cellularBars 4
xcrun simctl install "$udid" "$app"
mkdir -p "$out"

# JSON, as the app saves it, as an old-style property-list data literal for the argument domain.
plist_data() { print -n "<$(print -n "$1" | xxd -p | tr -d '\n')>" }

seed_state() {
    local now=$(( $(date +%s) - 978307200 ))   # seconds since 2001, as Foundation stores dates
    local cycle=$(uuidgen)
    case "$1" in
        idle)            print -n '{"phase":"idle","paused":false}' ;;
        focus-running)   print -n "{\"phase\":\"runningA\",\"endTimestamp\":$(( now + 750 )),\"paused\":false,\"cycleID\":\"$cycle\"}" ;;
        focus-paused)    print -n "{\"phase\":\"runningA\",\"paused\":true,\"remainingSeconds\":750,\"cycleID\":\"$cycle\"}" ;;
        focus-complete)  print -n "{\"phase\":\"runningA\",\"endTimestamp\":$(( now - 5 )),\"paused\":false,\"cycleID\":\"$cycle\"}" ;;
        break-running)   print -n "{\"phase\":\"runningB\",\"endTimestamp\":$(( now + 200 )),\"paused\":false,\"cycleID\":\"$cycle\"}" ;;
        cycle-complete)  print -n "{\"phase\":\"runningB\",\"endTimestamp\":$(( now - 5 )),\"paused\":false,\"cycleID\":\"$cycle\"}" ;;
    esac
}

# capture NAME SCREEN [extra launch arguments...]
capture() {
    local name="$1" screen="$2"
    shift 2
    xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
    xcrun simctl launch "$udid" "$bundle" \
        -config "$(plist_data '{"durationASeconds":1500,"durationBSeconds":300}')" \
        -state "$(plist_data "$(seed_state "$screen")")" \
        -schemaVersion "$(plist_data 3)" \
        -debugSecondsPerMinute 60 "$@" >/dev/null
    sleep 3
    xcrun simctl io "$udid" screenshot --type=jpeg "$out/$name.jpg" >/dev/null 2>&1
    sips --resampleWidth 600 -s formatOptions 80 "$out/$name.jpg" >/dev/null
    print "captured $name"
}

screens=(idle focus-running focus-paused focus-complete break-running cycle-complete)

xcrun simctl ui "$udid" appearance light
for screen in $screens; do capture "light-$screen" "$screen"; done
for screen in idle focus-running; do
    capture "light-largest-text-$screen" "$screen" -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL
done

xcrun simctl ui "$udid" appearance dark
for screen in $screens; do capture "dark-$screen" "$screen"; done

print "wrote $out"
