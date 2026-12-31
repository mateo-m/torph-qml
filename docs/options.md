# Options

The types of this port of [Torph](https://github.com/lochie/torph) by [Lochie Axon](https://github.com/lochie). Import them from the folder that you copied:

```qml
import "torph"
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
| `legs` | `var`, read-only | `null` | The last movement: `{ x, y, scale }`, each a leg as in [motion.md](motion.md). |
| `running` | `bool`, read-only | `false` | `true` while the item moves. |

`send(x, y, now)` sets both places in one movement. Pass the same `Date.now()` to several `Travel` objects to keep them in step.

## Limits

- One line of plain text. A line break, wrapping, and rich text do not morph.
- The text is cut at each UTF-16 unit. An emoji, a letter with a combining mark, and a script that joins its letters, such as Arabic, can break during a change. They are whole again at the end.
- Text runs from left to right.
- With `align` above `0`, the text can shift by up to one pixel when it comes to rest, because Qt rounds the width of a `Text` up.
- While the letters move, a new colour comes at once.
- This package was never tested on a Freebox Player. The tests run on Qt 5.15 with the software renderer, on Linux and Windows.
