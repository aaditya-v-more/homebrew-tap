# aaditya-v-more/tap

[![Support this on Ko-fi](https://img.shields.io/badge/Ko--fi-support%20this-FF5E5B?logo=kofi&logoColor=white)](https://ko-fi.com/aadityavmore)

A Homebrew tap for my own tools.

    brew tap aaditya-v-more/tap

Or name it inline and skip the tap step:

    brew install aaditya-v-more/tap/<name>

## What's here

| | |
| --- | --- |
| [codex-graft](https://github.com/aaditya-v-more/homebrew-tap/releases?q=codex-graft) (cask) | Choose the accounts that can answer in each Codex app and the CLI on Mac. Install with `brew install --cask aaditya-v-more/tap/codex-graft`. |
| [claude-ollama](https://github.com/aaditya-v-more/claude-ollama) (cask) | Runs Claude Desktop against a local Ollama gateway — environment overrides for the retry, concurrency and context-window settings a small self-hosted endpoint needs, plus a pacing proxy that keeps in-flight requests under the gateway's limit. |
| [toldit](https://tinkerfold.com/toldit) (cask) | A small reader for EPUB, PDF and text that reads books aloud, highlighting the sentence and the word being spoken. Works with system voices and plugin TTS engines. |
| [google-tts-local](https://github.com/aaditya-v-more/google-tts-local) (formula) | Runs Google's on-device text-to-speech voices locally on Apple Silicon, with a CLI and optional HTTP server. |
| [lingveil](https://tinkerfold.com/#lingveil) (cask) | Translates what's on screen in place: labels, messages and paragraphs are repainted in your language in the same spot, with the app's own colors and type. Uses Google with no key, local models or Apple's built-in translation. |

Install the reader with `brew install --cask aaditya-v-more/tap/toldit`. Homebrew
recognizes its former token, `earmark`. This branch prepares the 2.0.0 cask.

The cask pins the independently verified `ToldIt.zip` at
`https://tinkerfold.com/download/toldit/2.0.0/ToldIt.zip`. Confirm its checksum
against the preview archive and update feed. Verify a fresh install,
an upgrade from the old token and an uninstall on a clean Mac using the preview
URL and the same SHA-256. The release lead switches the public tap during cutover.
The 1.2.0 archive stays at `https://tinkerfold.com/download/earmark/1.2.0/Earmark.zip`.

Each tool is built in its own repository. This tap hosts the formulae and
casks, plus the signed update feed and Mac downloads for Codex Graft.
ToldIt and Lingveil are downloaded from tinkerfold.com. Anything about
the packaging itself belongs here.

## Trust

Homebrew asks you to trust a tap the first time you install from it, because a
tap can run code of its own at install time and this is not an official
Homebrew tap. Answering once covers this tap by name, including anything added
to it later; `brew trust --tap aaditya-v-more/tap` does the same up front.

What runs at install time is visible in the files here. For the casks that is
one line each: `claude-ollama`, `toldit` and `lingveil` each clear the
quarantine attribute from the app Homebrew just downloaded. Those apps are not
notarised (the first two are ad-hoc signed, Lingveil carries a development
signature), and macOS refuses to open a quarantined app that is not notarised,
so without it every install would end with the user typing `xattr -dr` by hand. Nothing about the
app's signing changes.

The `codex-graft` cask leaves macOS quarantine in place. The app is ad hoc
signed and has no Apple notarization. First launch may require approval
in System Settings → Privacy & Security.

The `google-tts-local` formula builds from source and ad-hoc signs the engine
helper with Apple's custom x18 ABI and hypervisor entitlements. The helper is
not notarised. The formula does not include or download Google engine or voice
files at install time; run `gtts fetch` separately.

## Supporting it

Everything here is free and staying that way. If it saved you the trouble,
there's a [tip jar](https://ko-fi.com/aadityavmore).
