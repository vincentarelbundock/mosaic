#import "@local/mosaic:0.0.3" as mosaic

#show: mosaic.setup
// An unnamed cell has no id, so no spelling addresses it.
#mosaic.slide(layout: mosaic.grids.columns(3), cells: ("2": [x]))
