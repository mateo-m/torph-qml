import QtQuick 2.15
import "../qml"

Camera {
    id: test

    property color ink: "#ff0000"

    name: "TintText"

    function init() { test.ink = "#ff0000"; }

    Component {
        id: tint

        TintText { text: "Hello"; font.pixelSize: 40; color: test.ink }
    }

    Component {
        id: label

        TorphText { text: "Hello"; font.pixelSize: 40; color: test.ink }
    }

    Component {
        id: plain

        Text { text: "Hello"; font.pixelSize: 40; color: test.ink }
    }

    // The colour of a pixel in the middle of a letter.
    function readInk(item) {
        const rows = shoot(createTemporaryObject(plain, test));
        const y = rows.findIndex(row => row.includes(0xff0000));
        const x = rows[y].indexOf(0xff0000);
        return () => {
            const pixel = shoot(item)[y][x];
            return { r: pixel >> 16, g: pixel >> 8 & 0xff, b: pixel & 0xff };
        };
    }

    function test_the_first_colour_is_there_at_once_data() { return [{ tag: "TintText", type: tint }, { tag: "TorphText", type: label }]; }

    function test_the_first_colour_is_there_at_once(row) {
        const item = createTemporaryObject(row.type, test);
        comparePixels(shoot(item), shoot(createTemporaryObject(plain, test)));
    }

    function test_a_colour_crosses_to_the_next_data() { return [{ tag: "TintText", type: tint }, { tag: "TorphText", type: label }]; }

    function test_a_colour_crosses_to_the_next(row) {
        const item = createTemporaryObject(row.type, test, { colorDuration: 1000 });
        const read = readInk(item);
        wait(20);
        test.ink = "#0000ff";
        const early = read();
        verify(early.r > 128, early.r);
        wait(200);
        const later = read();
        verify(later.r < early.r && later.b > early.b, later.r + " " + later.b);
        tryVerify(() => read().b === 255, 3000);
        comparePixels(shoot(item), shoot(createTemporaryObject(plain, test)));
    }

    function test_a_second_colour_starts_from_the_one_in_view() {
        const item = createTemporaryObject(tint, test, { colorDuration: 1000 });
        const read = readInk(item);
        wait(20);
        test.ink = "#0000ff";
        wait(400);
        test.ink = "#00ff00";
        const { r, g, b } = read();
        // After 0.4 of the way, red and blue are both in view. Neither of the two plain colours is.
        verify(r > 60 && r < 200, r);
        verify(b > 60 && b < 200, b);
        verify(g < 100, g);
    }

    function test_without_a_duration_the_colour_comes_at_once() {
        const item = createTemporaryObject(tint, test, { colorDuration: 1000 });
        test.ink = "#0000ff";
        item.colorDuration = 0;
        test.ink = "#00ff00";
        comparePixels(shoot(item), shoot(createTemporaryObject(plain, test)));
    }
}
