import { expect, test } from "bun:test";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { qmlFolder } from "../src/index.ts";

const files = readdirSync(qmlFolder).filter((name) => name.endsWith(".qml"));
const read = (name: string) => readFileSync(join(qmlFolder, name), "utf8");

test("the exported folder holds the types", () => {
  expect(files.toSorted()).toEqual(["TintText.qml", "TorphText.qml", "Travel.qml"]);
  expect(existsSync(join(qmlFolder, "qmldir"))).toBe(true);
});

test.each(files)("%s is in qmldir", (name) => {
  expect(read("qmldir").split("\n")).toContain(`${name.slice(0, -4)} 1.0 ${name}`);
});

// These run on the main thread. Only the Animator types run on the drawing thread.
test.each(files)("%s moves on the drawing thread", (name) => {
  expect(read(name)).not.toMatch(
    /\b(Number|Color|Property|Spring|Smoothed|Rotation|Vector3d|Anchor|Parent|Path)Animation\b/,
  );
});

// Qt 5.15 can overflow its stack at the load of a file with an inline component.
test.each(files)("%s has no inline component", (name) => {
  expect(read(name)).not.toMatch(/^\s*component \w+:/m);
});
