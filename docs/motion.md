# Your own movements

`motion.js` is the spring behind `TorphText`, `TintText`, and `Travel`. Import it to give your own Animators the same movement:

```qml
import "torph/motion.js" as Motion
```

It is a `.pragma library`, so all files share one copy. Import it from the `torph` folder only. A second copy of the file would have its own first frame.

## A common first frame

A slow device can take several key presses before it draws a frame. The movements that those presses start must begin with that frame. `motion.js` therefore gives all movements of one frame the same `start` object, and sets its time once.

By default, that time is the moment of the change. To use the real frame, put this in the root item of your app:

```qml
import QtQuick 2.15
import QtQuick.Window 2.15
import "torph/motion.js" as Motion

Item {
	id: root

	Connections {
		id: beat

		target: root.Window.window
		enabled: false
		function onAfterAnimating() {
			beat.enabled = false;
			Motion.drawn();
		}
	}
	Component.onCompleted: Motion.watch = () => {
		if (beat.target) beat.enabled = true;
		else Motion.drawn();
	}
}
```

If the root item can be destroyed before the app ends, set `Motion.watch = null` in its `Component.onDestruction`.

## Legs

A leg is one movement of one value: `{ from, to, push, start }`.

- `from` and `to` are the values at its two ends.
- `push` is its speed at the start, in legs for each `duration`.
- `start.at` is the time of its first frame, in milliseconds. It is `0` before that frame.

| Function | Result |
| --- | --- |
| `rest(value)` | A leg that has ended at `value`. |
| `aim(leg, to, now)` | The leg to `to` that starts where `leg` is at the time `now`, with its speed. Without `now`, it uses the current time. |
| `done(leg, time, now)` | The part of `time` that has passed since the start of `leg`, from 0 to 1. |
| `next()` | The `start` object of the next frame. |

## Curves

Give these to `easing.bezierCurve`, with `easing.type: Easing.Bezier` and `duration: Motion.duration`. Each curve is made once. Setting a curve is slow, so assign it only when it is another one.

| Name | Result |
| --- | --- |
| `duration` | The time of each movement: 400 ms. |
| `curve(push)` | The curve of a leg with the speed `push`. |
| `fade(a, b)` | The curve of a fade that starts and ends while the spring goes from the part `a` to the part `b` of its way. |
| `faded(a, b, s)` | How far that fade is at the part `s` of `duration`. |
| `straight` | The empty curve, for a property that has no curve yet. |

## Other functions

| Function | Result |
| --- | --- |
| `mixed(a, b, t)` | The colour at the part `t` of a change from `a` to `b`. |
| `settled(item, root)` | The place of `item` in its ancestor `root` once everything is still, as a `rect`. It reads `toX`, `toY`, and `toScale` of each item on the way that has them. Items must scale around their centre or their top left corner. |
