# torph-qml

**A port of [Torph](https://github.com/lochie/torph) by [Lochie Axon](https://github.com/lochie) to QML.** The idea, the look and the rules that match one text to the next are Lochie's work. For the web, use the original: [torph.dev](https://torph.dev).

Animated text morphing for QtQuick 2.15, with no dependency.

![Seven labels that morph from one text to the next](docs/gallery.webp)

- **Letters that stay, move.** The letters that two texts share slide to their new place, and the others fade.
- **Digits roll.** Numbers change by place value, and the symbols around them travel along.
- **Changes can interrupt each other.** A new text starts from what is in view.
- **Smooth on slow devices.** Every movement runs on Qt's drawing thread.
- **Only QML.** Copy one folder into your app. There is nothing to compile.

## Usage

Download `torph-qml-0.1.0.zip` from the [releases](https://github.com/mateo-m/torph-qml/releases), and put its `torph` folder in your app.

```qml
import QtQuick 2.15
import "torph"

TorphText {
	text: "Hello world"
}
```

Change `text`, and it morphs.

## Documentation

<!-- code: none -->

Everything else is in the [wiki](https://github.com/mateo-m/torph-qml/wiki): [getting started](https://github.com/mateo-m/torph-qml/wiki/Getting-started), [all options](https://github.com/mateo-m/torph-qml/wiki/Options), [numbers](https://github.com/mateo-m/torph-qml/wiki/Numbers), and [development](https://github.com/mateo-m/torph-qml/wiki/Development).

## Credits

<!-- code: none -->

[Lochie Axon](https://github.com/lochie) made [Torph](https://github.com/lochie/torph). If you like this port, star the original and follow [Lochie on Twitter](https://twitter.com/lochieaxon). Torph thanks [Benji](https://x.com/benjitaylor) for its name and for the method in [Family Values](https://benji.org/family-values). Lochie did not make this port and does not endorse it.

## License

[MIT](LICENSE), like Torph.
