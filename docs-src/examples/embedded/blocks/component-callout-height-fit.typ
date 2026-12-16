#import "@local/mosaic:0.0.3" as m

#show: m.setup

== Equal heights, fitted text

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  m.components.callout(title: [Finding], height: 190pt, m.fit[
    Null results remain rare.
  ]),
  m.components.callout(title: [Caveat], role: "warning", height: 190pt, m.fit[
    The sample covers only three journals, all of them in one field, and it
    leaves out every paper that was rejected or never submitted.
  ]),
)
