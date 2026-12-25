import pearl
import SwiftUI

/// The demo page: a bath whose controls change the film behind them.
struct BathPage: View {
  @Binding var scheme: ColorScheme?

  @State private var scene = BathScene.DUSK
  @State private var heat = BathScene.DUSK.preset.heat
  @State private var foam = BathScene.DUSK.preset.foam
  @State private var has_jets = true
  @State private var tub = Tub()
  @State private var toast: Toast?

  var body: some View {
    Film(tune) {
      ViewThatFits(in: .vertical) {
        page
        ScrollView { page }
      }
    }
    .onChange(of: scene) { _pick_scene() }
    .onChange(of: tub.phase) { _tell_phase() }
    .task(id: tub.phase) { await _fill_tub() }
    .sensoryFeedback(.selection, trigger: scene)
    .sensoryFeedback(.success, trigger: tub.phase) { _, phase in phase == .FULL }
  }

  private var page: some View {
    VStack(alignment: .leading, spacing: 16) {
      BathHead(heat: heat, phase: tub.phase, scheme: $scheme)
      Color.clear.frame(minHeight: 24).pearl_toast($toast)
      BathCard(scene: $scene, heat: $heat, foam: $foam, has_jets: $has_jets, liters: tub.liters)
      TapButton(phase: tub.phase) { tub.turn_tap() }
    }
    .padding(16)
  }

  /// Hot water gives more light, and the jets move the film.
  private var tune: FilmTune {
    let range = BathScene.HEATS
    let share = (heat - range.lowerBound) / (range.upperBound - range.lowerBound)
    return FilmTune(warmth: 0.15 + 0.75 * share, bubbles: foam, calm: scene.preset.calm, flow: has_jets ? 1 : 0.35)
  }

  private func _pick_scene() {
    withAnimation(.smooth) {
      heat = scene.preset.heat
      foam = scene.preset.foam
    }
  }

  private func _tell_phase() {
    guard tub.phase == .FULL else { return }
    toast = Toast("The tub is full. The water has \(write_heat(heat)).", icon: "checkmark.circle", tone: .SUCCESS)
  }

  private func _fill_tub() async {
    while tub.phase == .FILLING {
      try? await Task.sleep(for: .milliseconds(120))
      guard !Task.isCancelled else { return }
      withAnimation(.linear(duration: 0.12)) { tub.add_water() }
    }
  }
}

/// The heat in words, such as "35.5 °C".
func write_heat(_ heat: Double) -> String {
  "\(heat.formatted(.number.precision(.fractionLength(0...1)))) °C"
}
