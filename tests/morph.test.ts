import { expect, test } from "bun:test";

import { loadLibrary } from "./library.ts";

type Piece = Record<"kind" | "at" | "was" | "from" | "to" | "rise", number> & {
  text: string;
  shape: boolean;
};

const { match, pieces } = loadLibrary<{
  match: (before: string, after: string) => (number | undefined)[];
  pieces: (
    before: string,
    after: string,
    width: (text: string) => number,
    align: number,
    holder: (place: number) => number,
  ) => Piece[];
}>("morph.js", ["match", "pieces"]);

// Each letter is 10 wide.
const move = (
  before: string,
  after: string,
  { align = 0, holder = () => -1 }: { align?: number; holder?: (place: number) => number } = {},
) => pieces(before, after, (text) => text.length * 10, align, holder);
const brief = (list: Piece[]) => list.map(({ text, kind, from, to }) => [text, kind, from, to]);
// For each letter of the new text, its place in the old one.
const listKept = (before: string, after: string) =>
  Array.from(after, (_, i) => match(before, after)[i] ?? null);

test("letters that move and fade alike travel as one piece", () => {
  expect(brief(move("Settle", "Setup"))).toEqual([
    ["Set", 0, 0, 0],
    ["up", 1, 30, 30],
    ["tle", -1, 30, 30],
  ]);
});

// These come from the reference cases of Torph.
test("a word that stays travels whole", () => {
  expect(brief(move("Transaction Safe", "Processing Transaction"))).toEqual([
    ["Processing ", 1, -110, 0],
    ["Transaction", 0, 0, 110],
    [" Safe", -1, 110, 220],
  ]);
  expect(brief(move("hello world", "world hello"))).toEqual([
    ["world", 0, 60, 0],
    ["hello", 0, 0, 60],
  ]);
  expect(brief(move("hello world", "hello"))).toEqual([
    ["hello", 0, 0, 0],
    [" world", -1, 50, 50],
  ]);
});

test("places count from the anchor", () => {
  expect(brief(move("Play now", "now", { align: 0.5 }))[0]).toEqual(["now", 0, 10, -15]);
  expect(brief(move("Play now", "now", { align: 1 }))[0]).toEqual(["now", 0, -30, -30]);
});

test("unrelated words share no letters", () => {
  const kept = move("cat and dog", "fish and bird").filter((piece) => piece.kind === 0);
  expect(kept.map((piece) => piece.text.trim())).toEqual(["and"]);
  // Copy and Copied look alike, but Address stays between them.
  expect(move("Copy Address", "Address Copied").map(({ text, kind }) => [text, kind])).toEqual([
    ["Address", 0],
    [" Copied", 1],
    ["Copy ", -1],
  ]);
});

test("a similar word keeps its letters", () => {
  expect(listKept("npm i torph", "pnpm add torph").slice(0, 4)).toEqual([null, 0, 1, 2]);
  expect(listKept("cart", "card")).toEqual([0, 1, 2, null]);
});

test.each([
  ["100", "101", [0, 1, null]],
  ["99", "199", [null, 0, 1]],
  ["1,234", "1,834", [0, 1, null, 3, 4]],
  ["1234", "5678", [null, null, null, null]],
  ["0%", "50%", [null, 0, 1]],
  ["$999", "$1,000,000", Array<null>(10).fill(null)],
  ["1:59", "2:00", [null, 1, null, null]],
])("the digits of %s keep their place in %s", (before, after, places) => {
  expect(listKept(before, after)).toEqual(places);
});

test("digits roll and words around them stay", () => {
  const parts = move("1 to 20 of 45", "21 to 40 of 45");
  expect(
    parts.filter((piece) => piece.rise).map(({ text, kind, rise }) => [text, kind, rise]),
  ).toEqual([
    ["2", 1, -1],
    ["4", 1, -1],
    ["2", -1, 1],
  ]);
  expect(parts.filter((piece) => piece.kind === 0).map((piece) => piece.text)).toEqual([
    "1 to ",
    "0 of 45",
  ]);
});

test("a long text that is replaced whole moves as one shape", () => {
  expect(move("Read more", "Hidden").map(({ kind, shape }) => [kind, shape])).toEqual([
    [1, true],
    [-1, true],
  ]);
  expect(move("cat", "dog").some((piece) => piece.shape)).toBe(false);
});

test("letters of two moving pieces stay two pieces", () => {
  const parts = move("Return", "Return now", { holder: (place) => (place < 3 ? 0 : 1) });
  expect(parts.filter((piece) => piece.kind === 0).map((piece) => piece.text)).toEqual([
    "Ret",
    "urn",
  ]);
});
