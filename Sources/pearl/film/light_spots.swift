import SwiftUI

/// The places on a page that can hold the light of the film.
struct LightSpots: PreferenceKey {
  static let defaultValue: [Anchor<CGPoint>] = []

  static func reduce(value: inout [Anchor<CGPoint>], nextValue: () -> [Anchor<CGPoint>]) {
    value += nextValue()
  }
}

extension View {
  /// The film puts its light behind this view.
  func mark_light() -> some View {
    anchorPreference(key: LightSpots.self, value: .center) { [$0] }
  }
}

/// The light goes behind the action nearest to the middle of the page. A page without an action has it at a fixed place.
func find_light(_ spots: [CGPoint], in size: CGSize) -> CGPoint {
  let measure_distance = { (spot: CGPoint) in abs(spot.y - size.height / 2) }
  let nearest = spots.min { measure_distance($0) < measure_distance($1) }
  return nearest ?? CGPoint(x: size.width * 0.62, y: size.height * 0.36)
}
