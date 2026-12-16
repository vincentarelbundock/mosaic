#import "@local/mosaic:0.0.3" as m

#show: m.setup

== Equal heights

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  m.components.callout(title: [Finding], height: 190pt)[
    Null results remain rare.
  ],
  m.components.callout(title: [Caveat], role: "warning", height: 190pt)[
    The sample covers only three journals, all of them in one field.
  ],
)
