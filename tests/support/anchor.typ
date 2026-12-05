// The anchor points a named cell emits for introspection: every point carries
// the label <mosaic-anchor> and names its cell and point in its value. Call
// inside `context`.
#let anchors(cell, name) = query(<mosaic-anchor>).filter(it => (
  it.value.cell == cell and it.value.anchor == name
))
