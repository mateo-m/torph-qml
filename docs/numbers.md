# Numbers

Figures morph by place value, with the rules of [Torph](https://github.com/lochie/torph). Digits roll up or down in their place, and the symbols around them (currency, separators, signs, suffixes) move with the places they belong to. `1,204` to `1,318` rolls the hundreds and tens and leaves the thousands alone.

It is on by default for each word that is a number.

```qml
TorphText {
	text: "$" + total.toLocaleString(Qt.locale("en"), "f", 0)
}
```

## Longer and shorter numbers

A digit keeps its place counted from the end, so `20` to `120` adds a place on the left and keeps the rest. If the two numbers differ by more than two digits, no digit is kept and the whole number changes.

## Formatting

`text` is a string. Format the number yourself, for example with `toLocaleString`. Torph can also format a number for you with `locale` and `decimals`. This port cannot.

## Input fields

Torph has `cursorIndex` for a field that someone types in. This port does not have it. Set `still: true` on such a label.
