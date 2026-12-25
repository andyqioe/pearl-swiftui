import SwiftUI

extension EnvironmentValues {
  /// Glass does not go on glass, so a part on a card has a plain ground.
  @Entry var is_on_glass = false
}

extension View {
  /// Put this view on a card of glass.
  public func pearl_card() -> some View {
    modifier(CardGlass())
  }
}

/// Clear glass bends the film, and does not hide it. The veil in the glass keeps ink legible.
/// A person who asks for more contrast or for less transparency gets regular glass, which hides more of the film.
private struct CardGlass: ViewModifier {
  @Environment(\.colorScheme) private var scheme
  @Environment(\.colorSchemeContrast) private var contrast
  @Environment(\.accessibilityReduceTransparency) private var is_opaque

  func body(content: Content) -> some View {
    let is_regular = is_opaque || contrast == .increased
    content
      .padding(20)
      .environment(\.is_on_glass, true)
      .glassEffect(is_regular ? .regular : .clear.tint(veil), in: .rect(cornerRadius: 28))
  }

  private var veil: Color { .pearl(.VEIL).opacity(scheme == .dark ? 0.65 : 0.35) }
}
