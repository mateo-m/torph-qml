import QtQuick 2.15
import QtTest 1.15

// Reads the pixels of an item. The offscreen platform draws no window, so TestCase.grabImage is empty there.
TestCase {
    id: camera

    width: 600
    height: 200
    visible: true
    when: windowShown

    Image { id: photo; visible: false }
    Canvas { id: film; width: 600; height: 200; visible: false; renderTarget: Canvas.Image; renderStrategy: Canvas.Immediate }

    // The colours of the item, row by row, on white.
    function shoot(item) {
        let isTaken = false;
        verify(item.grabToImage(result => {
            photo.source = result.url;
            isTaken = true;
        }));
        tryVerify(() => isTaken, 2000);
        compare(photo.status, Image.Ready);
        const pen = film.getContext("2d"), width = Math.ceil(item.width), height = Math.ceil(item.height);
        pen.fillStyle = "white";
        pen.fillRect(0, 0, width, height);
        pen.drawImage(photo, 0, 0);
        const data = pen.getImageData(0, 0, width, height).data;
        const rows = [];
        for (let y = 0; y < height; y++) {
            const row = [];
            for (let x = 0; x < width; x++) {
                const at = 4 * (y * width + x);
                row.push(data[at] << 16 | data[at + 1] << 8 | data[at + 2]);
            }
            rows.push(row);
        }
        return rows;
    }

    // TestCase.compare would print each pixel.
    function comparePixels(actual, expected) {
        compare([actual[0].length, actual.length], [expected[0].length, expected.length]);
        let wrong = 0;
        actual.forEach((row, y) => row.forEach((pixel, x) => { if (pixel !== expected[y][x]) wrong++; }));
        compare(wrong, 0, "pixels that differ");
    }
}
