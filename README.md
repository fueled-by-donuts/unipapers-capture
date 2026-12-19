# Unipapers Capture

A small macOS menu-bar app that captures an idea by voice or text and hands it to an AI agent that writes it up as a paper for [universitypapers.ai](https://universitypapers.ai).

Press **⌘U** anywhere: the popup opens and starts listening. Press **⌘U** again to stop. The text stays so you can edit it. Press **⌘↩** to send. Each send starts a [T3 Code](https://t3.codes) thread in the project you configure; that thread writes the paper. **⌃⌥⌘P** opens the popup without listening, and **Esc** closes it.

Every popup shows an **AI** tag. After you send, it reads **AI WRITING** until the thread has started.

## Setup

Requires macOS 13+, Xcode command-line tools and the `t3` CLI.

```sh
./build.sh                                   # builds and installs ~/Applications/UnipapersCapture.app
mkdir -p ~/.config/unipapers-capture
cp config.example.json ~/.config/unipapers-capture/config.json   # set projectPath (and t3Bin if it isn't on a standard path)
cp message.example.txt ~/.config/unipapers-capture/message.txt   # optional: the instruction sent with each capture
open ~/Applications/UnipapersCapture.app
```

`message.txt` is the whole instruction the agent receives. `{{CAPTURE}}` and `{{DATE}}` are filled in. Without the file, a short generic instruction is used. Nothing about your project, machines or publishing steps lives in this repository.

The first ⌘U asks for Speech Recognition and Microphone permission. The app is ad-hoc signed, so macOS asks again after every rebuild.

## Notes

- ⌘U overrides underline and view-source in every app while this runs.
- `PERF.md` has the measured costs. `tests/render-check.sh` builds, renders the popup offscreen in each state and fails if a button is missing.
- Try the AI-writing state without starting a thread: `open --env UNIPAPERS_DRY_RUN=1 ~/Applications/UnipapersCapture.app`.
