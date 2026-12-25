import SwiftUI

/// The colors of Pearl. Each one has a value for day and a value for night.
public enum PearlColor: CaseIterable, Sendable {
  /// Text and icons on glass, and text on the bare film.
  case INK
  /// Second lines and notes on glass. Do not use it on the bare film.
  case SOFT_INK
  /// The one main action of a page. The light of the film sits behind it.
  case GOLD
  /// Text and icons on gold.
  case ON_GOLD
  /// Shapes: the filled part of a slider, a switch that is on, and progress.
  case TEAL
  /// Words and icons: links and the selected tab.
  case TEAL_INK
  /// Icon of a neutral message.
  case INFO
  /// Icon of a good result.
  case SUCCESS
  /// Icon of a message that needs a look.
  case WARNING
  /// Icon of a fault.
  case DANGER
  /// Tint of clear glass, and the color that the film mixes in where ink needs more contrast.
  case VEIL
}

extension PearlColor {
  /// The color as hex numbers, such as 0x0c1c21.
  var hex: (day: UInt32, night: UInt32) {
    switch self {
    case .INK: (0x0c1c21, 0xf5f1ea)
    case .SOFT_INK: (0x2c3e44, 0xc3cccd)
    case .GOLD: (0xf6cf98, 0xf3c98f)
    case .ON_GOLD: (0x2a1408, 0x2a1408)
    case .TEAL: (0x0d6275, 0x1e8ea3)
    case .TEAL_INK: (0x0a4553, 0x93d5e1)
    case .INFO: (0x1a548f, 0xa5d0ff)
    case .SUCCESS: (0x14603f, 0x93e5ba)
    case .WARNING: (0x7d4300, 0xffd27d)
    case .DANGER: (0xa51f2f, 0xffb0a8)
    case .VEIL: (0xf6f2ec, 0x0c1a1f)
    }
  }
}

extension ShapeStyle where Self == Color {
  /// A color of Pearl. It follows day and night, and the contrast setting of the person.
  public static func pearl(_ name: PearlColor) -> Color {
    Color(uiColor: UIColor { traits in
      let has_contrast = traits.accessibilityContrast == .high
      let is_faint = name == .SOFT_INK && has_contrast
      let hex = is_faint ? PearlColor.INK.hex : name.hex
      return _make_color(traits.userInterfaceStyle == .dark ? hex.night : hex.day)
    })
  }
}

private func _make_color(_ hex: UInt32) -> UIColor {
  let color = split_hex(hex)
  return UIColor(red: CGFloat(color.x), green: CGFloat(color.y), blue: CGFloat(color.z), alpha: 1)
}

/// The sRGB channels of a hex color, 0 to 1.
func split_hex(_ hex: UInt32) -> SIMD3<Float> {
  SIMD3(Float(hex >> 16 & 0xff), Float(hex >> 8 & 0xff), Float(hex & 0xff)) / 255
}

/// The linear sRGB channels of a hex color.
func decode_hex(_ hex: UInt32) -> SIMD3<Float> {
  let color = split_hex(hex)
  return SIMD3(_decode_channel(color.x), _decode_channel(color.y), _decode_channel(color.z))
}

private func _decode_channel(_ channel: Float) -> Float {
  channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
}
