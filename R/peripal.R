#' @keywords internal
"_PACKAGE"

#' @importFrom grDevices colorRampPalette

# ── Internal helpers ──────────────────────────────────────────────────────────

# Default Perisphere color palette (warm → cool)
.default_colors <- c(
  firebrick  = "#B22222",
  darkorange = "#E07B00",
  yellow     = "#F5D67A",
  teal       = "#37BEB3",
  lightblue  = "#00CEFF",
  darkblue   = "#006FBE",
  purple     = "#912583"
)

# Named gradient presets (2- and 3-stop)
.gradient_presets <- list(
  brand_cool      = c("#37BEB3", "#006FBE"),
  teal_purple     = c("#37BEB3", "#912583"),
  yellow_darkblue = c("#F5D67A", "#006FBE"),
  yellow_purple   = c("#F5D67A", "#912583"),
  brand_diverging = c("#37BEB3", "#F5D67A", "#912583"),
  warm_cool       = c("#B22222", "#F5D67A", "#006FBE"),
  cool_sequential = c("#F5D67A", "#00CEFF", "#006FBE"),
  brand_full      = c("#37BEB3", "#00CEFF", "#006FBE")
)

# Convert a hex color string to a list with r, g, b integer components.
hex_to_rgb <- function(hex) {
  h <- as.integer(paste0("0x", substring(hex, c(2, 4, 6), c(3, 5, 7))))
  list(r = h[1], g = h[2], b = h[3])
}

# Blend hex color toward target_rgb by amount (0–1).
mix_with <- function(hex, target_rgb, amount) {
  rgb <- hex_to_rgb(hex)
  r <- round(rgb$r + (target_rgb$r - rgb$r) * amount)
  g <- round(rgb$g + (target_rgb$g - rgb$g) * amount)
  b <- round(rgb$b + (target_rgb$b - rgb$b) * amount)
  sprintf("#%02X%02X%02X", r, g, b)
}

# Lighten hex color by mixing toward white.
lighten <- function(hex, amount) mix_with(hex, list(r = 255, g = 255, b = 255), amount)

# Darken hex color by mixing toward black.
darken <- function(hex, amount) mix_with(hex, list(r = 0, g = 0, b = 0), amount)

# Resolve a color name string or integer index against a named palette.
# Returns an integer index into palette, or stops with an informative error.
resolve_n <- function(n, palette) {
  if (is.character(n) && length(n) == 1 && !n %in% names(.gradient_presets)) {
    idx <- match(n, names(palette))
    if (is.na(idx)) {
      stop(
        "Unknown color name '", n, "'. ",
        "Valid names: ", paste(names(palette), collapse = ", "), "."
      )
    }
    return(idx)
  }
  n
}


# ── peripal ───────────────────────────────────────────────────────────────────

#' Perisphere color palette
#'
#' Core function returning a character vector of hex color codes. Supports
#' three operational modes controlled by the `gradient` argument:
#'
#' * **Discrete** (`gradient = FALSE`): samples `n` colors from the default
#'   (or custom) palette using a midpoint-outward priority strategy so that
#'   the Perisphere brand colors (teal, light blue, dark blue) appear first
#'   for small `n`.
#' * **Monochromatic ramp** (`gradient = TRUE`): returns a three-stop
#'   `c(light, base, dark)` vector anchored on a single palette color.
#' * **Named preset** (`gradient = "<name>"`): returns the hex stops of a
#'   built-in two- or three-stop gradient preset.
#'
#' @param n For the discrete path: number of colors to return, or a color
#'   name (e.g. `"teal"`) to return a single hex code. For
#'   `gradient = TRUE`: an integer index (1–7) or color name selecting the
#'   anchor color from the default palette (or `palette` if supplied).
#'   For named gradient presets `n` is ignored and may be omitted.
#'
#'   Default palette positions and names:
#'   \tabular{rll}{
#'     1 \tab firebrick  \tab `#B22222` \cr
#'     2 \tab darkorange \tab `#E07B00` \cr
#'     3 \tab yellow     \tab `#F5D67A` \cr
#'     4 \tab teal       \tab `#37BEB3` (Perisphere logo) \cr
#'     5 \tab lightblue  \tab `#00CEFF` (Perisphere logo) \cr
#'     6 \tab darkblue   \tab `#006FBE` (Perisphere logo) \cr
#'     7 \tab purple     \tab `#912583` \cr
#'   }
#'
#' @param palette Optional named character vector of hex codes to replace the
#'   default palette. Affects the discrete and monochromatic gradient paths.
#'   Named gradient presets are unaffected.
#'
#' @param gradient Controls which color path is used:
#'   * `FALSE` (default): discrete palette.
#'   * `TRUE`: monochromatic three-stop ramp anchored on `default_colors[[n]]`
#'     (or `palette[[1]]` when `palette` is supplied). Returns
#'     `c(light, base, dark)`.
#'   * A preset name string: returns the hex stops of a named gradient.
#'     Available presets:
#'     \tabular{ll}{
#'       **2-stop** \tab \cr
#'       `"brand_cool"`      \tab teal → dark blue \cr
#'       `"teal_purple"`     \tab teal → purple \cr
#'       `"yellow_darkblue"` \tab yellow → dark blue \cr
#'       `"yellow_purple"`   \tab yellow → purple \cr
#'       **3-stop** \tab \cr
#'       `"brand_diverging"` \tab teal → yellow → purple \cr
#'       `"warm_cool"`       \tab firebrick → yellow → dark blue \cr
#'       `"cool_sequential"` \tab yellow → light blue → dark blue \cr
#'       `"brand_full"`      \tab teal → light blue → dark blue \cr
#'     }
#'
#' @param gradient_light Amount (0–1) to lighten the anchor color for the low
#'   stop of a monochromatic ramp. Higher values produce a lighter tint.
#'   Default `0.70`.
#'
#' @param gradient_dark Amount (0–1) to darken the anchor color for the high
#'   stop of a monochromatic ramp. Higher values produce a darker shade.
#'   Default `0.30`.
#'
#' @return A character vector of hex color codes.
#'   * `gradient = FALSE`: length `n`.
#'   * `gradient = TRUE`: length 3 — `c(light, base, dark)`.
#'   * Named preset: length 2 or 3 depending on the preset.
#'
#' @export
#'
#' @examples
#' # Discrete colors
#' peripal(3)
#' peripal("teal")            # single brand color: "#37BEB3"
#'
#' # Monochromatic ramp anchored on teal (position 4)
#' peripal(4, gradient = TRUE)
#' peripal("darkblue", gradient = TRUE)
#'
#' # Named gradient presets
#' peripal(gradient = "brand_cool")      # 2-stop: c("#37BEB3", "#006FBE")
#' peripal(gradient = "warm_cool")       # 3-stop: c("#B22222", "#F5D67A", "#006FBE")
#'
#' # Expand a preset to 100 interpolated colors
#' colorRampPalette(peripal(gradient = "brand_diverging"))(100)
peripal <- function(n,
                    palette        = NULL,
                    gradient       = FALSE,
                    gradient_light = 0.70,
                    gradient_dark  = 0.30) {
  # ── Gradient path ────────────────────────────────────────────────────────
  if (!isFALSE(gradient)) {
    # Named preset — return stops directly
    if (is.character(gradient) && gradient != "TRUE") {
      if (!gradient %in% names(.gradient_presets)) {
        stop(
          "Unknown gradient preset '", gradient, "'. ",
          "Valid options: ",
          paste(names(.gradient_presets), collapse = ", "), "."
        )
      }
      return(.gradient_presets[[gradient]])
    }

    # gradient = TRUE — monochromatic 3-stop ramp
    pal_ref <- if (is.null(palette)) .default_colors else palette
    n <- resolve_n(n, pal_ref)

    n_pal <- length(pal_ref)
    if (!is.numeric(n) || n < 1 || n > n_pal) {
      stop(
        "For gradient = TRUE, n must be between 1 and ", n_pal,
        " to index into ",
        if (is.null(palette)) "the default palette" else "palette", "."
      )
    }
    anchor <- unname(pal_ref[[n]])
    return(c(lighten(anchor, gradient_light), anchor, darken(anchor, gradient_dark)))
  }

  # ── Discrete path ────────────────────────────────────────────────────────
  if (is.null(palette)) palette <- .default_colors

  # Name-based single color selection
  if (is.character(n)) {
    n <- resolve_n(n, palette)
    return(unname(palette[[n]]))
  }

  n_pal <- length(palette)

  if (n > n_pal)  return(unname(colorRampPalette(palette)(n)))
  if (n == n_pal) return(unname(palette))

  # Midpoint-outward sampling: prioritise central brand colors for small n
  mid      <- ceiling(n_pal / 2)
  core_idx <- mid:(n_pal - 1)
  n_core   <- length(core_idx)
  n_odd    <- ceiling(n_core / 2)

  if (n <= n_odd) {
    idx <- core_idx[seq(1, n_core, by = 2)][seq_len(n)]
  } else if (n < n_core) {
    n_drop <- n_core - n
    drop   <- seq(2, n_core, by = 2)[seq_len(n_drop)]
    idx    <- core_idx[-drop]
  } else if (n == n_core) {
    idx <- core_idx
  } else if (n == n_core + 1) {
    idx <- c(core_idx, n_pal)
  } else {
    n_left   <- n - n_core - 1
    left_idx <- seq(mid - 1, by = -1, length.out = n_left)
    idx      <- sort(c(left_idx, core_idx, n_pal))
  }

  unname(palette[idx])
}


# ── scale_fill_peripal ────────────────────────────────────────────────────────

#' ggplot2 fill scale using the Perisphere palette
#'
#' A drop-in ggplot2 fill scale powered by [peripal()]. Dispatches to
#' [ggplot2::scale_fill_manual()] for discrete variables,
#' [ggplot2::scale_fill_gradient()] for two-stop gradients, and
#' [ggplot2::scale_fill_gradient2()] for three-stop gradients.
#'
#' @inheritParams peripal
#' @param n For discrete scales: the number of colors to use, or a color name
#'   to anchor a monochromatic gradient. When `gradient = FALSE` and `n` is
#'   omitted, the number of colors is inferred automatically from the levels of
#'   the mapped variable. For `gradient = TRUE`, `n` selects the anchor color
#'   and is required.
#' @param midpoint Numeric midpoint for [ggplot2::scale_fill_gradient2()].
#'   Required when using a three-stop gradient (`gradient = TRUE` or a
#'   three-stop preset). Set to a meaningful center value in your data,
#'   e.g. `midpoint = median(df$variable)`.
#' @param direction `1` (default) for the palette as defined, `-1` to
#'   reverse it.
#' @param ... Additional arguments passed to the underlying ggplot2 scale
#'   function (e.g. `name`, `labels`, `breaks`, `limits`, `na.value`).
#'
#' @return A ggplot2 `Scale` object.
#'
#' @export
#'
#' @examples
#' library(ggplot2)
#'
#' # Discrete fill — n inferred automatically from the mapped variable
#' ggplot(mpg, aes(x = drv, fill = drv)) +
#'   geom_bar() +
#'   scale_fill_peripal()
#'
#' # Discrete fill — n supplied explicitly
#' ggplot(mpg, aes(x = drv, fill = drv)) +
#'   geom_bar() +
#'   scale_fill_peripal(3)
#'
#' # Continuous fill — 2-stop gradient
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_tile() +
#'   scale_fill_peripal(gradient = "brand_cool")
#'
#' # Continuous fill — 3-stop diverging gradient
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_tile() +
#'   scale_fill_peripal(
#'     gradient  = "warm_cool",
#'     midpoint  = median(faithfuld$density)
#'   )
scale_fill_peripal <- function(n              = NULL,
                               gradient       = FALSE,
                               midpoint       = NULL,
                               palette        = NULL,
                               gradient_light = 0.70,
                               gradient_dark  = 0.30,
                               direction      = 1,
                               ...) {
  if (!direction %in% c(1, -1)) stop("direction must be 1 or -1.")

  if (isFALSE(gradient)) {
    if (is.null(n)) {
      pal_fn <- function(n_levels) {
        pal <- peripal(n_levels, palette = palette, gradient = FALSE)
        if (direction == -1) rev(pal) else pal
      }
      return(ggplot2::discrete_scale(aesthetics = "fill", palette = pal_fn, ...))
    }
    pal <- peripal(n, palette = palette, gradient = FALSE)
    if (direction == -1) pal <- rev(pal)
    return(ggplot2::scale_fill_manual(values = pal, ...))
  }

  pal <- peripal(
    n,
    palette        = palette,
    gradient       = gradient,
    gradient_light = gradient_light,
    gradient_dark  = gradient_dark
  )
  if (direction == -1) pal <- rev(pal)

  if (length(pal) == 2) {
    ggplot2::scale_fill_gradient(low = pal[1], high = pal[2], ...)
  } else {
    if (is.null(midpoint)) {
      stop(
        "midpoint must be set for 3-stop gradients. ",
        "Set midpoint to a meaningful value in your data, e.g. ",
        "midpoint = median(df$variable)."
      )
    }
    ggplot2::scale_fill_gradient2(
      low      = pal[1],
      mid      = pal[2],
      high     = pal[3],
      midpoint = midpoint,
      ...
    )
  }
}


# ── scale_color_peripal ───────────────────────────────────────────────────────

#' ggplot2 color scale using the Perisphere palette
#'
#' A drop-in ggplot2 color/line scale powered by [peripal()]. Dispatches to
#' [ggplot2::scale_color_manual()] for discrete variables,
#' [ggplot2::scale_color_gradient()] for two-stop gradients, and
#' [ggplot2::scale_color_gradient2()] for three-stop gradients.
#'
#' @inheritParams scale_fill_peripal
#'
#' @return A ggplot2 `Scale` object.
#'
#' @export
#'
#' @examples
#' library(ggplot2)
#'
#' # Discrete color — n inferred automatically from the mapped variable
#' ggplot(mpg, aes(x = displ, y = hwy, color = drv)) +
#'   geom_point() +
#'   scale_color_peripal()
#'
#' # Discrete color — n supplied explicitly
#' ggplot(mpg, aes(x = displ, y = hwy, color = drv)) +
#'   geom_point() +
#'   scale_color_peripal(3)
#'
#' # Continuous color — 2-stop gradient
#' ggplot(faithfuld, aes(waiting, eruptions, color = density)) +
#'   geom_point() +
#'   scale_color_peripal(gradient = "teal_purple")
scale_color_peripal <- function(n              = NULL,
                                gradient       = FALSE,
                                midpoint       = NULL,
                                palette        = NULL,
                                gradient_light = 0.70,
                                gradient_dark  = 0.30,
                                direction      = 1,
                                ...) {
  if (!direction %in% c(1, -1)) stop("direction must be 1 or -1.")

  if (isFALSE(gradient)) {
    if (is.null(n)) {
      pal_fn <- function(n_levels) {
        pal <- peripal(n_levels, palette = palette, gradient = FALSE)
        if (direction == -1) rev(pal) else pal
      }
      return(ggplot2::discrete_scale(aesthetics = "colour", palette = pal_fn, ...))
    }
    pal <- peripal(n, palette = palette, gradient = FALSE)
    if (direction == -1) pal <- rev(pal)
    return(ggplot2::scale_color_manual(values = pal, ...))
  }

  pal <- peripal(
    n,
    palette        = palette,
    gradient       = gradient,
    gradient_light = gradient_light,
    gradient_dark  = gradient_dark
  )
  if (direction == -1) pal <- rev(pal)

  if (length(pal) == 2) {
    ggplot2::scale_color_gradient(low = pal[1], high = pal[2], ...)
  } else {
    if (is.null(midpoint)) {
      stop(
        "midpoint must be set for 3-stop gradients. ",
        "Set midpoint to a meaningful value in your data, e.g. ",
        "midpoint = median(df$variable)."
      )
    }
    ggplot2::scale_color_gradient2(
      low      = pal[1],
      mid      = pal[2],
      high     = pal[3],
      midpoint = midpoint,
      ...
    )
  }
}
