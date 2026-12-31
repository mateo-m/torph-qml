# torph-qml

A label for QtQuick 2.15 that morphs when its text changes. The letters that stay slide to their new place, the others fade, and the digits of a number roll. A change during another change starts from what is in view.

![Seven labels in the middle of a change](docs/gallery.png)

The rules for words and digits come from [Torph](https://github.com/lochie/torph). Every movement runs in Qt Animators, so a busy main thread does not hold a frame back.

## Requirements

- Qt 5.15 with QtQuick 2.15.
- [Bun](https://bun.sh) in the build of your app, if you install the package. The QML files also work without it: copy the `qml/` folder by hand.

## Install

1. Download `torph-qml-0.1.0.tgz` from the release and commit it in your app, for example in `vendor/`.
2. Add the package to `package.json`:

	```json
	{ "dependencies": { "torph-qml": "file:vendor/torph-qml-0.1.0.tgz" } }
	```

3. Copy the QML folder into your app as `torph` when you build:

	```ts
	import { cpSync } from "node:fs";
	import { qmlFolder } from "torph-qml";

	cpSync(qmlFolder, "app/torph", { recursive: true });
	```

`qmlFolder` is the absolute path of the QML folder. It is the only export.

Copy the whole folder, with its `qmldir`. Without that file, Qt does not find the types when it loads the app over HTTP.

## Example

Save this file next to the `torph` folder and press the space bar:

```qml
import QtQuick 2.15
import "torph"

Rectangle {
	property bool installed: false

	width: 400
	height: 120
	color: "#101114"
	focus: true
	Keys.onSpacePressed: installed = !installed

	TorphText {
		anchors.centerIn: parent
		align: 0.5
		text: parent.installed ? "Installed" : "Install"
		color: parent.installed ? "#7bd88f" : "#ffffff"
		font.pixelSize: 34
	}
}
```

`example/Gallery.qml` shows each kind of change. Run it from this repository with the `qml` tool of Qt 5.15:

```sh
qml example/Gallery.qml
```

## TorphText

An `Item` that shows one line of plain text. Its implicit size is the size of the text.

| Property | Type | Default | Effect |
| --- | --- | --- | --- |
| `text` | `string` | `""` | The text. A change of it morphs. |
| `font` | `font` | the font of the application | Set its parts, such as `font.family` and `font.pixelSize`. |
| `color` | `color` | `"black"` | The colour of the text. |
| `colorDuration` | `int` | `120` | The time in milliseconds that a new colour takes to replace the old one. With `0`, it comes at once. |
| `align` | `real` | `0` | The part of the item that the text keeps to, from `0` to `1`. `0` is the left edge, `0.5` the centre, and `1` the right edge. |
| `still` | `bool` | `false` | With `true`, the next text comes at once. Bind it to your setting for reduced motion. |
| `lineHeight` | `real` | `1` | As in `Text`. |
| `lineHeightMode` | `enumeration` | `Text.ProportionalHeight` | As in `Text`. |
| `topPadding` | `real` | `0` | As in `Text`. |
| `bottomPadding` | `real` | `0` | As in `Text`. |
| `renderType` | `enumeration` | `Text.QtRendering` | As in `Text`. |
| `moving` | `bool`, read-only | `false` | `true` while letters move. |

The text also changes at once in these cases:

- The label is not visible.
- The old text or the new text is empty.

## TintText

A `Text` that crosses from one colour to the next. It has every property of `Text`, and one more:

| Property | Type | Default | Effect |
| --- | --- | --- | --- |
| `colorDuration` | `int` | `120` | The time in milliseconds that a new colour takes to replace the old one. With `0`, it comes at once. |

During the change, a second `Text` in the old colour lies on top. It copies the font, alignment, wrapping, elision, line height, padding, text format, and render type. It does not copy `fontSizeMode`, `style`, and `styleColor`.

## Travel

Moves an item with the same spring as the letters. Declare it inside the item or next to it:

```qml
Rectangle {
	id: marker

	width: 40
	height: 4

	Travel { item: marker; toX: list.currentIndex * 48 }
}
```

`Travel` sets `x`, `y`, and `scale` of the item. Do not bind them and do not anchor the item. While the item moves, its own `x`, `y`, and `scale` keep the values of the start, so read `toX`, `toY`, and `toScale`.

| Property | Type | Default | Effect |
| --- | --- | --- | --- |
| `item` | `Item` | none | The item to move. Required. |
| `toX`, `toY` | `real` | `0` | The place of the item. The first place is set at once. |
| `toScale` | `real` | `1` | The scale of the item. |
| `still` | `bool` | `false` | With `true`, the item jumps to its next place. |
| `legs` | `var`, read-only | `null` | The last movement: `{ x, y, scale }`, each a leg as in [docs/motion.md](docs/motion.md). |
| `running` | `bool`, read-only | `false` | `true` while the item moves. |

`send(x, y, now)` sets both places in one movement. Pass the same `Date.now()` to several `Travel` objects to keep them in step.

## Your own movements

`torph/motion.js` holds the spring, its curves, and the shared first frame. [docs/motion.md](docs/motion.md) describes its functions, and shows how to start all movements of a key press on the same frame.

## Limits

- One line of plain text. A line break, wrapping, and rich text do not morph.
- The text is cut at each UTF-16 unit. An emoji, a letter with a combining mark, and a script that joins its letters, such as Arabic, can break during a change. They are whole again at the end.
- Text runs from left to right.
- With `align` above `0`, the text can shift by up to one pixel when it comes to rest, because Qt rounds the width of a `Text` up.
- While the letters move, a new colour comes at once.
- This package was never tested on a Freebox Player. The tests run on Qt 5.15 with the software renderer, on Linux and Windows.

## Development

```sh
bun install
bun run typecheck
bun run test
```

The QML tests need `qmltestrunner` of Qt 5.15:

- On Ubuntu, install `qtdeclarative5-dev-tools`, `qml-module-qtqml`, `qml-module-qtquick2`, `qml-module-qtquick-window2`, and `qml-module-qttest`.
- With Qt in another place, set `QT5_BIN` to the folder of its tools.
- Without these tools, set `QT5_PYTHON` to a Python that has the `PyQt5` package.

`bun run picture` draws `docs/gallery.png` again. A tag `v<version>` makes a release.

## Licence

All rights reserved, except `qml/morph.js`, which holds rules from Torph under the MIT licence of Lochie Axon. The notice is at the top of that file.
