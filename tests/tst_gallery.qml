import QtQuick 2.15
import QtTest 1.15

TestCase {
    id: test

    name: "Gallery"
    width: 960
    height: 540
    visible: true
    when: windowShown

    Loader { id: gallery; source: "../example/Gallery.qml" }

    function countMoving(item) {
        let count = item.moving ? 1 : 0;
        for (let i = 0; i < item.children.length; i++) count += countMoving(item.children[i]);
        return count;
    }

    function test_its_labels_change_and_come_to_rest() {
        compare(gallery.status, Loader.Ready);
        gallery.item.playing = false;
        gallery.item.tick = 7;
        tryVerify(() => countMoving(gallery.item) === 0);
        gallery.item.tick = 8;
        compare(countMoving(gallery.item), 6);
        tryVerify(() => countMoving(gallery.item) === 0);
    }
}
