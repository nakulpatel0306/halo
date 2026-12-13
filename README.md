# Halo - A Radial Action Ring For Your Mac

[![Downloads](https://img.shields.io/github/downloads/nakulpatel0306/halo/total?label=downloads)](https://github.com/nakulpatel0306/halo/releases)

**[Download Halo](https://github.com/nakulpatel0306/halo/releases/latest/download/Halo.zip)** for macOS 14 or later, or see it in action on the **[website](https://nakulpatel0306.github.io/halo/)**.

Hold **⌥ Space** anywhere, flick toward an action and let go. Halo opens a ring of
actions at your cursor that fits whatever you're pointing at: Claude rewrites for
highlighted text, conversions for files in Finder, and a ring of shortcuts for the app
you're in. Claude actions run on your Claude subscription, so there's no API bill.

![The Text ring, the Convert sub-ring for a photo, and the Ghostty ring](docs/rings.png)

## At a Glance

- **Stack:** Swift, SwiftUI, AppKit, Vision, PDFKit, AVFoundation, the `claude` CLI (no external libraries)
- **Platforms:** macOS 14+, Apple silicon and Intel
- **State:** Complete, and open to issues and pull requests

## Features

- **A ring that follows what you point at.** Highlighted text gets the Text ring, Finder
  files get the Files ring, apps get their own ring, and everywhere else gets Everywhere
- **Claude on your plan.** Professional, Fix Grammar, Shorter, Explain, Reply, Translate,
  tone rewrites (Friendlier, Flirty, Serious, Funnier) and your own prompts, through
  Claude Code's login instead of a paid API key
- **Study tools.** Study Notes (Markdown, ready for Obsidian) and Flashcards (imports
  straight into Anki) from highlighted text or lecture PDFs
- **Developer tools.** Commit messages from a diff, code review, Copy for AI (files as
  fenced Markdown), Open in Cursor or VS Code, JSON, Base64 and URL tools
- **Conversions that fit the file.** Convert ▸ offers only the formats a file can become:
  images, PDFs, Word/RTF/HTML/ODT, audio and video, all with macOS's built-in converters.
  Plus compress, resize, rotate, background removal, OCR, merge and split
- **Messages ring.** Explain their last text, sum up the chat, or rewrite the message you're
  typing as Flirty, Friendlier, Serious or Funnier, no highlighting needed
- **App rings.** Cursor, VS Code, Ghostty (with a slot that starts Claude Code), Chrome &
  Safari with GitHub links, Notion, Obsidian, Zoom and Messages, or any app you add
- **Drag-and-drop Ring Editor.** Drag tools from a library of 100+ onto any ring, swap
  slots, drag them off to remove
- **Custom actions.** Claude prompts, recorded keyboard shortcuts, links, macOS Shortcuts,
  shell commands that get the selection, and apps
- **A ring you read at a glance.** Each slice gets its own colour and icon tile, and the
  ring sizes itself so every name has room
- **In-app Guide** with a setup checklist that ticks itself off

![The Ring Editor: a ring you drop tools onto, next to the searchable library](docs/ring-editor.jpg)

## Project Structure

```
.
├── Sources/
│   ├── HaloKit/                 # Everything testable, no UI
│   │   ├── ActionCatalog.swift  # Claude, text and Everywhere actions, default rings, sub-rings
│   │   ├── FileActions.swift    # Files ring: which actions and formats fit a selection
│   │   ├── FileOps.swift        # Image, PDF, video and archive operations
│   │   ├── Converters.swift     # Documents via textutil, audio via afconvert, PDF output
│   │   ├── FileAI.swift         # Claude reads files: summaries, notes, flashcards, renames
│   │   ├── ClaudeClient.swift   # claude CLI (subscription) or Messages API
│   │   ├── Rewrite.swift        # Prompts for each text action
│   │   ├── ChatAI.swift         # Prompts for Explain and Sum Up Chat in Messages
│   │   ├── TextTools.swift      # Case, sort, JSON, Base64, URL and other local tools
│   │   ├── ProfilePresets.swift # App rings and their shortcuts
│   │   ├── Settings.swift       # Settings model and storage, salvaged rather than reset
│   │   ├── KeyLayout.swift      # Built-in shortcuts on Dvorak, AZERTY and other layouts
│   │   ├── Shell.swift          # Runs tools with the user's own shell PATH
│   │   ├── Updates.swift        # Checks GitHub for a newer release
│   │   └── RingGeometry.swift   # Slice hit-testing and ring sizing
│   └── Halo/                    # The app
│       ├── RingController.swift # Opens the ring, tracks the pointer, sub-rings
│       ├── RingView.swift       # The ring itself
│       ├── ActionRunner.swift   # Runs a chosen action and reports in the HUD
│       ├── ContextReader.swift  # Reads the selection and pastes results back
│       ├── MessagesReader.swift # Reads the open chat and the draft in Messages
│       └── Settings/            # Guide, Ring Editor, App Rings and the other panes
├── Tests/HaloKitTests/          # Conversions, prompts, rings, settings and more
├── site/                        # The website, deployed to GitHub Pages
└── scripts/
    ├── build-app.sh             # Builds Halo.app, --install puts it in /Applications
    ├── make-icon.swift          # Draws the app icon
    └── test.sh                  # Runs the tests, with or without full Xcode
```

## Install

1. Download **[Halo.zip](https://github.com/nakulpatel0306/halo/releases/latest/download/Halo.zip)**,
   unzip it and drag **Halo.app** into **Applications**. Open it from there: run from
   Downloads, macOS uses a temporary copy and its permissions don't stick.
2. Halo isn't notarized, so the first time macOS says it can't verify the developer. Go to
   System Settings > Privacy & Security, scroll down and click **Open Anyway**.
3. Follow the Guide that opens. It checks off each step as you go:
   - Allow Halo in Privacy & Security > Accessibility
   - For Claude actions, install [Claude Code](https://claude.com/claude-code) and sign in once by
     running `claude` (or paste an Anthropic API key in Settings > Claude instead). Everything
     else in Halo works without it.
   - Click OK when macOS asks if Halo can control Finder

## Updating

Halo checks GitHub once a day and shows **Update to Halo …** in its menu when there's a new
version; **Check for Updates…** asks right away. To update, quit Halo, replace Halo.app in
Applications with the new one, then turn Halo off and on again in Privacy & Security >
Accessibility (macOS treats each build as a new app). Your settings carry over.

## Uninstall

1. Turn off **Open at login** in Halo's Guide, then quit Halo from its menu.
2. Drag Halo.app from Applications to the Trash.
3. To remove its settings and permissions too, run:
   ```bash
   defaults delete dev.nakulpatel.halo
   tccutil reset All dev.nakulpatel.halo
   security delete-generic-password -s dev.nakulpatel.halo 2>/dev/null
   ```
   The last line removes the Anthropic API key, if you saved one.

## Running Locally

Needs the Xcode Command Line Tools (`xcode-select --install`). For Claude actions, install
[Claude Code](https://claude.com/claude-code) and sign in once by running `claude`.

1. Clone the repo:
   ```bash
   git clone https://github.com/nakulpatel0306/halo.git
   cd halo
   ```
2. Build and install:
   ```bash
   ./scripts/build-app.sh --install
   ```
   This builds `Halo.app`, copies it to `/Applications` and opens it.
3. Allow Halo in System Settings > Privacy & Security > Accessibility. It reads highlighted
   text, pastes results and presses app shortcuts.
4. The first time you open the ring on files in Finder, click OK when macOS asks if Halo can
   control Finder.

Each rebuild changes the app's ad-hoc signature, so turn Halo off and on again in
Accessibility after reinstalling.

Run the tests with `./scripts/test.sh`.

## How to Use

- Hold ⌥ Space, move toward an action and let go. Let go in the middle to cancel
- Tap ⌥ Space to keep the ring open, then click. Esc closes
- Slices with a ⋯ badge (Convert, Text Tools) open a sub-ring; click the middle to go back
- In Messages, tone rewrites replace the whole message you're typing; Explain and Sum Up
  Chat show their answer next to the ring. Updating from an older Halo? Settings > Apps >
  Restore Presets adds the Messages ring
- Rewrites replace your selection. Explain, Study Notes, Flashcards, Commit Msg and Review
  Code are copied to the clipboard
- File results are saved as new files next to the original, never over it
- Everything else, including setup, tips and fixes, is in the menu bar icon > How to Use Halo

## Contributing

Ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add
a Claude action, an app ring or a file format.

## License

MIT, see [LICENSE](LICENSE).
