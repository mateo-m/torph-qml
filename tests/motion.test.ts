import { expect, test } from "bun:test";

import { loadLibrary } from "./library.ts";

type Leg = { from: number; to: number; push: number; start: { at: number } };

const { aim, curve, duration, fade, place, rest } = loadLibrary<{
  aim: (leg: Leg, to: number, now: number) => Leg;
  curve: (push: number) => number[];
  duration: number;
  fade: (from: number, to: number) => number[];
  place: (push: number, share: number) => number;
  rest: (value: number) => Leg;
}>("motion.js", ["aim", "curve", "duration", "fade", "place", "rest"]);

const locate = (leg: Leg, time: number) =>
  leg.from + (leg.to - leg.from) * place(leg.push, (time - leg.start.at) / duration);
const measureSpeed = (leg: Leg, time: number) =>
  (locate(leg, time + 0.01) - locate(leg, time)) / 0.01;

// A movement to 200 that gets another target after 0.1 s.
const turn = (target: number) => {
  const first = aim(rest(0), 200, 0);
  const now = first.start.at + 100;
  const second = aim(first, target, now);
  // The next leg starts at the time of the real clock.
  second.start = { at: now };
  return { first, second, now };
};

test("a movement that goes on further keeps its place and speed", () => {
  const { first, second, now } = turn(300);
  expect(second.from).toBeCloseTo(locate(first, now), 6);
  expect(measureSpeed(second, now)).toBeCloseTo(measureSpeed(first, now), 2);
});

test("a movement with a nearer target slows down and does not pass it", () => {
  const { first, second, now } = turn(180);
  expect(second.from).toBeCloseTo(locate(first, now), 6);
  const places = Array.from({ length: 41 }, (_, i) => locate(second, now + i * 10));
  expect(places).toEqual(places.toSorted((a, b) => a - b));
  expect(places.at(-1)).toBeLessThanOrEqual(180);
});

test("a movement that turns back starts from its place without speed", () => {
  const { first, second, now } = turn(0);
  expect(second.from).toBeCloseTo(locate(first, now), 6);
  expect(second.push).toBe(0);
});

test.each([
  ["a movement", curve(0)],
  ["a movement with speed", curve(10)],
  ["a fade", fade(0.34, 0.95)],
])("the curve of %s is one that Easing.Bezier takes", (_, points) => {
  expect(points.length % 6).toBe(0);
  expect(points.slice(-2)).toEqual([1, 1]);
  const times = points.filter((_, i) => i % 2 === 0);
  expect(times).toEqual(times.toSorted((a, b) => a - b));
});
