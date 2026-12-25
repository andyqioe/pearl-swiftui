import SwiftUI

/// The main action of a page: gold glass, with the light of the film behind it.
public struct GoldButtonStyle: PrimitiveButtonStyle {
  public func makeBody(configuration: Configuration) -> some View {
    Button(role: configuration.role, action: configuration.trigger) {
      configuration.label
        .font(.pearl(.LABEL))
        .foregroundStyle(.pearl(.ON_GOLD))
    }
    .buttonStyle(.glassProminent)
    .tint(.pearl(.GOLD))
    .mark_light()
  }
}

extension PrimitiveButtonStyle where Self == GoldButtonStyle {
  /// Use it one time on a page. For the other actions use `.glass`.
  public static var pearl_gold: GoldButtonStyle { GoldButtonStyle() }
}
