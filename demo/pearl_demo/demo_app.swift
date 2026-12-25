import pearl
import SwiftUI

@main
struct DemoApp: App {
  var body: some Scene {
    WindowGroup { DemoPages() }
  }
}

/// The two pages of the demo. Each page has its own film.
private struct DemoPages: View {
  /// Nil follows the system.
  @State private var scheme: ColorScheme?

  var body: some View {
    TabView {
      Tab("Bath", systemImage: "bathtub") { BathPage(scheme: $scheme) }
      Tab("Parts", systemImage: "square.grid.2x2") { PartsPage() }
    }
    .tint(.pearl(.TEAL_INK))
    .preferredColorScheme(scheme)
  }
}
