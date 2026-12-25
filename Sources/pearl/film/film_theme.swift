import SwiftUI

/// The colors of the film in linear sRGB. film.metal has them in the same order.
struct FilmColors: Equatable, Sendable {
  /// The cool sheets far from the light.
  let teal: SIMD3<Float>
  /// The grey sheets near the light.
  let mauve: SIMD3<Float>
  /// The pale sheets, and the pastel share of each rainbow.
  let pearl: SIMD3<Float>
  /// The sheets that the light warms.
  let peach: SIMD3<Float>
  /// The burst, the lines of light and the bubbles.
  let gold: SIMD3<Float>
  /// The outer part of the burst.
  let ember: SIMD3<Float>
  /// See `PearlColor.VEIL`.
  let veil: SIMD3<Float>
  /// Brightness of the rainbows.
  let shade: SIMD3<Float>
  /// Brightness of the burst and the lines of light.
  let lamp: SIMD3<Float>

  static let DAY = FilmColors(
    teal: decode_hex(0x7a9097), mauve: decode_hex(0x8d868b), pearl: decode_hex(0xd3c0ae),
    peach: decode_hex(0xedc19c), gold: decode_hex(0xf8dcae), ember: decode_hex(0xe9a27a),
    veil: decode_hex(PearlColor.VEIL.hex.day), shade: decode_hex(0xffffff), lamp: decode_hex(0xffffff))

  static let NIGHT = FilmColors(
    teal: decode_hex(0x103540), mauve: decode_hex(0x1f2230), pearl: decode_hex(0x343846),
    peach: decode_hex(0x4a3c4a), gold: decode_hex(0xf3c98f), ember: decode_hex(0xd98a5e),
    veil: decode_hex(PearlColor.VEIL.hex.night), shade: decode_hex(0x9e9e9e), lamp: decode_hex(0xe7e7e7))
}

/// The film by day or by night, and how much light it can have below ink.
struct FilmTheme: Equatable, Sendable {
  let is_night: Bool
  let colors: FilmColors
  /// Luminance that the film reaches by day, and does not pass by night. So ink stays legible on it.
  let limit: Float
  /// Luminance above the limit that the light can have by night.
  let glare: Float

  init(scheme: ColorScheme, contrast: ColorSchemeContrast) {
    let has_contrast = contrast == .increased
    is_night = scheme == .dark
    colors = is_night ? .NIGHT : .DAY
    limit = is_night ? _find_ceiling(has_contrast ? 10 : 4.5) : _find_floor(has_contrast ? 10 : 4.5)
    glare = has_contrast ? 0 : 4
  }

  /// The plain ground before the first picture, and on a device without Metal.
  var ground: Color {
    Color(.sRGBLinear, red: Double(colors.teal.x), green: Double(colors.teal.y), blue: Double(colors.teal.z))
  }
}

/// The limits stay a little beyond the contrast target, because the screen has 8 bits for each channel.
private let _LIMIT_ROOM: Float = 1.04

/// The least luminance that gives dark ink this contrast (WCAG 2).
private func _find_floor(_ contrast: Float) -> Float {
  contrast * _LIMIT_ROOM * (measure_luma(PearlColor.INK.hex.day) + 0.05) - 0.05
}

/// The most luminance that gives light ink this contrast (WCAG 2).
private func _find_ceiling(_ contrast: Float) -> Float {
  (measure_luma(PearlColor.INK.hex.night) + 0.05) / (contrast * _LIMIT_ROOM) - 0.05
}

/// The luminance of a hex color, 0 to 1.
func measure_luma(_ hex: UInt32) -> Float {
  (decode_hex(hex) * SIMD3(0.2126, 0.7152, 0.0722)).sum()
}
