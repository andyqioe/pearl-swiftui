import pearl
import SwiftUI

/// The title, the heat in large numbers, and the status of the tub. They stand on the bare film.
struct BathHead: View {
  let heat: Double
  let phase: Tub.Phase
  @Binding var scheme: ColorScheme?

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Text("Evening bath").font(.pearl(.TITLE)).accessibilityAddTraits(.isHeader)
        Spacer()
        ThemeButton(scheme: $scheme)
      }
      Text(write_heat(heat))
        .font(.pearl(.DISPLAY))
        .contentTransition(.numericText(value: heat))
        .accessibilityLabel("Water heat \(write_heat(heat))")
      Label(phase.look.label, systemImage: phase.look.icon)
        .labelStyle(.pearl_chip(phase.look.tone))
    }
  }
}

/// The controls of the bath on one card of glass.
struct BathCard: View {
  @Binding var scene: BathScene
  @Binding var heat: Double
  @Binding var foam: Double
  @Binding var has_jets: Bool
  let liters: Int

  var body: some View {
    VStack(spacing: 18) {
      ScenePicker(scene: $scene)
      Field("Water heat") {
        Slider(value: $heat, in: BathScene.HEATS, step: 0.5).accessibilityValue(write_heat(heat))
      }
      Field("Bubbles", value: foam.formatted(.percent.precision(.fractionLength(0)))) {
        Slider(value: $foam, in: 0...1, step: 0.01)
      }
      Toggle("Jets", isOn: $has_jets).font(.pearl(.LABEL))
      Field("Water", value: "\(liters) of \(Tub.ROOM_LITERS) L") {
        ProgressView(value: Double(liters), total: Double(Tub.ROOM_LITERS))
      }
    }
    .pearl_card()
  }
}

private struct ScenePicker: View {
  @Binding var scene: BathScene

  var body: some View {
    Picker("Scene", selection: $scene) {
      ForEach(BathScene.allCases, id: \.self) { Text($0.preset.label) }
    }
    .pickerStyle(.segmented)
  }
}

/// The one main action of the page. The light of the film sits behind it.
struct TapButton: View {
  let phase: Tub.Phase
  let turn: @MainActor () -> Void

  var body: some View {
    Button(phase.look.action, systemImage: phase.look.action_icon, action: turn)
      .buttonStyle(.pearl_gold)
      .buttonSizing(.flexible)
      .controlSize(.large)
  }
}

/// Changes between day and night.
struct ThemeButton: View {
  @Binding var scheme: ColorScheme?
  @Environment(\.colorScheme) private var shown_scheme

  var body: some View {
    let is_night = shown_scheme == .dark
    Button(is_night ? "Day" : "Night", systemImage: is_night ? "sun.max" : "moon") {
      scheme = is_night ? .light : .dark
    }
    .labelStyle(.iconOnly)
    .buttonStyle(.glass)
    .buttonBorderShape(.circle)
    .controlSize(.large)
  }
}

extension Tub.Phase {
  /// Words and icons for one phase.
  struct Look {
    let label: String
    let icon: String
    let tone: PearlColor
    let action: String
    let action_icon: String
  }

  var look: Look {
    switch self {
    case .EMPTY:
      Look(label: "Empty", icon: "info.circle", tone: .INFO, action: "Start soak", action_icon: "play")
    case .FILLING:
      Look(label: "Filling", icon: "timer", tone: .WARNING, action: "Stop the water", action_icon: "pause")
    case .FULL:
      Look(label: "Full", icon: "checkmark.circle", tone: .SUCCESS, action: "Drain the tub", action_icon: "arrow.counterclockwise")
    }
  }
}
