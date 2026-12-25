import SwiftUI

/// The name of one control, and its value in words, such as "38 °C". VoiceOver reads both with the control.
public struct Field<Control: View>: View {
  private let name: LocalizedStringKey
  private let value: String?
  private let control: Control

  public init(_ name: LocalizedStringKey, value: String? = nil, @ViewBuilder control: () -> Control) {
    self.name = name
    self.value = value
    self.control = control()
  }

  public var body: some View {
    VStack(spacing: 6) {
      HStack {
        Text(name).font(.pearl(.LABEL))
        Spacer()
        Text(value ?? "").foregroundStyle(.pearl(.SOFT_INK))
      }
      .accessibilityHidden(true)
      control
        .accessibilityLabel(name)
        .accessibilityValue(value ?? "", isEnabled: value != nil)
    }
  }
}
