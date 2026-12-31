import QtQuick 2.15
import QtTest 1.15
import "server.js" as Server

TestCase {
    id: test

    name: "http"
    width: 400
    height: 100
    visible: true
    when: windowShown

    Loader { id: app }

    function test_an_app_loads_the_folder_from_a_server() {
        app.source = Server.address + "/App.qml";
        tryCompare(app, "status", Loader.Ready);
        app.item.text = "Install";
        app.item.text = "Installed";
        verify(app.item.moving);
        // The app and the label share one motion.js.
        compare(app.item.starts, 1);
        tryCompare(app.item, "moving", false);
    }
}
