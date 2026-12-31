import { fileURLToPath } from "node:url";

/** The absolute path of the QML folder. Copy it into an app as `torph`. */
export const qmlFolder: string = fileURLToPath(new URL("../qml", import.meta.url));
