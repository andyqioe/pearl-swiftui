import SwiftUI

/// A short status: an icon and one or two words.
///
/// The tone gives its color to the icon. The words must give the same message, because some people do not see the color.
public struct ChipStyle: LabelStyle {
  let tone: PearlColor
  @Environment(\.is_on_glass) private var is_on_glass

  public func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 7) {
      configuration.icon.foregroundStyle(.pearl(tone))
      configuration.title
    }
    .font(.pearl(.LABEL))
    .padding(.horizontal, 13)
    .padding(.vertical, 8)
    .modifier(ChipGround(is_plain: is_on_glass))
  }
}

private struct ChipGround: ViewModifier {
  let is_plain: Bool

  func body(content: Content) -> some View {
    if is_plain {
      content.background(.fill.tertiary, in: .capsule)
    } else {
      content.glassEffect(.regular, in: .capsule)
    }
  }
}

extension LabelStyle where Self == ChipStyle {
  /// A chip for a status, such as `Label("Full", systemImage: "checkmark.circle").labelStyle(.pearl_chip(.SUCCESS))`.
  public static func pearl_chip(_ tone: PearlColor = .INFO) -> ChipStyle {
    ChipStyle(tone: tone)
  }
}
