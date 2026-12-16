#import "/.calepin/calepin.typ" as calepin
#import "/_includes/embedded-examples.typ": embedded-example

#import "/_includes/site.typ": unreleased

#set document(title: [Components])
#metadata((title: "Components")) <website-metadata>

#title()

`m.components` provides reusable Typst content to place inside cells, or inside any native Typst composition. None of these create slides or grids on their own; they are values you place in a cell, a background, a foreground, or any native Typst composition. A component is transparent to Mosaic's own commands: a pause, a step, or a note written inside a `card`, `callout`, `quote`, `badge`, `divider`, or `figure` works as it does in the cell around it, and a dimmed component mutes its fill and border along with its text. Each function has an independent example and gallery. One member, `m.components.progress()`, is documented with the deck infrastructure on the #link("../presenting/footer.html")[Footer and progress] page; it is ordinary content all the same and can sit in any cell.

#unreleased(calepin.elements.callout)[Steps and notes inside a component, the callout's `height:`, and the quote's rail and native arguments are new. The two equal-height examples need the development version; the others compile under the released version as they stand.]

= `card()`

Wrap content in a clipped, bordered panel.

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-card",
  frames: 2,
  title: "components.card()",
)

= `callout()`

Emphasize content with a colored side stripe and an optional title.

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-callout",
  frames: 1,
  title: "components.callout()",
)

A callout is as tall as its content, so two of them side by side end at different heights. Give both the same `height:` to line up their bottom edges, with enough room for the longer one:

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-callout-height",
  frames: 1,
  title: "Callouts of equal height",
)

A fixed height does not grow with its content: text that does not fit is clipped, and Mosaic's overflow check does not report it. Wrap the body in #link("../presenting/overflow.html#fitting-a-block-to-its-cell")[`m.fit`] to scale it down to the room left under the title. A body that already fits keeps its size, so only the longer callout changes. `fit` rejects pauses, steps, and notes in its body, so a callout that reveals its content needs a larger `height:` or less text instead.

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-callout-height-fit",
  frames: 1,
  title: "Callouts of equal height, fitted",
)

= `badge()`

Create a compact inline badge with configurable corners and text styling.

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-badge",
  frames: 1,
  title: "components.badge()",
)

= `quote()`

Typeset a borderless quotation with an optional attribution. A `role:` other than `neutral`, or an explicit `accent:`, draws a rail down its left edge in that color; a plain quotation has none. The component is a superset of Typst's own `quote`, so `block:`, `quotes:`, and a label passed as `attribution:` keep their native meaning.

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-quote",
  frames: 1,
  title: "components.quote()",
)

= `divider()`

Separate content with a horizontal line, with or without a label.

#embedded-example(
  calepin.elements.gallery,
  "blocks/component-divider",
  frames: 1,
  title: "components.divider()",
)
