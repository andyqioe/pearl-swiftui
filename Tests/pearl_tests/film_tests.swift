import Metal
import SwiftUI
import Testing

@testable import pearl

private let _SIZE = CGSize(width: 402, height: 874)
private let _LIGHT = CGPoint(x: 201, y: 742)

/// Pictures of the film, drawn without a screen.
private struct Studio {
  let painter: FilmPainter
  let target: any MTLTexture

  init() async throws {
    let programs = try #require(await FilmPrograms.shared.value, "Metal must be available")
    let plan = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: FILM_FORMAT, width: Int(_SIZE.width), height: Int(_SIZE.height), mipmapped: false)
    plan.usage = .renderTarget
    painter = FilmPainter(programs)
    target = try #require(programs.device.makeTexture(descriptor: plan))
  }

  /// The luminance of each pixel, row by row.
  func draw(scheme: ColorScheme = .light, time_s: Double) async throws -> [Float] {
    let theme = FilmTheme(scheme: scheme, contrast: .standard)
    let look = FilmLook(light: _LIGHT, tune: FilmTune(), theme: theme, size: _SIZE)
    let commands = try #require(painter.programs.queue.makeCommandBuffer())
    painter.paint(FilmFrame(look, time_s: time_s), on: target, with: commands)
    commands.commit()
    await commands.completed()
    #expect(commands.error == nil)
    return _read_lumas()
  }

  private func _read_lumas() -> [Float] {
    var pixels = [UInt32](repeating: 0, count: target.width * target.height)
    let all = MTLRegionMake2D(0, 0, target.width, target.height)
    target.getBytes(&pixels, bytesPerRow: target.width * 4, from: all, mipmapLevel: 0)
    return pixels.map { measure_luma($0 & 0xffffff) }
  }
}

@Test("Swift and Metal have the same layout for a frame")
func check_layout() {
  #expect(MemoryLayout<FilmFrame>.size == 192)
  #expect(MemoryLayout<FilmFrame>.offset(of: \.colors) == 48)
}

@Test("the swirls move all the time: one second changes a quarter of the picture")
func check_motion() async throws {
  let studio = try await Studio()
  var last = try await studio.draw(time_s: 12)
  for second in 1...4 {
    let now = try await studio.draw(time_s: 12 + Double(second) * FILM_SPEED)
    let changed = zip(now, last).count { abs($0 - $1) > 0.016 }
    #expect(Double(changed) / Double(now.count) > 0.25, "second \(second)")
    last = now
  }
}

@Test("the light is the brightest place, and it sits behind the action")
func check_light() async throws {
  let lumas = try await Studio().draw(time_s: 20)
  let width = Int(_SIZE.width)
  let brightest = lumas.indices.sorted { lumas[$0] > lumas[$1] }.prefix(300)
  let columns = brightest.map { $0 % width }.sorted()
  let rows = brightest.map { $0 / width }.sorted()
  #expect(abs(columns[150] - Int(_LIGHT.x)) < 45)
  #expect(abs(rows[150] - Int(_LIGHT.y)) < 45)
}

@Test("ink has a contrast of 4.5 to 1 on the film, away from the light", arguments: [ColorScheme.light, .dark])
func check_ink(scheme: ColorScheme) async throws {
  let ink = measure_luma(scheme == .dark ? PearlColor.INK.hex.night : PearlColor.INK.hex.day)
  let lumas = try await Studio().draw(scheme: scheme, time_s: 30)
  let upper_third = lumas.prefix(lumas.count / 3)
  #expect(upper_third.allSatisfy { measure_contrast($0, ink) >= 4.5 })
}

@Test("the light goes behind the action nearest to the middle of the page")
func check_spots() {
  let spots = [CGPoint(x: 10, y: 20), CGPoint(x: 90, y: 480), CGPoint(x: 50, y: 860)]
  #expect(find_light(spots, in: _SIZE) == spots[1])
  #expect(find_light([], in: CGSize(width: 100, height: 100)) == CGPoint(x: 62, y: 36))
}
