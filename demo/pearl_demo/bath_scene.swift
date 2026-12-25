/// A bath that a person can choose. It sets all controls and the film.
enum BathScene: CaseIterable {
  case DUSK
  case DEEP
  case CLEAR

  /// Limits of the water, in °C.
  static let HEATS = 34.0...42.0

  struct Preset {
    let label: String
    /// In °C.
    let heat: Double
    /// Bubbles in the bath, 0 to 1.
    let foam: Double
    /// See `FilmTune.calm`.
    let calm: Double
  }

  var preset: Preset {
    switch self {
    case .DUSK: Preset(label: "Dusk", heat: 38, foam: 0.55, calm: 0)
    case .DEEP: Preset(label: "Deep", heat: 35.5, foam: 0.2, calm: 0.35)
    case .CLEAR: Preset(label: "Clear", heat: 36.5, foam: 0.05, calm: 0.75)
    }
  }
}
