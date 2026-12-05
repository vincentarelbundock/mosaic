#import "@local/mosaic:0.0.3" as m
#import "support/grid.typ" as grid-test
#import "support/anchor.typ": anchors

// Unnamed cells: a count in `columns`/`rows` and an id-less `cell()`. They are
// filled only by position, carry no label, take no deck default, and cannot
// clash, so a subtree of them can be placed twice.
#show: m.setup.with(
  overflow: "record",
  cells: (footer: [DECKFOOTER]),
)

// A count is that many `1fr` unnamed cells.
#let three = m.grids.columns(gutter: 1em, 3)
#assert(grid-test.count(three) == 3)
#assert(three.tracks == (1fr, 1fr, 1fr))
#assert(grid-test.info(three, 1).id == none)
#assert(grid-test.bodies(three) == 3)

// Counts and names mix, in order.
#let mixed = m.grids.columns(2, "note")
#assert(grid-test.count(mixed) == 3)
#assert(grid-test.info(mixed, 0).id == none)
#assert(grid-test.info(mixed, 2).id == "note")

// An id-less cell keeps the cell options, and a track sizes it.
#let sized = m.grids.columns(m.grids.track(2fr, m.grids.cell(inset: 0pt)), 1)
#assert(sized.tracks == (2fr, 1fr))
#assert(grid-test.info(sized, 0).cell.style.inset == 0pt)
#assert(grid-test.info(sized, 1).cell.style.inset == auto)
#assert(m.grids.cell().id == none)
#assert(m.grids.cell(id: none).id == none)

// Reuse: a subtree of unnamed cells placed twice is not a duplicate.
#let pair = m.grids.columns(gutter: 1em, 2)
#let reused = m.grids.rows(gutter: 1em, pair, pair)
#assert(grid-test.count(reused) == 4)
#assert(grid-test.info(reused, 3).path == (1, 1))

// 1. A count, filled by position.
#m.slide(layout: three)[COUNTFIRST][COUNTSECOND][COUNTTHIRD]

// 2. Named and unnamed cells mixed: the named footer takes the deck default,
//    and the unnamed cells take none of it.
#let two-up = m.grids.rows(
  m.grids.track(auto, "header"),
  m.grids.columns(gutter: 1em, 2),
  m.grids.track(auto, "footer"),
)
#m.slide(layout: two-up)[== MIXEDHEADER][MIXEDLEFT][MIXEDRIGHT]

// 3. Fewer bodies than cells leaves the trailing unnamed cell empty.
#m.slide(layout: two-up)[== SHORTHEADER][SHORTLEFT]

// 4. The same subtree twice.
#m.slide(layout: reused)[REUSEA][REUSEB][REUSEC][REUSED]

// 5. A named cell keeps its label and anchors beside unnamed ones, and
//    `cells:` fills it while the positional bodies fill the rest.
#show label("mosaic-cell-note"): set text(fill: red)
#m.slide(layout: mixed, cells: (note: [NOTEASIDE]))[NOTELEFT][NOTERIGHT]

// 6. A named cell spelled like an unnamed cell's private key does not
//    collide with it.
#m.slide(layout: m.grids.columns(1, "unnamed-1", 1))[KEYA][KEYB][KEYC]
#m.slide(layout: m.grids.columns(1), cells: ("unnamed-1": none))[KEYNONE]

// 7. An unnamed cell revealed on a later step.
#m.slide(layout: m.grids.columns("left", m.steps.on("2-", m.grids.cell())))[
  STEPLEFT
][STEPRIGHT]

// 8. An unnamed cell that overflows is recorded with no id and a
//    description of its place among the cells that take a body.
#m.slide(layout: m.grids.columns("left", 1))[OVERLEFT][#v(40cm)]

// 9. An id spelled as another id plus a point name keeps its label to
//    itself: anchor points carry their own label and say whose they are.
#m.slide(layout: m.grids.rows("body", "body-top"))[ANCHORA][ANCHORB]

#context {
  assert(query(<mosaic-cell-body-top>).len() == 1)
  assert(query(<mosaic-cell-body-top>).first().func() == block)
  assert(anchors("body", "top").len() == 1)
  assert(anchors("body-top", "top").len() == 1)
  assert(query(<mosaic-cell-note>).len() == 1)
  assert(anchors("note", "top").len() == 1)
  assert(query(<mosaic-cell-unnamed-1>).len() == 1)
  let records = query(<mosaic-overflow-warning>).map(it => it.value)
  assert(records.len() == 1, message: repr(records))
  assert(records.first().cell == none)
  assert(records.first().description == "unnamed cell 2 of 2")
  assert(
    records.first().message == "mosaic: content overflows unnamed cell 2 of 2",
  )
}
