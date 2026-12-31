import QtQuick 2.15
import QtQuick.Window 2.15
import "../qml"
import "../qml/motion.js" as Motion

Rectangle {
    id: gallery

    property bool playing: true
    // One tick is 0.2 s. A row takes its next text after its number of ticks.
    property int tick: 0
    readonly property var rows: [
        { caption: "Similar words", ticks: 8, align: 0, texts: ["Download", "Downloading", "Downloaded"] },
        { caption: "Words that move", ticks: 8, align: 0, texts: ["Transaction Safe", "Processing Transaction", "Transaction Sent"] },
        { caption: "Digits", ticks: 8, align: 0, texts: ["1 of 20 files", "9 of 20 files", "12 of 20 files"] },
        { caption: "Interrupted", ticks: 1, align: 0, texts: ["$1,204", "$1,251", "$1,318", "$1,392", "$1,467", "$2,045"] },
        { caption: "Centred", ticks: 8, align: 0.5, texts: ["Copy", "Copied", "Copy again"] },
        { caption: "Right-aligned", ticks: 8, align: 1, texts: ["Read more", "Show less"] }
    ]

    width: 960
    height: 540
    color: "#101114"

    // The next frame is the start of every movement that is asked for before it.
    Connections {
        id: beat

        target: gallery.Window.window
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
    Component.onDestruction: Motion.watch = null

    Timer { running: gallery.playing; repeat: true; interval: 200; onTriggered: gallery.tick++ }

    Column {
        x: 56
        y: 40

        Repeater {
            model: gallery.rows

            Item {
                width: 848
                height: 66

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.caption
                    color: "#8b909a"
                    font.pixelSize: 18
                }

                TorphText {
                    x: 330
                    width: 518
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.texts[Math.floor(gallery.tick / modelData.ticks) % modelData.texts.length]
                    align: modelData.align
                    color: "#ffffff"
                    font.pixelSize: 34
                }
            }
        }

        Item {
            width: 848
            height: 66

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Colours"
                color: "#8b909a"
                font.pixelSize: 18
            }

            Row {
                x: 330
                anchors.verticalCenter: parent.verticalCenter
                spacing: 32

                Repeater {
                    model: ["Home", "Library", "Settings"]

                    Item {
                        id: tab

                        readonly property bool isPicked: Math.floor(gallery.tick / 8) % 3 === index

                        width: word.width
                        height: word.height

                        TintText {
                            id: word

                            text: modelData
                            color: tab.isPicked ? "#4dafff" : "#5b606a"
                            colorDuration: 400
                            font.pixelSize: 34
                        }

                        Travel { item: word; toY: tab.isPicked ? -6 : 0 }
                    }
                }
            }
        }
    }
}
