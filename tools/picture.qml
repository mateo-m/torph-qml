import QtQuick 2.15
import QtTest 1.15
import "../example"

// Draws the picture of the README: the gallery in the middle of a change.
TestCase {
    id: test

    name: "picture"
    width: 960
    height: 540
    visible: true
    when: windowShown

    Gallery { id: gallery; playing: false; tick: 7 }

    function test_save() {
        wait(600);
        gallery.tick = 8;
        wait(70);
        let isSaved = false;
        gallery.grabToImage(result => { isSaved = result.saveToFile("docs/gallery.png"); }, Qt.size(1920, 1080));
        tryVerify(() => isSaved);
    }
}
