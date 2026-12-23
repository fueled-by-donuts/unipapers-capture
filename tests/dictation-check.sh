#!/bin/bash
# Dictation check: feeds a synthesized recording through the real controller and asserts two things.
#   1. Text typed into the box while dictating is still there at the end.
#   2. After Clear mid-dictation, the box stays empty.
# Needs Speech Recognition permission for the test build, network access, and about 2 minutes.
# The test build runs as a launchd job: a process started from an agent tool call can be killed after ~2 minutes.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d /tmp/unipapers-dictation.XXXXXX)
app="$work/T.app"
mkdir -p "$app/Contents/MacOS"
cp src/Info.plist "$app/Contents/Info.plist"
swiftc -O src/UnipapersCapture.swift -o "$app/Contents/MacOS/UnipapersCapture" \
  -framework AppKit -framework Carbon -framework Speech -framework AVFoundation
codesign --force --sign - "$app"

python3 - > "$work/script.txt" <<'EOF'
points = ["the library is quiet in the morning", "a good argument starts with a question",
          "most students read the conclusion first", "footnotes carry the real disagreement",
          "the committee asked for a clearer thesis", "a draft improves most when it is read aloud",
          "the archive closes early on friday", "every claim needs a source that can be opened",
          "the seminar room smells of old coffee", "a short paragraph is easier to defend",
          "the reviewer disliked the second chapter", "good notes save a week of rewriting",
          "the bus to campus runs every ten minutes", "a thesis is a promise the paper has to keep",
          "the printer on the third floor is broken again", "citations are a map of who talked to whom",
          "the lecture ran twenty minutes over", "a clear title saves the reader an hour",
          "the proof was shorter than anyone expected", "the evening class begins at seven",
          "a counterexample is worth ten examples", "the grant deadline moved to november"]
for i, p in enumerate(points, 1):
    print(f"Point {i}. {p.capitalize()}.")
EOF
say -v Samantha -f "$work/script.txt" -o "$work/speech.aiff"

uid=$(id -u)
run() {   # name seconds [extra env xml]
  local name=$1 secs=$2 extra=${3:-}
  cat > "$work/$name.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>ai.universitypapers.capture.check.$name</string>
<key>ProgramArguments</key><array><string>$app/Contents/MacOS/UnipapersCapture</string><string>--dictation-test</string><string>$work/$name.log</string></array>
<key>EnvironmentVariables</key><dict><key>UNIPAPERS_TEST_AUDIO</key><string>$work/speech.aiff</string><key>UNIPAPERS_TEST_SECONDS</key><string>$secs</string>$extra</dict>
<key>RunAtLoad</key><true/>
</dict></plist>
EOF
  launchctl bootstrap "gui/$uid" "$work/$name.plist"
}
run typing 70
run clear 70 "<key>UNIPAPERS_TEST_CLEAR_AT</key><string>45</string>"
sleep 80
launchctl bootout "gui/$uid/ai.universitypapers.capture.check.typing" 2>/dev/null || true
launchctl bootout "gui/$uid/ai.universitypapers.capture.check.clear" 2>/dev/null || true

fail=0
grep -q "dictating=true" "$work/typing.log" || { echo "FAIL: dictation never started; allow Speech Recognition for the test build and rerun"; exit 1; }
last=$(grep "dictating=" "$work/typing.log" | tail -1)
[[ "$last" == *"typedKept=true"* ]] && echo "ok: typed text survived dictation" || { echo "FAIL: typed text was overwritten: $last"; fail=1; }
chars=$(grep "dictating=" "$work/typing.log" | tail -1 | sed -E 's/.*chars=([0-9]+).*/\1/')
[ "$chars" -gt 500 ] && echo "ok: dictation produced $chars chars" || { echo "FAIL: only $chars chars dictated"; fail=1; }
after=$(grep "dictating=" "$work/clear.log" | tail -1 | sed -E 's/.*chars=([0-9]+).*/\1/')
[ "$after" -eq 0 ] && echo "ok: box stayed empty after Clear" || { echo "FAIL: $after chars came back after Clear"; fail=1; }
[ $fail -eq 0 ] && echo "dictation-check OK ($work)" || exit 1
