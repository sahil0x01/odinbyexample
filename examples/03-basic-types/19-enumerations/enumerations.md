---
title: Enumerations
slug: enumerations
chapter: basic-types
order: 8
run: odin run enumerations.odin -file
gotcha: "Odin validates enum values only in switches: a conversion such as `Priority(5)` produces a value with no member behind it, and printing it yields `%!(BAD ENUM VALUE=5)` rather than an error or a panic."
glossary: [enum]
related: [switch, bit-fields-and-bit-sets]
odin: dev-2026-12
---

An `enum` is a type whose values are a fixed list of named constants. This program shows the default numbering, explicit values, the zero value, switch coverage, conversions, ranging over the members, and using an enum as an array index.

<!-- code: enumerations.odin -->
<!-- output: output.txt -->

`Status` has three members starting at 0, and a `u8` backing type so each value is one byte. `Priority` sets `Low = 1` and `Urgent = 10` explicitly and the members in between continue from the previous value (`Medium` is 2, `High` is 3). The zero value of an enum is always its first member, so `unset: Status` is `.Pending`; put the "nothing happened yet" case first.

Members can be written with the short form `.Active` whenever the type is known, which is most of the time: comparisons (`s == .Active`), switch cases, and array literal keys. A `switch` over an enum must handle every listed member or have a `case:` default. The compiler checks this, which is why adding a member later points you at every switch that needs updating.

Converting between an enum and its integer type is explicit in both directions (`u8(s)`, `Status(...)`). A conversion can name a value that is not a member, and nothing complains until you print it: the formatter writes `%!(BAD ENUM VALUE=5)`. Keep enums to values you construct from members and convert only when data comes from outside.

`for status, i in Status` visits every member, which is how you build a menu or validate input. `[Status]string` is an array indexed by the enum, so the labels stay attached to the right member no matter how the list is reordered.
