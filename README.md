# torph-qml

**This is a port of [Torph](https://github.com/lochie/torph) by [Lochie Axon](https://github.com/lochie) to QML.**

> The idea, the look and the rules that match one text to the next are Lochie's work. This repository only brings them to QtQuick. For the web, use the original: [torph.dev](https://torph.dev) · [GitHub](https://github.com/lochie/torph) · [Lochie on Twitter](https://twitter.com/lochieaxon). This port is not made or endorsed by the author of Torph.

Dependency-free animated text morphing component for QtQuick 2.15.

![Seven labels in the middle of a change](docs/gallery.png)

## Installation

Download `torph-qml-0.1.0.tgz` from the release, and put it in a `vendor` folder of your app. Then add it:

```shell
bun add ./vendor/torph-qml-0.1.0.tgz
```

Copy its QML folder into your app when you build:

```ts
import { cpSync } from "node:fs";
import { qmlFolder } from "torph-qml";

cpSync(qmlFolder, "app/torph", { recursive: true });
```

Without Bun, copy the `qml` folder of this repository to `torph` in your app. Keep its `qmldir` file.

## Usage

```qml
import QtQuick 2.15
import "torph"

TorphText {
	text: "Hello world"
}
```

A change of `text` morphs. The letters that stay slide to their new place, and the others fade. From or to an empty text, the label changes at once. A change during another change starts from what is in view.

### Numbers

Numeric words morph by place value, as in Torph: digits roll in their place, and the symbols around them travel with the places they belong to. It is on by default, so any text with a number in it already animates this way.

```qml
// 1,204 → 1,318 rolls the hundreds, tens and units, leaves the thousands alone
TorphText {
	text: "$" + total.toLocaleString(Qt.locale("en"), "f", 0)
}
```

See [Numbers](https://github.com/mateo-m/torph-qml/wiki/Numbers).

### Alignment

Choose the part of the label that keeps its place while the width changes. `0` is the left edge, `0.5` the centre, and `1` the right edge.

```qml
TorphText {
	align: 0.5
	text: installed ? "Installed" : "Install"
}
```

### Colours

`TintText` is a `Text` that crosses from one colour to the next:

```qml
TintText {
	text: "Online"
	color: isOnline ? "#7bd88f" : "#ffffff"
}
```

### Spring Animations

Every movement uses one spring of 400 ms. `Travel` moves any item with it:

```qml
Rectangle {
	id: marker

	width: 40
	height: 4

	Travel {
		item: marker
		toX: list.currentIndex * 48
	}
}
```

See [Options](https://github.com/mateo-m/torph-qml/wiki/Options) for the full API, and [Your own movements](https://github.com/mateo-m/torph-qml/wiki/Your-own-movements) for the functions of the spring.

## Compared with Torph

| Torph | torph-qml |
| --- | --- |
| `<TextMorph>` | `TorphText` |
| `disabled` | `still` |
| `respectReducedMotion` | Bind `still` to the setting of your app. |
| `duration`, `ease`, spring parameters | One fixed spring of 400 ms. |
| Plugins, `cursorIndex`, `locale`, `decimals`, line breaks, animation callbacks | Not ported. |

`TintText` and `Travel` are additions of this port. [Limits](https://github.com/mateo-m/torph-qml/wiki/Options#limits) lists what else to know.

# Contributing

## Install dependencies

```sh
bun install
```

## Example

`example/Gallery.qml` shows each kind of change. Open it with the `qml` tool of Qt 5.15:

```sh
qml example/Gallery.qml
```

## Test

```sh
bun run typecheck
bun run test
```

The QML tests need `qmltestrunner` of Qt 5.15:

- On Ubuntu, install `qtdeclarative5-dev-tools`, `qml-module-qtqml`, `qml-module-qtquick2`, `qml-module-qtquick-window2`, and `qml-module-qttest`.
- With Qt in another place, set `QT5_BIN` to the folder of its tools.
- Without these tools, set `QT5_PYTHON` to a Python that has the `PyQt5` package.

`bun run picture` draws `docs/gallery.png` again.

## Build Library

```sh
bun run build
```

A tag `v<version>` makes a release.

## Documentation

The [wiki](https://github.com/mateo-m/torph-qml/wiki) has the documentation, and [wiki-check](https://github.com/mateo-m/wiki-check) keeps it equal to the code. Clone the wiki into `.wiki`, change the code and the pages together, then run:

```sh
bun run wiki eval
```

## Found this useful?

Thank Lochie: star [Torph](https://github.com/lochie/torph) and follow [Lochie on Twitter](https://twitter.com/lochieaxon).

# Acknowledgements

- Thanks to [Lochie Axon](https://github.com/lochie) for [Torph](https://github.com/lochie/torph), which this package ports.
- Torph thanks [Benji](https://x.com/benjitaylor) for coining the `Torph` name and outlining the method in [Family Values](https://benji.org/family-values#:~:text=This%20effect%20is,0.5x).

# License

Torph is under the [MIT license](https://github.com/lochie/torph/blob/main/LICENSE), copyright (c) 2025 Lochie Axon. `qml/morph.js` holds its rules, with that notice at the top of the file. This port is under the [same license](LICENSE).
