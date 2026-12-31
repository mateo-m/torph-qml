import { join } from "node:path";

const root = join(import.meta.dir, "..");
const input = process.argv[2] ?? "tests";

// QT5_PYTHON is a Python with the PyQt5 wheel. QT5_BIN is the folder of the Qt 5.15 tools.
const python = process.env.QT5_PYTHON;
const runner = python
  ? [python, join(root, "tools/qmltestrunner.py")]
  : [join(process.env.QT5_BIN ?? "/usr/lib/qt5/bin", "qmltestrunner")];

// An app at / that has the package in its folder `torph`, as on a device that loads its app over HTTP.
const app = `import QtQuick 2.15
import "torph"
import "torph/motion.js" as Motion

TorphText {
    property int starts: 0
    Component.onCompleted: Motion.watch = () => { starts++; }
}`;
const server = Bun.serve({
  hostname: "127.0.0.1",
  port: 0,
  fetch: async (request) => {
    const { pathname } = new URL(request.url);
    if (pathname === "/App.qml") return new Response(app);
    const name = /^\/torph\/([\w.]+)$/.exec(pathname)?.[1];
    const file = name ? Bun.file(join(root, "qml", name)) : undefined;
    return file && (await file.exists())
      ? new Response(file)
      : new Response(null, { status: 404 });
  },
});
await Bun.write(
  join(root, "tests/server.js"),
  `.pragma library\nvar address = "${server.url.origin}";\n`,
);

const tests = Bun.spawn([...runner, "-input", join(root, input)], {
  cwd: root,
  env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
  stdio: ["ignore", "inherit", "inherit"],
});
const code = await tests.exited;
await server.stop(true);
process.exit(code);
