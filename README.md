<img src="docs/icon.png" width="112" height="112" alt="Manila app icon">

# Manila

Folder icons for the Mac that still look like Mac folders. Drop a folder on an icon and it changes.

![Manila's window](docs/window.png)

Every icon starts from the folder macOS draws itself, so it sits next to the stock ones without looking pasted in: same shape, same light, same size. Manila only changes the colour and presses a symbol into the front.

![The three looks](docs/looks.png)

## What it does

- **342 ready-made icons in three looks**: Colour, Graphite with a coloured symbol, and the stock Blue. 108 symbols, 16 colours.
- **Any symbol in any colour.** Pick a swatch and the whole Colour and Graphite grid follows.
- **Your own picture.** A cut-out PNG gets pressed into the folder like Apple's symbols; a normal photo gets printed on the front.
- **Several folders at once**, by dropping them together or with **Choose…**
- **Right-click a folder in Finder** → Services → **Change Folder Icon**.
- **Undo** and **Default icon** put things back.
- Drawn separately for every size Finder uses, so they stay sharp in list view.

It has no menu bar icon, doesn't run in the background and never goes online.

## Install

Needs macOS 26 or later. Works on Apple silicon and Intel.

### From the release

1. Download **Manila.zip** from [Releases](https://github.com/uonknomew/manila/releases/latest), unzip it and move **Manila** to Applications.
2. Open it once. It is not notarized by Apple, so macOS blocks it: go to System Settings → Privacy & Security and press **Open Anyway**.

### From source

Needs Xcode.

```sh
git clone https://github.com/uonknomew/manila.git
cd manila
./build.sh
open build/Manila.app
```

## From the command line

```sh
/Applications/Manila.app/Contents/MacOS/Manila --apply folders.json
```

```json
[
  { "path": "/Users/you/Movies", "look": "colour", "symbol": "Film" },
  { "path": "/Users/you/Code", "look": "graphite", "symbol": "Code", "hue": "teal" }
]
```

## Good to know

- The folder shape is read from your own copy of macOS through a private framework. The folder artwork itself isn't shipped with the app, so a future macOS could move it and break the drawing until Manila is updated.
- The symbols are Apple's SF Symbols, drawn by the system.
- The idea came from trying [Flairy](https://apps.apple.com/us/app/flairy-custom-folder-icons/id6785116899). Manila is written from scratch and shares no code or artwork with it.
- Built with Claude Code.

## Something broken?

[Open an issue](https://github.com/uonknomew/manila/issues/new) and say what happened and which macOS you're on. Requests are welcome there too.

MIT licensed.
