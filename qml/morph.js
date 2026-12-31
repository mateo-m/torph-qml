.pragma library

/*
The rules for words, digits and neighbours come from Torph: https://github.com/lochie/torph

MIT License

Copyright (c) 2025 Lochie Axon

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

var NUMBER = /^[+\-\u2212(#$\u20ac\u00a3]*\d([\d.,:']*\d)?[%.,!?:;)"'$\u20ac\u00a3]*$/;
// The least that two words share for one to turn into the other.
var ALIKE = 0.4;
// A longer text that is replaced whole leaves and arrives as one shape.
var GROUP = 6;

function isNumber(word) {
  return NUMBER.test(word);
}
function isDigit(letter) {
  return letter >= "0" && letter <= "9";
}

// The longest list of entries that a and b share in order, as pairs of places.
function shared(a, b) {
  var best = [],
    pairs = [],
    i,
    j;
  for (i = a.length; i >= 0; i--) {
    best[i] = [];
    for (j = b.length; j >= 0; j--)
      best[i][j] =
        i === a.length || j === b.length
          ? 0
          : a[i] === b[j]
            ? best[i + 1][j + 1] + 1
            : Math.max(best[i + 1][j], best[i][j + 1]);
  }
  i = 0;
  j = 0;
  while (i < a.length && j < b.length) {
    if (a[i] === b[j]) pairs.push([i++, j++]);
    else if (best[i + 1][j] >= best[i][j + 1]) i++;
    else j++;
  }
  return pairs;
}

// A digit keeps its place in the number, counted from the end. When the number gets longer or shorter,
// the digits that stay travel together.
function digits(a, b) {
  function count(word) {
    return word.split("").filter(isDigit).length;
  }
  var gap = Math.abs(count(a) - count(b)),
    pairs = [],
    i;
  // Such numbers have nothing to do with each other.
  if (gap > 2) return pairs;
  if (gap)
    return shared(a.split("").reverse(), b.split("").reverse()).map((pair) => {
      return [a.length - 1 - pair[0], b.length - 1 - pair[1]];
    });
  for (i = 1; i <= Math.min(a.length, b.length); i++)
    if (a[a.length - i] === b[b.length - i]) pairs.push([a.length - i, b.length - i]);
  return pairs;
}

function words(text) {
  var out = [],
    start = -1,
    i;
  for (i = 0; i <= text.length; i++) {
    if (i < text.length && text[i] !== " " && text[i] !== "\u00a0") {
      if (start < 0) start = i;
    } else if (start >= 0) {
      out.push({ text: text.slice(start, i), at: start });
      start = -1;
    }
  }
  return out;
}

// For each letter of the new text, the place of the letter it was, if any.
function match(before, after) {
  var was = words(before),
    now = words(after),
    partner = [],
    taken = [],
    kept = [],
    i;
  // Any number can turn into any other.
  function token(word) {
    return isNumber(word.text) ? "\u0000" : word.text;
  }
  function join(old, next) {
    partner[next] = old;
    taken[old] = true;
  }
  function each(act) {
    now.forEach((word, next) => {
      if (partner[next] === undefined) act(word, next);
    });
  }
  var anchors = shared(was.map(token), now.map(token));
  anchors.forEach((pair) => {
    join(pair[0], pair[1]);
  });
  // How many words that stay come before this one.
  function gap(side, place) {
    return anchors.filter((pair) => pair[side] < place).length;
  }
  // The same word in another place.
  each((word, next) => {
    for (i = 0; i < was.length; i++) if (!taken[i] && token(was[i]) === token(word)) return join(i, next);
  });
  // A similar word, as long as its letters cross none that stay.
  each((word, next) => {
    var best = ALIKE,
      found = -1;
    was.forEach((old, place) => {
      if (taken[place] || gap(0, place) !== gap(1, next)) return;
      var share = shared(old.text, word.text).length / Math.max(old.text.length, word.text.length);
      if (share > best) {
        best = share;
        found = place;
      }
    });
    if (found >= 0) join(found, next);
  });
  now.forEach((word, next) => {
    var old = was[partner[next]];
    if (!old) return;
    var pairs = isNumber(old.text) && isNumber(word.text) ? digits(old.text, word.text) : shared(old.text, word.text);
    pairs.forEach((pair) => {
      kept[word.at + pair[1]] = old.at + pair[0];
    });
  });
  // A space goes with the word before it, so that words that stay together are one piece.
  for (i = 1; i < after.length; i++)
    if (kept[i] === undefined && kept[i - 1] !== undefined && after[i] === before[kept[i - 1] + 1] && !after[i].trim())
      kept[i] = kept[i - 1] + 1;
  return kept;
}

// Marks the letters of numbers, which roll up and down in their place instead of only fading.
function rolls(text) {
  var out = [];
  words(text).forEach((word) => {
    if (isNumber(word.text)) for (var i = 0; i < word.text.length; i++) out[word.at + i] = true;
  });
  return out;
}

// The pieces that take one text to the other. kind: 0 stays, 1 arrives, -1 leaves. rise: where a number comes from
// or goes to, in lines. at and was: the places of its first letter in the new and the old text.
// holder tells which moving piece holds a letter of the old text, because letters of two pieces move apart.
function pieces(before, after, width, align, holder) {
  function places(text) {
    var start = -width(text) * align;
    return text.split("").map((_, i) => start + width(text.slice(0, i)));
  }
  var was = places(before),
    now = places(after),
    kept = match(before, after),
    stays = [],
    out = [];
  var fresh = rolls(after),
    stale = rolls(before);
  kept.forEach((old, place) => {
    stays[old] = place;
  });
  // How far the nearest letter that stays travels.
  function drift(place, list, step) {
    for (var i = step < 0 ? Math.min(place, list.length - 1) : place; i >= 0 && i < list.length; i += step)
      if (list[i] !== undefined) return list === kept ? now[i] - was[list[i]] : now[list[i]] - was[i];
  }
  function near(place, list, step) {
    var first = drift(place, list, step);
    return first === undefined ? drift(place, list, -step) || 0 : first;
  }
  function add(piece) {
    var last = out[out.length - 1];
    // Neighbours that move and fade alike travel as one piece, because each piece costs time to start.
    if (
      last &&
      last.kind === piece.kind &&
      last.rise === piece.rise &&
      last.holder === piece.holder &&
      (piece.kind < 0 ? last.was + last.text.length === piece.was : last.at + last.text.length === piece.at) &&
      (piece.kind || last.was + last.text.length === piece.was) &&
      Math.abs(last.to - last.from - piece.to + piece.from) < 0.5
    )
      last.text += piece.text;
    else out.push(piece);
  }
  after.split("").forEach((letter, i) => {
    var old = kept[i],
      stay = old !== undefined;
    add({
      text: letter,
      kind: stay ? 0 : 1,
      at: i,
      was: stay ? old : -1,
      holder: stay ? holder(old) : -1,
      from: stay ? was[old] : now[i] - near(i, kept, -1),
      to: now[i],
      rise: stay || !fresh[i] ? 0 : isDigit(letter) ? -1 : 1,
    });
  });
  before.split("").forEach((letter, i) => {
    if (stays[i] === undefined)
      add({
        text: letter,
        kind: -1,
        at: -1,
        was: i,
        holder: holder(i),
        from: was[i],
        to: was[i] + near(i, stays, 1),
        rise: stale[i] ? 1 : 0,
      });
  });
  out = out.filter((piece) => piece.text.trim() !== "");
  out.forEach((piece) => {
    piece.shape = piece.kind !== 0 && !piece.rise && piece.text.length >= GROUP;
  });
  return out;
}
