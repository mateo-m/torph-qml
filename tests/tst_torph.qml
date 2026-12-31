import QtQuick 2.15
import "../qml"
import "../qml/motion.js" as Motion

Camera {
    id: test

    name: "TorphText"

    Component {
        id: label

        TorphText { font.pixelSize: 40; colorDuration: 0 }
    }

    // A line as in a browser: half of the spare height goes above the letters.
    Component {
        id: tightLabel

        TorphText {
            font.pixelSize: 40
            colorDuration: 0
            lineHeightMode: Text.FixedHeight
            lineHeight: 28
            topPadding: -9
            bottomPadding: 9
        }
    }

    Component {
        id: plain

        Text { font.pixelSize: 40; textFormat: Text.PlainText }
    }

    Component {
        id: stage

        Item { width: 300; height: 160 }
    }

    function shootPlain(options) { return shoot(createTemporaryObject(plain, test, options)); }
    function hasInk(rows) { return rows.some(row => row.some(pixel => pixel !== 0xffffff)); }

    function findLetter(item, text) {
        for (let i = 0; i < item.children.length; i++) {
            const child = item.children[i];
            if (!child.visible) continue;
            if (child.text !== undefined && child.text.trim() === text) return child;
            const found = findLetter(child, text);
            if (found) return found;
        }
        return null;
    }
    // The place in the label of the letters that show this text.
    function find(item, text, root) {
        const letter = findLetter(item, text);
        return letter && letter.mapToItem(root, 0, 0);
    }

    function test_a_change_ends_as_a_plain_text_data() {
        return [
            { tag: "a word changes", before: "Season 1 of 3", after: "Season 2 of 3" },
            { tag: "nothing stays", before: "Read more", after: "Show less" },
            { tag: "one letter more", before: "Copy", after: "Copied" },
            { tag: "from an empty text", before: "", after: "Ready" },
            { tag: "to an empty text", before: "Ready", after: "" }
        ];
    }

    function test_a_change_ends_as_a_plain_text(row) {
        const text = createTemporaryObject(plain, test, { text: row.after });
        // The software renderer draws a few pixels of a letter differently when it first met it at another scale.
        const goal = row.after ? shoot(text) : [];
        const item = createTemporaryObject(label, test, { text: row.before });
        verify(!item.moving);
        item.text = row.after;
        compare(item.moving, row.before !== "" && row.after !== "");
        tryCompare(item, "moving", false);
        compare(item.implicitWidth, text.implicitWidth);
        compare(item.implicitHeight, text.implicitHeight);
        if (row.after) comparePixels(shoot(item), goal);
    }

    function test_an_interrupted_change_starts_from_what_is_in_view() {
        const item = createTemporaryObject(label, test, { text: "hello world" });
        const far = createTemporaryObject(plain, test, { text: "hello " }).implicitWidth;
        // How much of the way to the left "world" still has to go after this time, on the spring of 0.4 s.
        const rest = time => {
            const s = Math.min(1, time / 400);
            return far * (1 + 10.64 * s) * Math.exp(-10.64 * s);
        };
        const start = Date.now();
        item.text = "world hello";
        const started = Date.now();
        wait(40);
        const turn = Date.now();
        item.text = "hello world";
        const turned = Date.now();
        const x = find(item, "world", item).x;
        verify(x > 2 && x < far - 2, x);
        verify(x >= rest(turned - start) - 2 && x <= rest(turn - started) + 2, x);
        tryCompare(item, "moving", false);
        comparePixels(shoot(item), shootPlain({ text: "hello world" }));
    }

    function test_a_digit_that_keeps_its_goal_is_not_started_again() {
        const item = createTemporaryObject(label, test, { text: "$2,045" });
        item.text = "$1,204";
        wait(60);
        const landing = findLetter(item, "204");
        const start = landing.legs.y.start;
        verify(landing.running);
        item.text = "$1,251";
        compare(landing.text, "2");
        compare(landing.legs.y.start, start);
        verify(landing.running);
        verify(!findLetter(item, "204"));
        tryCompare(item, "moving", false);
        comparePixels(shoot(item), shootPlain({ text: "$1,251" }));
    }

    function test_many_changes_in_a_row_end_on_the_last_text() {
        const item = createTemporaryObject(label, test, { text: "0" });
        for (let i = 1; i <= 30; i++) {
            item.text = String(i * 7);
            wait(5);
        }
        tryCompare(item, "moving", false);
        comparePixels(shoot(item), shootPlain({ text: "210" }));
    }

    function test_a_still_label_takes_its_next_text_at_once() {
        const item = createTemporaryObject(label, test, { text: "Install", still: true });
        item.text = "Installed";
        verify(!item.moving);
        comparePixels(shoot(item), shootPlain({ text: "Installed" }));
        item.still = false;
        item.text = "Install";
        verify(item.moving);
        item.still = true;
        item.text = "Remove";
        verify(!item.moving);
        comparePixels(shoot(item), shootPlain({ text: "Remove" }));
    }

    function test_a_hidden_label_takes_its_next_text_at_once() {
        const item = createTemporaryObject(label, test, { text: "Install", visible: false });
        item.text = "Installed";
        verify(!item.moving);
    }

    function test_letters_keep_to_their_anchor_while_the_width_changes_data() {
        return [
            { tag: "left", align: 0, horizontalAlignment: Text.AlignLeft },
            { tag: "centre", align: 0.5, horizontalAlignment: Text.AlignHCenter },
            { tag: "right", align: 1, horizontalAlignment: Text.AlignRight }
        ];
    }

    function test_letters_keep_to_their_anchor_while_the_width_changes(row) {
        const item = createTemporaryObject(label, test, { text: "Add", width: 300, align: row.align });
        item.text = "Add now";
        const gap = find(item, "Add", item).x - 300 * row.align;
        item.width = 420;
        fuzzyCompare(find(item, "Add", item).x - 420 * row.align, gap, 0.01);
        tryCompare(item, "moving", false);
        comparePixels(shoot(item), shootPlain({ text: "Add now", width: 420, horizontalAlignment: row.horizontalAlignment }));
    }

    function test_digits_roll_inside_their_line() {
        const host = createTemporaryObject(stage, test);
        const item = createTemporaryObject(label, host, { text: "1", y: 50 });
        const below = createTemporaryObject(plain, test, { text: "1" }).baselineOffset + 2;
        verify(!hasInk(shoot(item).slice(below)));
        item.text = "2";
        let shots = 0, rolled = false;
        while (item.moving) {
            const rows = shoot(host);
            verify(!hasInk(rows.slice(0, 50)), "ink above the line");
            verify(!hasInk(rows.slice(50 + item.height)), "ink below the line");
            if (hasInk(rows.slice(50 + below, 50 + item.height))) rolled = true;
            shots++;
        }
        verify(shots > 1);
        verify(rolled);
        comparePixels(shoot(item), shootPlain({ text: "2" }));
    }

    function test_a_letter_taller_than_its_line_stays_whole() {
        const host = createTemporaryObject(stage, test);
        const item = createTemporaryObject(tightLabel, host, { text: "gÅ 1", y: 50 });
        const width = createTemporaryObject(plain, test, { text: "gÅ" }).implicitWidth;
        const crop = rows => rows.map(row => row.slice(0, width));
        const still = crop(shoot(host));
        compare(item.implicitHeight, 28);
        item.text = "gÅ 2";
        comparePixels(crop(shoot(host)), still);
        verify(item.moving);
        tryCompare(item, "moving", false);
        comparePixels(crop(shoot(host)), still);
    }

    function test_changes_of_one_frame_start_together() {
        const first = createTemporaryObject(label, test, { text: "One" });
        const second = createTemporaryObject(label, test, { text: "One" });
        let asked = 0;
        Motion.watch = () => { asked++; };
        first.text = "Two";
        second.text = "Two";
        const both = asked;
        Motion.drawn();
        first.text = "Three";
        Motion.watch = null;
        Motion.drawn();
        compare(both, 1);
        compare(asked, 2);
    }
}
