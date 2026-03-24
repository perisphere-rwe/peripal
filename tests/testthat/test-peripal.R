test_that("peripal returns correct number of discrete colors", {
  expect_length(peripal(1), 1)
  expect_length(peripal(3), 3)
  expect_length(peripal(7), 7)
})

test_that("peripal returns valid hex strings", {
  cols <- peripal(5)
  expect_match(cols, "^#[0-9A-Fa-f]{6}$")
})

test_that("peripal interpolates when n exceeds palette size", {
  cols <- peripal(10)
  expect_length(cols, 10)
  expect_match(cols, "^#[0-9A-Fa-f]{6}$")
})

test_that("peripal returns single hex for a color name", {
  expect_identical(peripal("teal"), "#37BEB3")
  expect_identical(peripal("darkblue"), "#006FBE")
  expect_identical(peripal("firebrick"), "#B22222")
})

test_that("peripal errors on unknown color name", {
  expect_snapshot(peripal("chartreuse"), error = TRUE)
})

test_that("peripal returns full palette when n equals palette length", {
  full <- peripal(7)
  expect_length(full, 7)
})

test_that("peripal respects a custom palette", {
  custom <- c(a = "#111111", b = "#222222", c = "#333333")
  expect_identical(peripal(1, palette = custom), "#222222")
  expect_identical(peripal(3, palette = custom), c("#111111", "#222222", "#333333"))
})

# ── Monochromatic gradient (gradient = TRUE) ──────────────────────────────────

test_that("peripal gradient = TRUE returns 3 hex colors", {
  ramp <- peripal(4, gradient = TRUE)
  expect_length(ramp, 3)
  expect_match(ramp, "^#[0-9A-Fa-f]{6}$")
})

test_that("peripal gradient = TRUE middle stop equals the anchor color", {
  ramp <- peripal(4, gradient = TRUE)   # teal anchor
  expect_identical(ramp[2], "#37BEB3")
})

test_that("peripal gradient = TRUE accepts a color name", {
  ramp <- peripal("darkblue", gradient = TRUE)
  expect_length(ramp, 3)
  expect_identical(ramp[2], "#006FBE")
})

test_that("peripal gradient = TRUE errors for out-of-range n", {
  expect_snapshot(peripal(0, gradient = TRUE), error = TRUE)
  expect_snapshot(peripal(99, gradient = TRUE), error = TRUE)
})

test_that("peripal gradient_light and gradient_dark shift tint/shade", {
  ramp_default <- peripal(4, gradient = TRUE)
  ramp_lighter <- peripal(4, gradient = TRUE, gradient_light = 0.90)
  ramp_darker  <- peripal(4, gradient = TRUE, gradient_dark  = 0.80)
  # Lighter tint should differ from default
  expect_false(identical(ramp_default[1], ramp_lighter[1]))
  # Darker shade should differ from default
  expect_false(identical(ramp_default[3], ramp_darker[3]))
})

# ── Named gradient presets ────────────────────────────────────────────────────

test_that("peripal returns 2 stops for 2-stop presets", {
  for (nm in c("brand_cool", "teal_purple", "yellow_darkblue", "yellow_purple")) {
    expect_length(peripal(gradient = nm), 2)
  }
})

test_that("peripal returns 3 stops for 3-stop presets", {
  for (nm in c("brand_diverging", "warm_cool", "cool_sequential", "brand_full")) {
    expect_length(peripal(gradient = nm), 3)
  }
})

test_that("peripal preset stops are valid hex strings", {
  stops <- peripal(gradient = "warm_cool")
  expect_match(stops, "^#[0-9A-Fa-f]{6}$")
})

test_that("peripal errors on unknown gradient preset", {
  expect_snapshot(peripal(gradient = "rainbow"), error = TRUE)
})

# ── scale_fill_peripal ────────────────────────────────────────────────────────

test_that("scale_fill_peripal returns a ggplot2 Scale for discrete data", {
  sc <- scale_fill_peripal(3)
  expect_s3_class(sc, "ScaleDiscrete")
})

test_that("scale_fill_peripal returns a continuous scale for 2-stop gradient", {
  sc <- scale_fill_peripal(gradient = "brand_cool")
  expect_s3_class(sc, "ScaleContinuous")
})

test_that("scale_fill_peripal returns a continuous scale for 3-stop gradient", {
  sc <- scale_fill_peripal(gradient = "warm_cool", midpoint = 0)
  expect_s3_class(sc, "ScaleContinuous")
})

test_that("scale_fill_peripal errors when midpoint missing for 3-stop gradient", {
  expect_snapshot(scale_fill_peripal(gradient = "warm_cool"), error = TRUE)
})

test_that("scale_fill_peripal errors on invalid direction", {
  expect_snapshot(scale_fill_peripal(3, direction = 0), error = TRUE)
})

test_that("scale_fill_peripal direction = -1 reverses the palette", {
  sc_fwd <- scale_fill_peripal(3)
  sc_rev <- scale_fill_peripal(3, direction = -1)
  expect_false(identical(sc_fwd$palette(3), sc_rev$palette(3)))
})

# ── scale_color_peripal ───────────────────────────────────────────────────────

test_that("scale_color_peripal returns a ggplot2 Scale for discrete data", {
  sc <- scale_color_peripal(3)
  expect_s3_class(sc, "ScaleDiscrete")
})

test_that("scale_color_peripal returns a continuous scale for 2-stop gradient", {
  sc <- scale_color_peripal(gradient = "brand_cool")
  expect_s3_class(sc, "ScaleContinuous")
})

test_that("scale_color_peripal errors when midpoint missing for 3-stop gradient", {
  expect_snapshot(scale_color_peripal(gradient = "warm_cool"), error = TRUE)
})
