import QtQuick 2.15
import QtTest 1.15
import "../qml"

TestCase {
    id: test

    name: "Travel"
    width: 400
    height: 100
    visible: true
    when: windowShown

    Component {
        id: part

        Rectangle {
            id: box

            property alias travel: run

            width: 20
            height: 20
            Travel { id: run; item: box; toX: 10; toY: 5 }
        }
    }

    function test_the_first_place_is_a_start() {
        const box = createTemporaryObject(part, test);
        compare([box.x, box.y, box.scale, box.travel.running], [10, 5, 1, false]);
    }

    function test_it_moves_to_the_next_place() {
        const box = createTemporaryObject(part, test);
        box.travel.toScale = 0.5;
        box.travel.toX = 200;
        verify(box.travel.running);
        compare(box.x, 10);
        tryCompare(box.travel, "running", false);
        compare([box.x, box.y, box.scale], [200, 5, 0.5]);
    }

    function test_a_still_one_jumps() {
        const box = createTemporaryObject(part, test);
        box.travel.toX = 200;
        box.travel.still = true;
        box.travel.toX = 300;
        compare([box.x, box.travel.running], [300, false]);
    }
}
