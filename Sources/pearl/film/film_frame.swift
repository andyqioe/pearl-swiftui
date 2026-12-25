import CoreGraphics

/// All that one picture of the film shows, without its time.
struct FilmLook {
  /// The middle of the light, in points of the view.
  let light: CGPoint
  let tune: FilmTune
  let theme: FilmTheme
  let size: CGSize
}

/// What the GPU gets for one picture. The layout is the same as FilmFrame in film.metal.
struct FilmFrame {
  let size: SIMD2<Float>
  let burst: SIMD2<Float>
  /// Points in one unit of the pattern.
  let unit: Float
  let time_s: Float
  let warmth: Float
  let bubbles: Float
  let calm: Float
  let limit: Float
  let glare: Float
  let is_night: Float
  let colors: FilmColors

  init(_ look: FilmLook, time_s: Double) {
    size = SIMD2(Float(look.size.width), Float(look.size.height))
    burst = SIMD2(Float(look.light.x), Float(look.light.y))
    unit = _measure_unit(size)
    self.time_s = Float(time_s)
    warmth = Float(look.tune.warmth)
    bubbles = Float(look.tune.bubbles)
    calm = Float(look.tune.calm)
    limit = look.theme.limit
    glare = look.theme.glare
    is_night = look.theme.is_night ? 1 : 0
    colors = look.theme.colors
  }
}

/// The pattern grows with the view, but it does not get too small or too large.
private func _measure_unit(_ size: SIMD2<Float>) -> Float {
  let side = (size.x * size.y).squareRoot() * 1.05
  return min(1150, max(430, side))
}
