import QtQuick 2.15
import "motion.js" as Motion

// A Text that crosses from one colour to the next.
Text {
    id: tint

    // In milliseconds. With 0, the next colour comes at once.
    property int colorDuration: 120

    Component.onCompleted: {
        before.last = color;
        before.ready = true;
    }
    onColorChanged: {
        fade.stop();
        if (before.ready && visible && colorDuration > 0) {
            // A change during another one starts from the colour in view.
            before.color = Motion.mixed(before.color, before.last, Motion.done(before, fade.duration));
            before.start = Motion.next();
            // The animator takes effect a frame after the new colour does, so the old one covers it from the start.
            before.opacity = 1;
            fade.duration = colorDuration;
            fade.start();
        } else before.start = { at: 1 };
        before.last = color;
    }

    Text {
        id: before

        property color last
        // The first colour is a start, not a change.
        property bool ready: false
        property var start: ({ at: 1 })

        visible: fade.running
        anchors.fill: parent
        text: visible ? tint.text : ""
        font: tint.font
        textFormat: tint.textFormat
        renderType: tint.renderType
        horizontalAlignment: tint.horizontalAlignment
        verticalAlignment: tint.verticalAlignment
        wrapMode: tint.wrapMode
        elide: tint.elide
        maximumLineCount: tint.maximumLineCount
        lineHeightMode: tint.lineHeightMode
        lineHeight: tint.lineHeight
        topPadding: tint.topPadding
        bottomPadding: tint.bottomPadding
        leftPadding: tint.leftPadding
        rightPadding: tint.rightPadding
    }

    OpacityAnimator { id: fade; target: before; from: 1; to: 0 }
}
