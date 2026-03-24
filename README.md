# peripal

**peripal** is an R package providing a curated color palette for ggplot2
visualizations, centered on the Perisphere brand colors (teal, light blue,
dark blue) with a warm-to-cool spectrum designed for data visualization.

## Overview

All color logic lives in a single function, `peripal()`, with two drop-in
ggplot2 scale wrappers:

| Function | Purpose |
|---|---|
| `peripal()` | Returns a character vector of hex color codes |
| `scale_fill_peripal()` | ggplot2 fill scale wrapper |
| `scale_color_peripal()` | ggplot2 color/line scale wrapper |

### Default palette

The default palette spans warm to cool in seven colors, with the three
Perisphere brand colors occupying the center positions (4–6):

| # | Name | Hex |
|---|---|---|
| 1 | firebrick | `#B22222` |
| 2 | darkorange | `#E07B00` |
| 3 | yellow | `#F5D67A` |
| 4 | **teal** | `#37BEB3` |
| 5 | **lightblue** | `#00CEFF` |
| 6 | **darkblue** | `#006FBE` |
| 7 | purple | `#912583` |

For small `n`, colors are sampled from the center outward, so brand colors
always appear first. As `n` increases the palette expands to the full
spectrum.

## Installation

```r
# Install from source (once on CRAN: install.packages("peripal"))
devtools::install_local("path/to/peripal")
```

## Usage

### Discrete palettes

```r
library(peripal)
library(ggplot2)

# Get a vector of hex codes
peripal(3)
#> [1] "#37BEB3" "#00CEFF" "#006FBE"

# Retrieve a single brand color by name
peripal("teal")
#> [1] "#37BEB3"

# Use as a ggplot2 fill or color scale
ggplot(mpg, aes(x = drv, fill = drv)) +
  geom_bar() +
  scale_fill_peripal(3)

ggplot(mpg, aes(x = displ, y = hwy, color = class)) +
  geom_point() +
  scale_color_peripal(7)
```

### Monochromatic gradients

Anchor on any palette color to get a three-stop `c(light, base, dark)` ramp
for use with continuous scales:

```r
# By palette position (4 = teal)
peripal(4, gradient = TRUE)
#> [1] "#8FDBD7" "#37BEB3" "#257E79"

# By color name
peripal("darkblue", gradient = TRUE)

# In a ggplot2 scale (midpoint required for 3-stop scales)
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_tile() +
  scale_fill_peripal(4, gradient = TRUE, midpoint = median(faithfuld$density))
```

### Named gradient presets

Eight built-in presets cover common two- and three-stop combinations:

```r
# 2-stop presets — use with scale_fill_gradient / scale_color_gradient
peripal(gradient = "brand_cool")        # teal → dark blue
peripal(gradient = "teal_purple")       # teal → purple
peripal(gradient = "yellow_darkblue")   # yellow → dark blue
peripal(gradient = "yellow_purple")     # yellow → purple

# 3-stop presets — require midpoint in scale wrappers
peripal(gradient = "brand_diverging")   # teal → yellow → purple
peripal(gradient = "warm_cool")         # firebrick → yellow → dark blue
peripal(gradient = "cool_sequential")   # yellow → light blue → dark blue
peripal(gradient = "brand_full")        # teal → light blue → dark blue

# In a ggplot2 scale
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_tile() +
  scale_fill_peripal(gradient = "warm_cool", midpoint = 0.02)
```

### Custom palettes

Any named character vector of hex codes can be substituted for the default
palette. The same midpoint-outward sampling logic applies.

```r
my_palette <- c(rose = "#E63B6F", sand = "#F5C16C", slate = "#4A7FA5")

peripal(2, palette = my_palette)

ggplot(mpg, aes(x = drv, fill = drv)) +
  geom_bar() +
  scale_fill_peripal(3, palette = my_palette)
```

### Reversing the palette

Pass `direction = -1` to any scale wrapper to reverse the color order:

```r
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_tile() +
  scale_fill_peripal(gradient = "yellow_purple", direction = -1)
```

## Quick reference

| Situation | Recommended call |
|---|---|
| Discrete variable (factor, character) | `scale_fill_peripal(n)` / `scale_color_peripal(n)` |
| Continuous, 2-stop gradient | `scale_fill_peripal(gradient = "preset")` |
| Continuous, 3-stop diverging gradient | `scale_fill_peripal(gradient = "preset", midpoint = X)` |
| Continuous, monochromatic gradient | `scale_fill_peripal(n, gradient = TRUE, midpoint = X)` |
| Hex values already in a data column | `scale_fill_identity()` |
| Assigning colors to specific named levels | `scale_fill_manual(values = peripal(n))` |
| Single brand color for a `geom_*` argument | `color = peripal("teal")` |
