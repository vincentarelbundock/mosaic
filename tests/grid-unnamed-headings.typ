#import "@local/mosaic:0.0.3" as m

// Automatic heading slides on configured layouts made of unnamed cells. The
// heading's "header", "body", and "section" content folds onto the cells the
// grid really has: a named header keeps the heading, and the body lands in
// the first unnamed cell.
#show: m.setup.with(layouts: (
  content: m.grids.rows(m.grids.track(auto, "header"), m.grids.columns(2)),
  section: m.grids.columns(1),
))

= SECTIONTITLE

== HEADINGTITLE
HEADINGBODY

// The section title is published from the cell the heading landed in, so
// the section record and the toc see it.
#context {
  let records = query(<mosaic-section-record>)
  assert(records.len() == 1)
  assert(records.first().value.title != none)
  assert(repr(records.first().value.title).contains("SECTIONTITLE"))
}
