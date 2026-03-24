# peripal errors on unknown color name

    Code
      peripal("chartreuse")
    Condition
      Error in `resolve_n()`:
      ! Unknown color name 'chartreuse'. Valid names: firebrick, darkorange, yellow, teal, lightblue, darkblue, purple.

# peripal gradient = TRUE errors for out-of-range n

    Code
      peripal(0, gradient = TRUE)
    Condition
      Error in `peripal()`:
      ! For gradient = TRUE, n must be between 1 and 7 to index into the default palette.

---

    Code
      peripal(99, gradient = TRUE)
    Condition
      Error in `peripal()`:
      ! For gradient = TRUE, n must be between 1 and 7 to index into the default palette.

# peripal errors on unknown gradient preset

    Code
      peripal(gradient = "rainbow")
    Condition
      Error in `peripal()`:
      ! Unknown gradient preset 'rainbow'. Valid options: brand_cool, teal_purple, yellow_darkblue, yellow_purple, brand_diverging, warm_cool, cool_sequential, brand_full.

# scale_fill_peripal errors when midpoint missing for 3-stop gradient

    Code
      scale_fill_peripal(gradient = "warm_cool")
    Condition
      Error in `scale_fill_peripal()`:
      ! midpoint must be set for 3-stop gradients. Set midpoint to a meaningful value in your data, e.g. midpoint = median(df$variable).

# scale_fill_peripal errors on invalid direction

    Code
      scale_fill_peripal(3, direction = 0)
    Condition
      Error in `scale_fill_peripal()`:
      ! direction must be 1 or -1.

# scale_color_peripal errors when midpoint missing for 3-stop gradient

    Code
      scale_color_peripal(gradient = "warm_cool")
    Condition
      Error in `scale_color_peripal()`:
      ! midpoint must be set for 3-stop gradients. Set midpoint to a meaningful value in your data, e.g. midpoint = median(df$variable).

