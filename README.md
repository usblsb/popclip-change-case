# PopClip Change Case

A [PopClip](https://www.popclip.app/) extension to convert selected text into **21 different case styles** (camelCase, snake_case, kebab-case, PascalCase, and many more) through a native macOS list dialog.

![macOS](https://img.shields.io/badge/macOS-12%2B-blue) ![PopClip](https://img.shields.io/badge/PopClip-4069%2B-orange) ![License](https://img.shields.io/badge/License-MIT-green)

## What it does

Select any text in any macOS app, click the **Change Case** action in PopClip, pick one of 21 transformations from the list, and the selection is replaced in place.

| # | Case | Example output |
|---|---|---|
| 1 | `camelCase` | `helloWorldFooBar` |
| 2 | `Capital Case` | `Hello World Foo Bar` |
| 3 | `CONSTANT_CASE` | `HELLO_WORLD_FOO_BAR` |
| 4 | `dot.case` | `hello.world.foo.bar` |
| 5 | `Header-Case` | `Hello-World-Foo-Bar` |
| 6 | `lower case` | `hello world foo bar` |
| 7 | `lower First` | `helloWorld_foo-Bar` *(only first letter)* |
| 8 | `no case` | `hello world foo bar` |
| 9 | `kebab-case` | `hello-world-foo-bar` |
| 10 | `KEBAB-UPPER-CASE` | `HELLO-WORLD-FOO-BAR` |
| 11 | `PascalCase` | `HelloWorldFooBar` |
| 12 | `Pascal_Snake_Case` | `Hello_World_Foo_Bar` |
| 13 | `path/case` | `hello/world/foo/bar` |
| 14 | `AlTeRnAtInG cAsE` | `HeLlOwOrLd FoO bAr` |
| 15 | `rAndOm cAsE` | `HelLOWoRLd foO BAr` |
| 16 | `Sentence case` | `Hello world foo bar` |
| 17 | `snake_case` | `hello_world_foo_bar` |
| 18 | `sWAP cASE` | `HELLO wORLD fOO bAR` *(swaps existing casing)* |
| 19 | `Title Case` | `Hello World Foo Bar` |
| 20 | `UPPER CASE` | `HELLO WORLD FOO BAR` |
| 21 | `Upper first` | `HelloWorld_foo-Bar` *(only first letter)* |

The transformations are inspired by the [Raycast Change Case extension](https://github.com/raycast/extensions/tree/main/extensions/change-case) and the [`change-case`](https://github.com/blakeembrey/change-case) library.

## Requirements

- macOS 12 or later
- [PopClip 4069+](https://www.popclip.app/)
- `python3` (ships with macOS 12+; no extra install required)

## Installation

### Option A — Download the release

1. Download the latest `JlChangeCase.popclipext.zip` from the [Releases page](../../releases) and unzip it.
2. Double-click the unzipped `JlChangeCase.popclipext` folder.
3. PopClip will ask to install the extension — confirm.

### Option B — Clone the repo

```bash
git clone https://github.com/<your-user>/popclip-change-case.git
cd popclip-change-case
open JlChangeCase.popclipext
```

PopClip will pick up the folder and ask to install.

## Usage

1. Select any text in any app (Notes, TextEdit, VS Code, Mail, a browser text field, etc.).
2. The PopClip popover appears — click the **Change Case** action (icon: `Aa`).
3. A native macOS list dialog opens with the 21 transformations. Pick one.
4. Your selection is replaced with the transformed text. Cancel the dialog to do nothing.

## How it works

The extension is a single PopClip shell action defined in [`Config.json`](JlChangeCase.popclipext/Config.json):

- [`jl_changecase.sh`](JlChangeCase.popclipext/jl_changecase.sh) is invoked by PopClip with `$POPCLIP_TEXT` set to the current selection.
- The script captures the frontmost app, calls `osascript` to display a `choose from list` dialog, then restores frontmost focus so PopClip's `paste-result` lands in the right window.
- The chosen case label is exported as `JL_CASE_CHOICE` and the transformation is performed by an inline Python 3 block (no external dependencies).
- The transformed text is written to stdout; PopClip pastes it in place.

The word splitter (the basis for most transformations) mirrors the algorithm of the [`change-case`](https://github.com/blakeembrey/change-case) JS library: two regex passes to insert null separators between camelCase boundaries and across uppercase runs, then strip non-alphanumeric characters as separators.

## Permissions

The first time you trigger the extension, macOS may prompt you to grant **Automation** access (System Settings → Privacy & Security → Automation) so the script can show the dialog and refocus the original app. Allow it once and you're done.

## Notes

- `Title Case` is implemented as plain word capitalization. A "real" title case with small-word exceptions (a, an, the, of, ...) would require a dictionary; if you need that, open an issue.
- `lower First` and `Upper first` only touch the first alphabetic character of the input; the rest is untouched.
- `sWAP cASE`, `AlTeRnAtInG cAsE` and `rAndOm cAsE` operate on the original characters one by one (no pre-lowercasing), to preserve word boundaries.

## License

MIT — see [LICENSE](LICENSE).

## Credits

- **Idea, product direction & UX decisions** — [Juan Luis Martel](https://github.com/usblsb).
- **Built with love using [Claude Code](https://claude.com/claude-code)** powered by **Claude Opus 4.7 (1M context)** — Anthropic's CLI for Claude. Claude wrote the shell action, the Python word splitter, the 21 case transformations and the AppleScript dialog wiring under Juan's supervision and review.
- **Inspired by** the [Raycast Change Case extension](https://github.com/raycast/extensions/tree/main/extensions/change-case) and the [`change-case`](https://github.com/blakeembrey/change-case) JavaScript library by Blake Embrey.
