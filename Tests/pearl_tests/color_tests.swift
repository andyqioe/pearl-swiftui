import SwiftUI
import Testing
import UIKit

@testable import pearl

@Test("the film colors are the interference colors of a thin film")
func check_spectrum() {
  #expect(build_spectrum().count == SPECTRUM_STEPS)
  #expect(read_spectrum(0) == .zero, "two reflections without a path difference cancel")
  let first_gold = read_spectrum(400)
  #expect(first_gold.x > first_gold.z, "400 nm is warm")
  let blue = read_spectrum(650)
  #expect(blue.z > blue.x, "650 nm is blue")
}

@Test("the limit of the film gives ink its contrast", arguments: [ColorScheme.light, .dark])
func check_limit(scheme: ColorScheme) {
  let ink = scheme == .dark ? PearlColor.INK.hex.night : PearlColor.INK.hex.day
  let normal = FilmTheme(scheme: scheme, contrast: .standard)
  let strong = FilmTheme(scheme: scheme, contrast: .increased)
  #expect(measure_contrast(normal.limit, measure_luma(ink)) > 4.5)
  #expect(measure_contrast(strong.limit, measure_luma(ink)) > 10)
}

@Test("words on gold have a contrast of 4.5 to 1")
func check_gold() {
  #expect(measure_contrast(measure_luma(PearlColor.GOLD.hex.day), measure_luma(PearlColor.ON_GOLD.hex.day)) > 4.5)
  #expect(measure_contrast(measure_luma(PearlColor.GOLD.hex.night), measure_luma(PearlColor.ON_GOLD.hex.night)) > 4.5)
}

@Test("the package has all fonts", arguments: PearlType.allCases)
func check_fonts(type: PearlType) {
  _ = Font.pearl(type)
  #expect(UIFont(name: type.cut.name, size: 12) != nil)
}
