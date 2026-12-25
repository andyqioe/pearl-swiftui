import pearl
import SwiftUI

/// All parts of the kit. The first card changes the film of this page.
struct PartsPage: View {
  @State private var tune = FilmTune()
  @State private var toast: Toast?

  var body: some View {
    Film(tune) {
      ScrollView { groups }
    }
    .pearl_toast($toast)
  }

  private var groups: some View {
    VStack(alignment: .leading, spacing: 28) {
      Text("Parts").font(.pearl(.TITLE)).accessibilityAddTraits(.isHeader)
      PartGroup("Film") { FilmCard(tune: $tune) }
      PartGroup("Actions") { ActionRow(toast: $toast) }
      PartGroup("Status") { ChipRow() }
      PartGroup("Controls") { ControlCard() }
      PartGroup("Type") { TypeCard() }
      PartGroup("Color") { ColorCard() }
    }
    .padding(16)
  }
}

private struct PartGroup<Content: View>: View {
  let title: LocalizedStringKey
  let content: Content

  init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
    self.title = title
    self.content = content()
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(title).font(.pearl(.HEADING)).accessibilityAddTraits(.isHeader)
      content
    }
  }
}

private struct FilmCard: View {
  @Binding var tune: FilmTune

  var body: some View {
    VStack(spacing: 18) {
      ShareField("Warmth", share: $tune.warmth)
      ShareField("Bubbles", share: $tune.bubbles)
      ShareField("Calm", share: $tune.calm)
      ShareField("Flow", share: $tune.flow)
    }
    .pearl_card()
  }
}

/// A slider for a value from 0 to 1.
private struct ShareField: View {
  let name: LocalizedStringKey
  @Binding var share: Double

  init(_ name: LocalizedStringKey, share: Binding<Double>) {
    self.name = name
    _share = share
  }

  var body: some View {
    Field(name, value: share.formatted(.number.precision(.fractionLength(2)))) {
      Slider(value: $share, in: 0...1, step: 0.05)
    }
  }
}

private struct ActionRow: View {
  @Binding var toast: Toast?

  var body: some View {
    HStack(spacing: 12) {
      Button("Start soak", systemImage: "play") { toast = Toast("The water runs.", icon: "drop") }
        .buttonStyle(.pearl_gold)
      Button("Change") { toast = Toast("Nothing changed. This is a demo.") }
        .buttonStyle(.glass)
      Button("Add a scene", systemImage: "plus") { toast = Toast("Scene added.", icon: "checkmark.circle", tone: .SUCCESS) }
        .buttonStyle(.glass)
        .labelStyle(.iconOnly)
    }
    .controlSize(.large)
  }
}

private struct ChipRow: View {
  var body: some View {
    HStack(spacing: 8) {
      Label("Empty", systemImage: "info.circle").labelStyle(.pearl_chip(.INFO))
      Label("Filling", systemImage: "timer").labelStyle(.pearl_chip(.WARNING))
      Label("Full", systemImage: "checkmark.circle").labelStyle(.pearl_chip(.SUCCESS))
    }
  }
}

/// Controls of the system. They get their color from the film.
private struct ControlCard: View {
  @State private var has_jets = true
  @State private var minutes = 40
  @State private var scent = "Lotus"

  var body: some View {
    VStack(spacing: 18) {
      Toggle("Jets", isOn: $has_jets)
      Stepper("\(minutes) minutes", value: $minutes, in: 5...90, step: 5)
      LabeledContent("Scent") {
        Picker("Scent", selection: $scent) {
          ForEach(["Lotus", "Cedar", "Salt"], id: \.self) { Text($0) }
        }
      }
      ProgressView("Water", value: 0.6)
    }
    .font(.pearl(.LABEL))
    .pearl_card()
  }
}

private struct TypeCard: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("38 °C").font(.pearl(.DISPLAY))
      Text("Evening bath").font(.pearl(.TITLE))
      Text("Slow Sunday").font(.pearl(.HEADING))
      Text("The tub fills in nine minutes.").font(.pearl(.BODY))
      Text("Start soak").font(.pearl(.LABEL))
      Text("Warm water, few bubbles and soft light.").font(.pearl(.NOTE)).foregroundStyle(.pearl(.SOFT_INK))
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .pearl_card()
  }
}

private struct ColorCard: View {
  private let columns = [GridItem(.adaptive(minimum: 84), alignment: .top)]

  var body: some View {
    LazyVGrid(columns: columns, spacing: 16) {
      ForEach(PearlColor.allCases, id: \.self) { name in Swatch(name: name) }
    }
    .pearl_card()
  }
}

private struct Swatch: View {
  let name: PearlColor

  var body: some View {
    VStack(spacing: 6) {
      Circle().fill(.pearl(name)).strokeBorder(.pearl(.INK).opacity(0.15)).frame(width: 44, height: 44)
      Text(String(describing: name)).font(.pearl(.NOTE))
    }
    .accessibilityElement(children: .combine)
  }
}
