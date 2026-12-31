"""Records the example into docs/: one loop of the gallery, and parts of it for the wiki.

Needs PyQt5 and ffmpeg. Qt gets a clock that moves by one step for each frame, so a slow computer
records the same frames as a fast one.
"""

import os
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
os.environ["QSG_FIXED_ANIMATION_STEP"] = "1"
os.environ["QSG_RENDER_LOOP"] = "windows"

from PyQt5.QtCore import Qt, QUrl
from PyQt5.QtGui import QGuiApplication, QImage
from PyQt5.QtQml import QJSValue
from PyQt5.QtQuick import QQuickView

# Qt moves the clock by 16 ms for each frame.
RATE = 62.5
SCALE = 2
# Every row of the gallery is back at its first text after 48 ticks of 0.2 s.
LOOP = 9.6
# The gallery opens 8 ticks before the loop, so its first change is in the recording.
LEAD = 1.6
PARTS = {
    "gallery": (0, 0, 960, 540),
    "numbers": (0, 164, 960, 148),
    "colours": (0, 428, 960, 82),
}

STAGE = """
import QtQuick 2.15
import "example"

Item {
    property real seconds: 0

    width: 960 * %d
    height: 540 * %d

    NumberAnimation on seconds { from: 0; to: 1000; duration: 1000000 }
    Gallery { tick: 40; scale: %d; transformOrigin: Item.TopLeft }
}
""" % (SCALE, SCALE, SCALE)


def start_encoder(name, area):
    x, y, width, height = (side * SCALE for side in area)
    return subprocess.Popen(
        [
            "ffmpeg", "-loglevel", "error", "-y",
            "-f", "rawvideo", "-pixel_format", "bgra", "-video_size", f"{960 * SCALE}x{540 * SCALE}",
            "-framerate", str(RATE), "-i", "-",
            "-vf", f"crop={width}:{height}:{x}:{y}",
            "-c:v", "libwebp_anim", "-quality", "80", "-compression_level", "4", "-loop", "0",
            str(root / "docs" / f"{name}.webp"),
        ],
        stdin=subprocess.PIPE,
    )


app = QGuiApplication(sys.argv)
view = QQuickView()
# motion.js reads Date.now() when a change interrupts another one.
set_time = view.engine().evaluate("(() => { let time = 1e12; Date.now = () => time; return value => { time = value; }; })()")
view.setFlags(Qt.Tool | Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput)
view.setColor(Qt.black)
stage = root / "stage.qml"
stage.write_text(STAGE, encoding="utf-8")
try:
    view.setSource(QUrl.fromLocalFile(str(stage)))
finally:
    stage.unlink()
if view.status() != QQuickView.Ready:
    sys.exit("\n".join(error.toString() for error in view.errors()))

(root / "docs").mkdir(exist_ok=True)
encoders = [start_encoder(name, area) for name, area in PARTS.items()]
frames = round(LOOP * RATE)
taken = 0


def take():
    global taken
    seconds = view.rootObject().property("seconds")
    set_time.call([QJSValue(1e12 + seconds * 1000)])
    if taken < frames and seconds >= LEAD + taken / RATE:
        image = view.grabWindow().convertToFormat(QImage.Format_RGB32)
        bits = image.constBits()
        bits.setsize(image.sizeInBytes())
        for encoder in encoders:
            encoder.stdin.write(bits)
        taken += 1
        if taken == frames:
            app.quit()


view.frameSwapped.connect(take)
view.setPosition(-20000, 0)
view.show()
app.exec()
for encoder in encoders:
    encoder.stdin.close()
if any([encoder.wait() for encoder in encoders]):
    sys.exit("ffmpeg failed")
