import CoreText
import SwiftUI

/// The type of Pearl. Ysabeau is for titles, and Commissioner is for controls and text.
public enum PearlType: CaseIterable, Sendable {
  /// One large word or number on the bare film.
  case DISPLAY
  /// The title of a page.
  case TITLE
  /// The title of a card.
  case HEADING
  /// Text on glass.
  case BODY
  /// Names of controls, and words on buttons.
  case LABEL
  /// Small text.
  case NOTE
}

/// One font file, its size, and the system style that it grows with.
struct FontCut {
  let name: String
  let size: CGFloat
  let style: Font.TextStyle
}

extension PearlType {
  var cut: FontCut {
    switch self {
    case .DISPLAY: FontCut(name: "Ysabeau-Light", size: 96, style: .largeTitle)
    case .TITLE: FontCut(name: "Ysabeau-Light", size: 38, style: .largeTitle)
    case .HEADING: FontCut(name: "Ysabeau-Regular", size: 24, style: .title2)
    case .BODY: FontCut(name: "Commissioner-Regular", size: 16, style: .body)
    case .LABEL: FontCut(name: "Commissioner-Medium", size: 16, style: .body)
    case .NOTE: FontCut(name: "Commissioner-Regular", size: 13, style: .footnote)
    }
  }
}

/// iOS finds the fonts of a package only after this step. It runs one time, before the first text.
private let _HAS_FONTS: Bool = {
  let files = Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
  return files.allSatisfy { CTFontManagerRegisterFontsForURL($0 as CFURL, .process, nil) }
}()

extension Font {
  /// A font of Pearl. It grows with the text size of the person.
  public static func pearl(_ type: PearlType) -> Font {
    _ = _HAS_FONTS
    return .custom(type.cut.name, size: type.cut.size, relativeTo: type.cut.style)
  }
}
