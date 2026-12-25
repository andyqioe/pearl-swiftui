# Pearl for SwiftUI

Pearl is a design system for iPhone. Its ground is a film of soap water that swirls all the time.
Metal draws the film, and the Liquid Glass of iOS bends its light.

<p>
  <img src="docs/film.webp" alt="The page Evening bath while the film swirls: 38 °C in large numbers, a card of clear glass with controls and a gold button, on a film of teal and peach liquid. The glass of the card bends the swirls" width="264">
  <img src="docs/bath_night.webp" alt="The same page by night, on a dark film" width="264">
  <img src="docs/bath_day.webp" alt="The same page by day, at a different moment of the film" width="264">
</p>

It needs iOS 26 and Xcode 26, or later versions. It has no dependencies.
The web version for React is in [pearl](https://github.com/andyqioe/pearl).

## Open the demo

1. Clone this repository, and open `demo/pearl_demo.xcodeproj` in Xcode.
2. Choose an iPhone simulator, and press Run.

To run it on your iPhone, choose your team in "Signing & Capabilities", and give the app your own bundle identifier.

The demo has two pages:

- **Bath** is a sample page. Its controls change the film: hot water gives more light, the bubbles show in the film, and the jets move the swirls.
- **Parts** shows all parts of the kit, and has a slider for each setting of the film.

## Design philosophy

Pearl started from a photo of warm light on a film of liquid. Each thing in the photo got one job on the screen, and nothing is there only to decorate.

1. **The film is the ground.** A page lies on one film that swirls all the time. Titles go on the bare film, and long text goes on glass.
2. **There is one light.** It sits behind the main action of the page, and only that action is gold. So the eye finds it first.
3. **Glass bends the film, and does not hide it.** You see the swirls behind a card, and its edge bends their light. Glass does not go on glass.
4. **Teal shows a value.** A switch, a slider and a progress bar are teal, because they are on or have a level.
5. **The rainbows are calculated.** They have the colors of a real film of soap water. No part adds a rainbow or a gradient of its own.
6. **Words come first.** Where ink needs more contrast, the film gives way: it gets lighter by day and darker by night. A status has words and an icon, because color alone is not clear to all people.
7. **Things move as if they have weight.** Springs move the light and the settings, so nothing jumps. With Reduce Motion the film stands still.
8. **The system does what it does well.** The glass, the controls, the tab bar and the text sizes come from iOS. Pearl adds the film, the colors, the type and five small parts.

Pearl is for calm pages with few parts: a home, a room, a trip, a player or a timer. For dense work, set `calm` to 0.7 or more.

## Palettes

There are two palettes with the same names: one for day, and one for a dark room. The [web version](https://github.com/andyqioe/pearl) has the same values.

### Interface

<p>
  <img src="docs/colors_day.webp" alt="The eleven colors of the kit by day, on a card of glass in the demo" width="400">
  <img src="docs/colors_night.webp" alt="The same eleven names by night, with their values for the night" width="400">
</p>

Write `Color.pearl(.INK)`, or `.foregroundStyle(.pearl(.INK))`. The color follows day and night by itself.

| Color | Day | Night |
| --- | --- | --- |
| `INK`<br>Text and icons on glass, and text on the bare film. | ![](docs/colors/0c1c21.svg) `#0c1c21` | ![](docs/colors/f5f1ea.svg) `#f5f1ea` |
| `SOFT_INK`<br>Second lines and notes on glass. Do not use it on the bare film. | ![](docs/colors/2c3e44.svg) `#2c3e44` | ![](docs/colors/c3cccd.svg) `#c3cccd` |
| `GOLD`<br>The one main action of a page. The light of the film sits behind it. | ![](docs/colors/f6cf98.svg) `#f6cf98` | ![](docs/colors/f3c98f.svg) `#f3c98f` |
| `ON_GOLD`<br>Text and icons on gold. | ![](docs/colors/2a1408.svg) `#2a1408` | ![](docs/colors/2a1408.svg) `#2a1408` |
| `TEAL`<br>Shapes: the filled part of a slider, a switch that is on, and progress. | ![](docs/colors/0d6275.svg) `#0d6275` | ![](docs/colors/1e8ea3.svg) `#1e8ea3` |
| `TEAL_INK`<br>Words and icons: links and the selected tab. | ![](docs/colors/0a4553.svg) `#0a4553` | ![](docs/colors/93d5e1.svg) `#93d5e1` |
| `INFO`<br>Icon of a neutral message. | ![](docs/colors/1a548f.svg) `#1a548f` | ![](docs/colors/a5d0ff.svg) `#a5d0ff` |
| `SUCCESS`<br>Icon of a good result. | ![](docs/colors/14603f.svg) `#14603f` | ![](docs/colors/93e5ba.svg) `#93e5ba` |
| `WARNING`<br>Icon of a message that needs a look. | ![](docs/colors/7d4300.svg) `#7d4300` | ![](docs/colors/ffd27d.svg) `#ffd27d` |
| `DANGER`<br>Icon of a fault. | ![](docs/colors/a51f2f.svg) `#a51f2f` | ![](docs/colors/ffb0a8.svg) `#ffb0a8` |
| `VEIL`<br>Tint of clear glass, and the color that the film mixes in where ink needs more contrast. | ![](docs/colors/f6f2ec.svg) `#f6f2ec` | ![](docs/colors/0c1a1f.svg) `#0c1a1f` |

### Film

These colors belong to the GPU, and are in `film_theme.swift`. An app does not use them.

| Color | Day | Night |
| --- | --- | --- |
| `teal`<br>The cool sheets far from the light. | ![](docs/colors/7a9097.svg) `#7a9097` | ![](docs/colors/103540.svg) `#103540` |
| `mauve`<br>The grey sheets near the light. | ![](docs/colors/8d868b.svg) `#8d868b` | ![](docs/colors/1f2230.svg) `#1f2230` |
| `pearl`<br>The pale sheets, and the pastel share of each rainbow. | ![](docs/colors/d3c0ae.svg) `#d3c0ae` | ![](docs/colors/343846.svg) `#343846` |
| `peach`<br>The sheets that the light warms. | ![](docs/colors/edc19c.svg) `#edc19c` | ![](docs/colors/4a3c4a.svg) `#4a3c4a` |
| `gold`<br>The burst, the lines of light and the bubbles. | ![](docs/colors/f8dcae.svg) `#f8dcae` | ![](docs/colors/f3c98f.svg) `#f3c98f` |
| `ember`<br>The outer part of the burst. | ![](docs/colors/e9a27a.svg) `#e9a27a` | ![](docs/colors/d98a5e.svg) `#d98a5e` |
| `veil`<br>The film mixes it in where ink needs more contrast. | ![](docs/colors/f6f2ec.svg) `#f6f2ec` | ![](docs/colors/0c1a1f.svg) `#0c1a1f` |
| `shade`<br>Brightness of the rainbows. White is full brightness. | ![](docs/colors/ffffff.svg) `#ffffff` | ![](docs/colors/9e9e9e.svg) `#9e9e9e` |
| `lamp`<br>Brightness of the burst and the lines of light. White is full brightness. | ![](docs/colors/ffffff.svg) `#ffffff` | ![](docs/colors/e7e7e7.svg) `#e7e7e7` |

### Rainbow

<img src="docs/rainbow.svg" alt="The colors of a film of soap water that gets thicker from left to right: black, silver, gold, purple, blue, green, yellow, pink and green again" width="100%">

The strip shows the light that a film of soap water reflects, from no thickness at the left to 750 nm at the right. `spectrum.swift` calculates it.
The rainbows of Pearl use the part above the line: from blue (230 nm) to coral (375 nm).

## Use it in an app

In Xcode, choose File > Add Package Dependencies, and give the address `https://github.com/andyqioe/pearl-swiftui`. Then put a page in a `Film`:

```swift
import pearl
import SwiftUI

struct BathPage: View {
  @State private var heat = 38.0

  var body: some View {
    Film(FilmTune(warmth: 0.6)) {
      VStack(spacing: 16) {
        Field("Water heat", value: "\(heat) °C") {
          Slider(value: $heat, in: 34...42, step: 0.5)
        }
        .pearl_card()
        Button("Start soak", systemImage: "play") {}
          .buttonStyle(.pearl_gold)
          .controlSize(.large)
      }
      .padding(16)
    }
  }
}
```

### The film

`Film` fills the screen behind its content. It also sets the font, the ink and the tint for all views in it.
The light of the film goes behind the gold button. When the page has more than one, the light goes to the one nearest to the middle.

Each setting of `FilmTune` is 0 to 1. The film moves to a new value with a spring.

| Setting | Normal value | What it changes |
| --- | --- | --- |
| `flow` | 1 | The speed of the swirls. 0 stops the film. |
| `calm` | 0 | 0 shows the full film. Use 0.7 or more behind dense work. |
| `warmth` | 0.5 | The size and the strength of the light. |
| `bubbles` | 0.5 | The quantity of gold bubbles. |

### The parts

<p>
  <img src="docs/parts_day.webp" alt="The page Parts by day: sliders for the film, buttons and chips" width="264">
  <img src="docs/parts_low.webp" alt="The lower half of the page Parts: controls and type" width="264">
  <img src="docs/parts_night.webp" alt="The page Parts by night" width="264">
</p>

| Part | What it is for |
| --- | --- |
| `.pearl_card()` | Puts a view on a card of clear glass. |
| `.buttonStyle(.pearl_gold)` | The one main action of a page. The light sits behind it. |
| `.labelStyle(.pearl_chip(.SUCCESS))` | A short status with an icon. |
| `Field("Bubbles", value: "55 %") { … }` | The name and the value of one control. VoiceOver reads both with the control. |
| `.pearl_toast($toast)` | A message that goes away after four seconds. |
| `Font.pearl(.TITLE)` | Six fonts: `DISPLAY`, `TITLE`, `HEADING`, `BODY`, `LABEL` and `NOTE`. They grow with the text size of the person. |
| `Color.pearl(.INK)` | Eleven colors, each with a value for day and for night. See [Palettes](#palettes). |

For all other controls use the ones of the system: `Slider`, `Toggle`, `Picker`, `Stepper`, `ProgressView`, `TabView`, and `.buttonStyle(.glass)`. They have Liquid Glass from iOS and the tint from the film.

Do not put glass on glass. A chip on a card gets a plain ground by itself.

## How a picture is drawn

1. The gold button gives its place to the film with an anchor preference. SwiftUI moves the light and the settings with springs.
2. `film.metal` bends the film. Six eddies leave the light one after the other. Each one turns the film around its middle, grows, and goes out of the picture.
3. The first pass draws the soft folds in a texture with a quarter of the size.
4. The second pass adds the rainbows, the lines of light, the bubbles and the burst.
5. iOS bends and lights this picture in each piece of glass.

The rainbow colors are calculated. `spectrum.swift` adds the interference of light in a thin film over the visible spectrum.

| Condition | Result |
| --- | --- |
| Reduce Motion | The film stands still, and new settings show without a spring. |
| Low Power Mode | The film draws 30 pictures each second, not 60. |
| The app is in the background, or the page is behind a different tab | The film draws nothing. |
| Increase Contrast | The film holds a contrast of 10 to 1 for ink, not 4.5 to 1. The cards have regular glass, which hides more of the film. |
| Reduce Transparency | The cards have regular glass, and iOS makes all glass solid. |
| No Metal | The ground is one plain color. |

## Work on it

| Path | Content |
| --- | --- |
| `Sources/pearl/film/` | The film: the shader, the painter and the view. |
| `Sources/pearl/parts/` | The card, the gold button, the chip, the field and the toast. |
| `Sources/pearl/style/` | The colors and the fonts. |
| `Tests/pearl_tests/` | Tests of the kit. They draw the film and measure its pixels. |
| `demo/` | The demo app, and tests that use it as a person does. |

GitHub runs all tests on a simulator with iOS 26 after each change of the code. The tests also passed on iOS 27.2 in December 2026.

Names are in `snake_case`, also in Swift. Only the names that Apple needs are different, such as `makeBody`.

## Limits

- It has not run on a real iPhone. The pictures here are from a simulator.
- The kit is for iPhone. It is not tested on iPad.
- In the moving picture, the simulator drew the film in slow motion, and the file plays it at its real speed.

## Licenses

Pearl has the [MIT license](LICENSE), Copyright (c) 2026 andyqioe.

It contains work of other people, with these licenses:

- [Hash without Sine](https://www.shadertoy.com/view/4djSRW): MIT, Copyright (c) 2014 David Hoskins. The film makes its noise with these functions.
- Ysabeau and Commissioner: SIL Open Font License. The files here are static cuts of the variable fonts, and Ysabeau has lining numbers as its normal ones.

Their texts are in [`licenses/`](licenses).
