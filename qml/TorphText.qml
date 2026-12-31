import QtQuick 2.15
import "motion.js" as Motion
import "morph.js" as Pieces

// A short label. When its text changes, the letters that stay slide to their new place and the others fade.
// The digits of a number roll. A change during another one starts from what is in view.
Item {
    id: morph

    property string text
    property font font
    property color color: "black"
    // The part of the item that stays in place: 0 is the left edge, 0.5 the centre and 1 the right edge.
    property real align: 0
    // Takes its next text at once.
    property bool still: false
    // In milliseconds. With 0, the next colour comes at once.
    property int colorDuration: 120
    property real lineHeight: 1
    property int lineHeightMode: Text.ProportionalHeight
    property real topPadding: 0
    property real bottomPadding: 0
    property int renderType: Text.QtRendering
    readonly property alias moving: inner.moving

    implicitWidth: word.implicitWidth
    implicitHeight: word.implicitHeight

    onTextChanged: {
        if (visible && !still && inner.last && text) inner.turn();
        else if (inner.moving) inner.settle();
        inner.last = text;
    }

    QtObject {
        id: inner

        property string last
        property bool moving: false
        property bool rolling: false
        // How far from the anchor the letters can be.
        property real reach: 0

        function each(act) { for (let i = 0; i < places.count; i++) act(places.itemAt(i)); }

        function turn() {
            const now = Date.now(), seen = [], free = [];
            each(letter => {
                const stays = letter.busy && letter.piece.kind >= 0;
                if (stays) seen.push({ letter: letter, piece: letter.piece, legs: letter.legs, light: letter.light });
                // What leaves goes on leaving, unless a held key fills the line.
                if (stays || !letter.busy || places.count > 40) free.push(letter);
            });
            const holder = place => seen.findIndex(({ piece }) => place >= piece.at && place < piece.at + piece.text.length);
            const measure = part => ruler.advanceWidth(part);
            const all = Pieces.pieces(last, morph.text, measure, morph.align, holder);
            const pieces = all.filter(piece => !carryOn(piece, seen[piece.holder], free));
            reach = Math.max(moving ? reach : 0, measure(last), measure(morph.text)) + ruler.height;
            rolling = moving && rolling || all.some(piece => piece.rise !== 0);
            moving = true;
            // The letters stay for the next change, because building them is slow.
            while (free.length < pieces.length) {
                stock.append({});
                free.push(places.itemAt(places.count - 1));
            }
            free.forEach((letter, i) => {
                if (i < pieces.length) letter.go(pieces[i], seen[pieces[i].holder], now);
                else letter.drop();
            });
            finish();
        }

        // An animator that starts again stands still for a frame. That shows as a jerk just before a letter lands,
        // so a letter that keeps its goal keeps its animators. It can lose the letters at its end.
        function carryOn(piece, was, free) {
            if (!was || piece.kind !== 0 || Math.abs(was.legs.x.to - piece.to) > 0.01 || !was.piece.text.startsWith(piece.text)) return false;
            if (was.piece.text !== piece.text && was.legs.scale.from !== 1) return false;
            const place = free.indexOf(was.letter);
            if (place < 0) return false;
            free.splice(place, 1);
            was.letter.piece = piece;
            return true;
        }

        function settle() {
            moving = rolling = false;
            each(letter => letter.drop());
        }

        function finish() {
            let running = false;
            each(letter => { if (letter.running) running = true; });
            if (moving && !running) settle();
        }
    }

    FontMetrics { id: ruler; font: word.font }
    ListModel { id: stock }

    TintText {
        id: word

        visible: !inner.moving
        x: (morph.width - width) * morph.align
        anchors.verticalCenter: morph.verticalCenter
        text: morph.text
        font: morph.font
        color: morph.color
        colorDuration: morph.colorDuration
        textFormat: Text.PlainText
        lineHeight: morph.lineHeight
        lineHeightMode: morph.lineHeightMode
        topPadding: morph.topPadding
        bottomPadding: morph.bottomPadding
        renderType: morph.renderType
    }

    // The label can change width while the letters slide, so they count from its anchor.
    Item {
        id: line

        // A letter can be taller than its line.
        readonly property real above: Math.max(0, -morph.topPadding)
        readonly property real below: Math.max(0, morph.topPadding + ruler.height - word.height)

        x: morph.width * morph.align - inner.reach
        y: word.y - above
        width: 2 * inner.reach
        height: above + word.height + below
        // Digits come and go at the edges of the line.
        clip: inner.rolling

        Item {
            x: inner.reach
            y: line.above

            Repeater {
                id: places

                model: stock

                Text {
                    id: letter

                    property var piece: null
                    property bool busy: false
                    property var light: null
                    readonly property alias legs: run.legs
                    readonly property bool running: run.running || fade.running

                    // Keeps its last text, so that a hidden letter costs nothing.
                    visible: busy
                    text: piece ? piece.text : ""
                    font: morph.font
                    color: morph.color
                    textFormat: Text.PlainText
                    lineHeight: morph.lineHeight
                    lineHeightMode: morph.lineHeightMode
                    topPadding: morph.topPadding
                    bottomPadding: morph.bottomPadding
                    renderType: morph.renderType
                    onRunningChanged: if (!running) Qt.callLater(inner.finish)

                    function drop() {
                        run.stop();
                        fade.stop();
                        busy = false;
                    }

                    function go(next, was, now) {
                        const fresh = next.kind > 0, leaves = next.kind < 0;
                        const small = next.shape ? 0.8 : 1;
                        let x = Motion.rest(next.from), y = Motion.rest(fresh ? next.rise * word.height : 0);
                        let scale = Motion.rest(fresh ? small : 1), shown = fresh ? 0 : 1;
                        if (was) {
                            // This can be the middle of a piece that was on its way.
                            const shift = next.from - was.legs.x.to;
                            x = Object.assign({}, was.legs.x, { from: was.legs.x.from + shift, to: next.from });
                            y = was.legs.y;
                            scale = was.legs.scale;
                            shown = was.light.from + (was.light.to - was.light.from) * Motion.faded(was.light.span[0], was.light.span[1], Motion.done(was.light, Motion.duration, now));
                        }
                        piece = next;
                        busy = true;
                        run.ready = false;
                        run.legs = { x: x, y: y, scale: scale };
                        run.toScale = leaves ? small : 1;
                        run.ready = true;
                        run.send(next.to, leaves ? next.rise * word.height : 0, now);
                        // New letters appear once the old ones have made room. A digit that has left is a hole in the number.
                        const span = next.rise ? (leaves ? [0, 0.95] : [0, 0.7]) : fresh ? [0.34, 0.95] : [0, 0.61];
                        light = { from: shown, to: leaves ? 0 : 1, span: span, start: Motion.next() };
                        fade.stop();
                        opacity = shown;
                        if (shown === light.to) return;
                        const bend = Motion.fade(span[0], span[1]);
                        if (bend !== fade.bend) fade.bend = bend;
                        fade.start();
                    }

                    Travel { id: run; item: letter }

                    OpacityAnimator {
                        id: fade

                        property var bend: Motion.straight

                        target: letter
                        from: letter.light ? letter.light.from : 0
                        to: letter.light ? letter.light.to : 1
                        duration: Motion.duration
                        easing.type: Easing.Bezier
                        easing.bezierCurve: bend
                    }
                }
            }
        }
    }
}
