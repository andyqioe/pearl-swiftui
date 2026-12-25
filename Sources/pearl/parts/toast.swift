import SwiftUI

/// A short message about something that happened.
public struct Toast: Equatable, Sendable {
  let text: String
  let icon: String
  let tone: PearlColor
  /// Two equal messages, one after the other, are two toasts.
  private let id = UUID()

  /// The icon is the name of an SF Symbol.
  public init(_ text: String, icon: String = "info.circle", tone: PearlColor = .INFO) {
    self.text = text
    self.icon = icon
    self.tone = tone
  }
}

extension View {
  /// Show a message at the top of this view. It goes away after four seconds, and then the binding is nil.
  public func pearl_toast(_ toast: Binding<Toast?>) -> some View {
    modifier(ToastLayer(toast: toast))
  }
}

private struct ToastLayer: ViewModifier {
  @Binding var toast: Toast?

  func body(content: Content) -> some View {
    content
      .overlay(alignment: .top) { message }
      .animation(.smooth, value: toast)
      .task(id: toast) { await _close_later() }
  }

  @ViewBuilder private var message: some View {
    if let toast {
      Label(toast.text, systemImage: toast.icon)
        .labelStyle(.pearl_chip(toast.tone))
        .foregroundStyle(.pearl(.INK))
        .padding(.horizontal, 16)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
  }

  private func _close_later() async {
    guard let toast else { return }
    AccessibilityNotification.Announcement(toast.text).post()
    try? await Task.sleep(for: .seconds(4))
    guard !Task.isCancelled else { return }
    self.toast = nil
  }
}
