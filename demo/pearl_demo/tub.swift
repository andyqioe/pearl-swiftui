/// The water of the tub, and the tap that fills it.
struct Tub {
  enum Phase {
    case EMPTY
    case FILLING
    case FULL
  }

  static let ROOM_LITERS = 180

  private(set) var phase = Phase.EMPTY
  private(set) var liters = 0

  /// The main button: it starts the water, stops it, or drains the tub.
  mutating func turn_tap() {
    phase = phase == .EMPTY ? .FILLING : .EMPTY
    liters = 0
  }

  mutating func add_water() {
    guard phase == .FILLING else { return }
    liters = min(Self.ROOM_LITERS, liters + 3)
    if liters == Self.ROOM_LITERS { phase = .FULL }
  }
}
