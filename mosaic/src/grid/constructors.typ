// Public and internal constructors for canonical grid nodes.
#import "../shared.typ": tag, fail, validate-keys
#import "model.typ": (
  plane-ids, is-node, is-track, axis-name,
  is-inset, is-stroke, is-track-size,
)
#import "validation.typ": validate

#let validate-cell-id(identifier, id, name) = {
  if identifier.named().len() > 0 {
    fail(name + " accepts only a cell id and optional fixed content")
  }
  let positional = identifier.pos()
  if positional.len() > 1 {
    fail(name + " accepts at most one positional argument, the cell id")
  }
  let resolved = if positional.len() == 1 {
    if id != none {
      fail("cell id must be passed positionally or through id:, not both")
    }
    positional.first()
  } else {
    id
  }
  // No id at all is an unnamed cell, filled only by position. An explicit
  // `none` passed positionally is the same cell spelled out.
  if resolved == none {
    return none
  }
  if type(resolved) != str or resolved == "" {
    fail("cell id must be a non-empty string")
  }
  if resolved in plane-ids {
    fail("cell id " + repr(resolved) + " is reserved for the " + resolved + " plane")
  }
  resolved
}

// Internal cell constructor used by layout resolvers and setup defaults.
#let make-cell(
  ..identifier,
  content: none,
  style: (:),
  id: none,
) = {
  let id = validate-cell-id(identifier, id, "make-cell")
  if type(style) != dictionary {
    fail("make-cell style must be a dictionary")
  }
  // `auto` defers the inset to render time, where `settings.spacing.inset` is
  // readable. Injecting a literal here would silently outrank the configured
  // token, since a cell that leaves `inset` at `auto` contributes no key of its
  // own. The key is always present so an otherwise-bare cell still carries a
  // style and reaches `render-cell`.
  (
    mosaic: tag,
    kind: "cell",
    content: content,
    style: (inset: auto) + style,
    id: id,
  )
}

/// Creates a structural leaf cell in a Mosaic grid tree.
///
/// A cell is where slide content lands. Its id is optional: when given, it
/// must be a non-empty string, unique within the tree, and not one of the
/// reserved plane ids `background` or `foreground`. Pass it positionally or
/// through `id:`, but not both. Without one the cell is unnamed (see below).
///
/// ```typ
/// #mosaic.grids.rows(
///   mosaic.grids.track(auto, mosaic.grids.cell("header")),
///   mosaic.grids.cell("body"),
/// )
/// ```
///
/// *Unnamed cells*
///
/// A cell without an id is unnamed: positional slide bodies fill it, and
/// nothing else can reach it. It has no label, `cells:` cannot address it, and
/// a deck default in `setup(cells:)` never lands in it. Give a cell a name as
/// soon as anything needs to refer to it. Write `cell()` for an unnamed cell
/// that keeps the cell options, such as a picture with no inset, or sized
/// through `track(2fr, cell())`; a bare count in `columns` or `rows` makes
/// several at once.
///
/// ```typ
/// #mosaic.grids.columns(mosaic.grids.cell(inset: 0pt), 1)
/// ```
///
/// Unnamed cells cannot clash, so a subtree made only of unnamed cells can be
/// placed in a grid more than once. A subtree that names any cell still
/// fails with `duplicate cell id` the second time.
///
/// *Styling*
///
/// Cells are structural only. Every rendered named cell is labeled
/// `<mosaic-cell-ID>`, so appearance comes from native Typst rules: `set text`
/// and friends for properties of the content, `set block` for the cell's own
/// block.
///
/// ```typ
/// #show label("mosaic-cell-body"): set text(size: 0.9em)
/// #show label("mosaic-cell-body"): set block(fill: luma(240))
/// ```
///
/// -> dictionary
#let cell(
  /// The cell id, as the sole positional argument. Give it here or through
  /// `id:`, or omit it for an unnamed cell.
  /// -> arguments
  ..identifier,
  /// Fixed content rendered in place of a slide body, so the surrounding slide
  /// supplies no block for this cell.
  /// -> content | none
  content: none,
  /// The cell id, when it is not passed positionally. `none`, with no
  /// positional id either, makes an unnamed cell.
  /// -> str | none
  id: none,
  /// Native Typst inset applied inside the cell's labeled block. `auto` uses
  /// the `spacing.inset` configured on `setup`, except for a compact cell, one
  /// directly in an `auto` row track, which hugs its content: it keeps
  /// `spacing.inset` left and right and takes `spacing.compact-inset` above
  /// and below, exactly like the header and footer of the built-in layouts.
  /// -> auto | length | relative | dictionary
  inset: auto,
) = {
  if identifier.named().len() > 0 {
    fail("cell accepts only a cell id, optional fixed content, and inset")
  }
  let id = validate-cell-id(identifier, id, "cell")
  if content != none and type(content) != std.content {
    fail("cell content must be content or none")
  }
  if inset != auto and not is-inset(inset) {
    fail(
      "cell inset must be auto, a length, or a dictionary of sides with "
        + "length values",
    )
  }
  make-cell(
    id: id,
    content: content,
    style: if inset == auto { (:) } else { (inset: inset) },
  )
}

/// Associates an explicit native track size with one child of `columns` or
/// `rows`.
///
/// Unwrapped children of a split take `1fr` and therefore share the space
/// evenly. Wrap one in `track` to give it a size of its own.
///
/// ```typ
/// #mosaic.grids.rows(
///   mosaic.grids.track(auto, "header"),  // as tall as its content
///   "body",                              // 1fr, taking the rest
///   mosaic.grids.track(2em, "footer"),   // a fixed strip
/// )
/// ```
///
/// The wrapper is temporary: `columns` or `rows` unwraps it while constructing
/// the split, so a `track` value never appears in a resolved tree.
///
/// -> dictionary
#let track(
  /// Native Typst grid track size. `auto` sizes to the child's content, a
  /// length or ratio fixes it, and a fraction such as `2fr` takes a share of
  /// what remains.
  /// -> auto | length | ratio | relative | fraction
  size,
  /// The child to size: a string cell id, or a canonical Mosaic grid node built
  /// with `cell`, `columns`, or `rows`. A node wrapped in `steps.on` is also
  /// accepted, so an incrementally revealed child can carry its own size. A
  /// track sizes one child, so it does not take a count: size an unnamed cell
  /// with `track(2fr, cell())`.
  /// -> str | dictionary
  child,
) = {
  if not is-track-size(size) {
    fail(
      "track size must be auto, a fixed or relative length, or a"
        + " fractional length",
    )
  }
  (
    mosaic: tag,
    kind: "track",
    size: size,
    child: child,
  )
}

// The only named options a split accepts; anything else in the sink is a
// misspelling, and `validate-keys` names it.
#let split-options = ("gutter", "stroke")

// One child of a split as the `(size, child)` pairs it contributes: one pair
// for a cell id or a node, and one unnamed `1fr` cell per unit of a count.
#let validate-split-child(value, name) = {
  if type(value) == int {
    if value < 1 {
      fail(name + " count must be a positive integer, got " + repr(value))
    }
    return range(value).map(_ => (1fr, cell()))
  }
  let size = 1fr
  let child = value
  if is-track(value) {
    size = value.size
    child = value.child
    if type(child) == int {
      fail(
        "track sizes one child, so it cannot take a count; write "
          + "track(size, cell()) for one unnamed cell",
      )
    }
  }
  if type(child) == str {
    child = cell(id: child)
  } else if not is-node(child) {
    fail(
      "columns/rows children must be string cell IDs, Mosaic grid nodes, "
        + "or positive integer counts",
    )
  }
  ((size, child),)
}

// Canonical branch constructor. Public callers use mosaic.grids.columns()
// and mosaic.grids.rows(), which pass a literal axis. Child normalization
// guarantees node children and a per-child track, so the trailing `validate`
// owns the structural checks; only the gutter and stroke values are validated
// here.
#let make-split(axis, gutter, stroke, children) = {
  let name = axis-name(axis)
  if children.len() == 0 {
    fail(name + " must contain at least one child")
  }
  if not is-track-size(gutter) {
    fail(name + " gutter must be a native Typst track size")
  }
  if not is-stroke(stroke) {
    fail(name + " stroke must be none or a native Typst stroke")
  }
  let parts = children.map(child => validate-split-child(child, name)).join()
  let result = (
    mosaic: tag,
    kind: "split",
    axis: axis,
    tracks: parts.map(part => part.at(0)),
    gutter: gutter,
    stroke: stroke,
    children: parts.map(part => part.at(1)),
  )
  validate(result)
}

/// Splits the available width, arranging its children as columns.
///
/// Children may be given in four forms, freely mixed:
///
/// - A string, which is shorthand for `cell(id)`.
/// - A positive integer, a count of unnamed cells: `columns(3)` is three
///   cells that only positional slide bodies fill, and `columns(2, "note")`
///   is two of them, then `note`. See `cell` for what an unnamed cell can and
///   cannot do.
/// - A node built with `cell`, `columns`, or `rows`, so splits nest to any
///   depth.
/// - A string or a node wrapped in `track` to give it an explicit track size.
///
/// A node may also be wrapped in `steps.on` so its visibility changes across
/// incremental reveal steps.
///
/// Each unwrapped child receives a `1fr` column, so an unadorned `columns`
/// divides the width evenly.
///
/// ```typ
/// #mosaic.grids.columns(
///   gutter: 1em,
///   stroke: 0.5pt + gray,
///   mosaic.grids.track(2fr, "left"),
///   "right",
/// )
/// ```
///
/// -> dictionary
#let columns(
  /// Native Typst track size used between adjacent columns.
  /// -> auto | length | ratio | relative | fraction
  gutter: 0pt,
  /// Stroke drawn along each interior column boundary, centered in the gutter.
  /// A gutter of `0pt` leaves the stroke sitting directly between the columns.
  /// -> none | length | color | gradient | tiling | stroke | dictionary
  stroke: none,
  /// The columns: string cell ids, counts of unnamed cells, Mosaic grid
  /// nodes, or values wrapped with `track`. At least one cell is required.
  /// -> arguments
  ..children,
) = {
  _ = validate-keys(children.named(), split-options, "columns")
  make-split("width", gutter, stroke, children.pos())
}

/// Splits the available height, arranging its children as rows.
///
/// Children take the same forms as in `columns`: a string cell id, a count of
/// unnamed cells, a Mosaic grid node, a string or node wrapped in `track`, or
/// a node wrapped in `steps.on` for incremental reveal. Each unwrapped child
/// receives a `1fr` row, and each cell of a count one row of its own.
///
/// ```typ
/// #mosaic.grids.rows(
///   gutter: 0.7em,
///   mosaic.grids.track(auto, "header"),
///   mosaic.grids.columns(gutter: 1em, "left", "right"),
///   mosaic.grids.track(auto, "footer"),
/// )
/// ```
///
/// A cell directly in an `auto` row hugs its content; see the `inset`
/// parameter of `cell`.
///
/// -> dictionary
#let rows(
  /// Native Typst track size used between adjacent rows.
  /// -> auto | length | ratio | relative | fraction
  gutter: 0pt,
  /// Stroke drawn along each interior row boundary, centered in the gutter.
  /// -> none | length | color | gradient | tiling | stroke | dictionary
  stroke: none,
  /// The rows: string cell ids, counts of unnamed cells, Mosaic grid nodes,
  /// or values wrapped with `track`. At least one cell is required.
  /// -> arguments
  ..children,
) = {
  _ = validate-keys(children.named(), split-options, "rows")
  make-split("height", gutter, stroke, children.pos())
}


