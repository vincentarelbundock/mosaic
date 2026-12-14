// A component outside a deck draws itself as it always has: nothing walks its
// content there, so a step or a note in its body is inert and the component
// still renders. scripts/run-tests.py asserts the words are on the page.
#import "@local/mosaic:0.0.3" as m

#set page(width: 12cm, height: 8cm, margin: 1cm)

#m.components.card[STANDALONECARD #m.note[Nowhere to go.]]

#m.components.callout(title: [STANDALONETITLE])[STANDALONECALLOUT]

#m.components.quote(attribution: [STANDALONEWHO])[STANDALONEQUOTE]

#m.components.badge[STANDALONEBADGE]

#context {
  let body = [
    First paragraph.

    - One
    - Two
  ]
  set list(spacing: 1em)
  let normal = measure(m.components.callout(body, width: 8cm, inset: 2pt)).height
  let compact = measure(m.components.callout(body, compact: true, width: 8cm, inset: 2pt)).height
  assert(compact < normal)

  let roomy = measure(m.components.callout([Example])).height
  let snug = measure(m.components.callout([Example], compact: true)).height
  assert(snug < roomy)

  let fixed = measure(m.components.callout(body, compact: true, width: 8cm, height: 5cm))
  assert(fixed.height == 5cm)

  let short = [Example]
  let compact-with-inset = m.components.callout(short, compact: true, inset: 2pt)
  let normal-with-inset = m.components.callout(short, inset: 2pt)
  assert(measure(compact-with-inset) == measure(normal-with-inset))
}
