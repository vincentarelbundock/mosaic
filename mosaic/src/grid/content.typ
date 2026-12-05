// Slide-content routing for canonical grid trees.
#import "../shared.typ": fail
#import "traversal.typ": resolve-cell-ids, fold-grid

// The key a cell's content is stored under in the id -> content map: its id,
// or, for an unnamed cell, the private key `resolve-cell-keys` stamped on it.
// An unstamped unnamed cell has no key yet and reads `none`.
#let cell-key(cell) = if cell.id != none {
  cell.id
} else {
  cell.at("key", default: none)
}

// The phrase a diagnostic uses for a cell: its quoted id, or, for an unnamed
// cell, the description `resolve-cell-keys` stamped on it.
#let describe-cell(cell) = if cell.id != none {
  "cell " + repr(cell.id)
} else {
  cell.at("description", default: "unnamed cell")
}

// The keys of every content-bearing cell (content == none), in the same
// depth-first declaration order that positional bodies fill. This is the
// single ordered destination list; named content is normalized against it.
#let body-cell-ids(node) = fold-grid(
  node,
  cell => if cell.content == none { (cell-key(cell),) } else { () },
  (node, child) => child,
  (node, children) => children.flatten(),
)

#let has-unnamed-cells(node) = resolve-cell-ids(node).any(id => id == none)

#let stamp-cells(node, state) = {
  if node.kind == "cell" {
    if node.id != none {
      if node.content == none { state.body += 1 }
      return (node, state)
    }
    state.unnamed += 1
    let key = "unnamed-" + str(state.unnamed)
    while key in state.taken { key = "_" + key }
    let description = if node.content == none {
      state.body += 1
      "cell " + str(state.body) + " of " + str(state.total) + ", unnamed"
    } else {
      "unnamed fixed-content cell"
    }
    (node + (key: key, description: description), state)
  } else if node.kind == "on" {
    let (child, state) = stamp-cells(node.child, state)
    (node + (child: child), state)
  } else {
    let children = ()
    for child in node.children {
      let (stamped, next) = stamp-cells(child, state)
      children.push(stamped)
      state = next
    }
    (node + (children: children), state)
  }
}

// Gives every unnamed cell of a validated grid a private key and a
// description, once per slide, after validation. The content map is keyed by
// cell id, so an unnamed cell needs a key of its own; it is chosen to differ
// from every id in the grid, and `resolve-content` checks the names a slide
// supplies against the grid's ids alone, so no spelling an author writes can
// reach an unnamed cell. The key depends only on the grid's structure, so the
// grid of every frame of a slide gets the same keys. The description names
// the cell's place among the cells that take a body ("cell 3 of 5,
// unnamed"), which is what an author counts when filling it by position.
// Stamped cells carry two fields the canonical cell record does not have, so
// a stamped grid is never validated again.
#let resolve-cell-keys(node) = {
  if not has-unnamed-cells(node) {
    return node
  }
  let state = (
    unnamed: 0,
    body: 0,
    total: body-cell-ids(node).len(),
    taken: resolve-cell-ids(node).filter(id => id != none),
  )
  stamp-cells(node, state).at(0)
}

// Key -> how a list of cells names each content-bearing cell: a named cell
// by its quoted id, an unnamed one by its description.
#let body-cell-descriptions(node) = {
  let pairs = fold-grid(
    node,
    cell => if cell.content == none {
      let phrase = if cell.id != none { repr(cell.id) } else { describe-cell(cell) }
      ((cell-key(cell), phrase),)
    } else { () },
    (node, child) => child,
    (node, children) => children.join(),
  )
  pairs.to-dict()
}

// Resolve a slide's content into one id -> content map, the single internal
// representation the renderer consumes. Setup defaults are fallbacks for
// content-bearing cells that exist in this resolved grid. Named slide content
// overrides those defaults; `none` explicitly suppresses one.
//
// Cells named in `cells:` are filled from it first and leave the pool. The
// positional bodies then fill the cells that remain, in depth-first layout
// order, starting with the first: the header, the footer, and cells with a
// deck default are filled like any other, and a body's content is never
// read. Fewer bodies than cells leaves the trailing cells to their deck
// default, or empty; more is an error; none at all is an empty slide.
//
// `none` means "suppress", so suppressing a cell this layout does not have is
// already true and resolves to a no-op. That matches a setup-level default for
// an absent cell, which is likewise ignored, and it lets one slide say
// `footer: none` across layouts that do not all carry a footer. Any non-`none`
// value for an unknown id is still an error: there the author is supplying
// content that would silently vanish.
//
// Unnamed cells take only positional bodies: `named` is checked against the
// grid's ids, and defaults apply to named cells alone. `allow-keys` admits
// the private keys of unnamed cells in `named` as well, for an automatic
// heading slide, whose content the runtime has already folded onto the cells
// this grid really has.
#let resolve-content(
  node,
  named,
  bodies,
  defaults: (:),
  allow-keys: false,
) = {
  let body-ids = body-cell-ids(node)
  let named-ids = resolve-cell-ids(node).filter(id => id != none)
  let inherited = (:)
  for id in body-ids {
    if id in named-ids and id in defaults {
      let value = defaults.at(id)
      inherited.insert(id, if value == none { [] } else { value })
    }
  }
  // Named content first: each cell `cells:` names is filled from it and
  // leaves the positional pool.
  let all-ids = if allow-keys {
    named-ids + body-ids.filter(id => id not in named-ids)
  } else {
    named-ids
  }
  let explicit = (:)
  for (id, value) in named {
    if id not in all-ids {
      if value == none { continue }
      fail(
        "slide cells contains unknown cell id " + repr(id)
          + if has-unnamed-cells(node) {
            (
              " (cells created by a count or cell() have no id; name the "
                + "cell to address it)"
            )
          } else { "" },
      )
    }
    // A fixed-content cell is a different case: the cell does exist, so
    // `none` there reads as "blank it", which the layout cannot honor.
    // Keeping the error surfaces that rather than silently ignoring it.
    if id not in body-ids {
      fail("slide cells cannot supply fixed-content cell " + repr(id))
    }
    if value != none and type(value) != content {
      fail("slide cells for " + repr(id) + " must be content or none")
    }
    explicit.insert(id, if value == none { [] } else { value })
  }
  // Then the positional bodies, in order, over the cells that remain.
  let remaining = body-ids.filter(id => id not in explicit)
  if bodies.len() > remaining.len() {
    let cells = if remaining.len() == 1 { " cell" } else { " cells" }
    fail(
      "slide received " + str(bodies.len()) + " positional "
        + (if bodies.len() == 1 { "body" } else { "bodies" })
        + ", but this layout has "
        + (
          if remaining.len() == 0 { "no cells" } else { str(remaining.len()) + cells }
        )
        + (if explicit.len() > 0 { " not named in cells:" } else { "" })
        + " to fill"
        + (
          if remaining.len() == 0 { "" } else {
            let phrases = body-cell-descriptions(node)
            ": " + remaining.map(id => phrases.at(id)).join(", ")
          }
        ),
    )
  }
  let destination-ids = remaining.slice(0, bodies.len())
  let resolved = inherited + explicit
  for (index, id) in destination-ids.enumerate() {
    resolved.insert(id, bodies.at(index))
  }
  for id in body-ids {
    if id not in resolved {
      resolved.insert(id, [])
    }
  }
  resolved
}
