import SwiftUI

/// Settings of the film. Each value is 0 to 1.
@Animatable
public struct FilmTune: Equatable, Sendable {
  /// Size and strength of the warm light.
  public var warmth: Double
  /// Quantity of gold bubbles.
  public var bubbles: Double
  /// 0 is the full picture. 1 is quiet, for pages with much work.
  public var calm: Double
  /// Speed of the swirls. 0 stops the film.
  public var flow: Double

  public init(warmth: Double = 0.5, bubbles: Double = 0.5, calm: Double = 0, flow: Double = 1) {
    self.warmth = warmth
    self.bubbles = bubbles
    self.calm = calm
    self.flow = flow
  }
}

/// The ground of a page: a film of soap water that swirls all the time. Put the content of the page in it.
///
/// The warm light goes behind the button with the style `.pearl_gold`.
/// New settings do not jump. The film moves to them with a spring.
public struct Film<Content: View>: View {
  private let tune: FilmTune
  private let content: Content

  public init(_ tune: FilmTune = FilmTune(), @ViewBuilder content: () -> Content) {
    self.tune = tune
    self.content = content()
  }

  public var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .font(.pearl(.BODY))
      .foregroundStyle(.pearl(.INK))
      .tint(.pearl(.TEAL))
      .backgroundPreferenceValue(LightSpots.self) { spots in _place_ground(spots) }
  }

  /// The film goes behind the full screen, also below the bars.
  private func _place_ground(_ spots: [Anchor<CGPoint>]) -> some View {
    GeometryReader { place in
      FilmGround(light: find_light(spots.map { place[$0] }, in: place.size), tune: tune, size: place.size)
    }
    .ignoresSafeArea()
  }
}

/// The film behind a page. It follows the settings of the person: day or night, contrast and motion.
private struct FilmGround: View {
  let light: CGPoint
  let tune: FilmTune
  let size: CGSize

  @State private var programs: FilmPrograms?
  @Environment(\.accessibilityReduceMotion) private var has_less_motion
  @Environment(\.colorScheme) private var scheme
  @Environment(\.colorSchemeContrast) private var contrast

  var body: some View {
    ZStack {
      theme.ground
      if let programs { _show_film(programs) }
    }
    .accessibilityHidden(true)
    .allowsHitTesting(false)
    .task { await _load_programs() }
  }

  private var theme: FilmTheme {
    FilmTheme(scheme: scheme, contrast: contrast)
  }

  private func _show_film(_ programs: FilmPrograms) -> some View {
    let is_resting = has_less_motion || tune.flow == 0
    return FilmPicture(light: light, tune: tune, theme: theme, size: size, is_resting: is_resting, programs: programs)
      .animation(has_less_motion ? nil : _TIDE, value: light)
      .animation(has_less_motion ? nil : _DRIFT, value: tune)
      .transition(.opacity)
  }

  private func _load_programs() async {
    let loaded = await FilmPrograms.shared.value
    withAnimation(.easeIn(duration: 0.3)) { programs = loaded }
  }
}

/// Slow change of the film.
private let _DRIFT = Animation.spring(duration: 1.34, bounce: 0)
/// Travel of the light from one action to the next. It moves the full picture, so it is very slow.
private let _TIDE = Animation.spring(duration: 2.37, bounce: 0)

/// SwiftUI moves the light and the settings with springs. Each step of a spring gives a new picture.
private struct FilmPicture: View, Animatable {
  var light: CGPoint
  var tune: FilmTune
  let theme: FilmTheme
  let size: CGSize
  let is_resting: Bool
  let programs: FilmPrograms

  nonisolated var animatableData: AnimatablePair<CGPoint.AnimatableData, FilmTune.AnimatableData> {
    get { AnimatablePair(light.animatableData, tune.animatableData) }
    set { (light.animatableData, tune.animatableData) = (newValue.first, newValue.second) }
  }

  var body: some View {
    FilmCanvas(programs: programs, look: FilmLook(light: light, tune: tune, theme: theme, size: size), is_resting: is_resting)
  }
}
