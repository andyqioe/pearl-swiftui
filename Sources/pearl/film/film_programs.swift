import Foundation
import Metal
import os

/// The GPU programs of the film. All films of an app share them.
///
/// `@unchecked Sendable` is correct here: all values are constant, and Metal permits their use on each thread.
final class FilmPrograms: @unchecked Sendable {
  /// The first film starts this work beside the user interface. The answer is nil on a device without Metal.
  static let shared = Task.detached(priority: .userInitiated) { FilmPrograms() }

  let device: any MTLDevice
  let queue: any MTLCommandQueue
  /// The soft part of the film.
  let sheets: any MTLRenderPipelineState
  /// The light on top of the soft part.
  let film: any MTLRenderPipelineState
  let spectrum: any MTLBuffer

  init?() {
    let colors = build_spectrum()
    let length = colors.count * MemoryLayout<SIMD3<Float>>.stride
    guard let device = MTLCreateSystemDefaultDevice(),
      let queue = device.makeCommandQueue(),
      let spectrum = device.makeBuffer(bytes: colors, length: length)
    else { return nil }
    do {
      let library = try device.makeDefaultLibrary(bundle: .module)
      sheets = try _make_program("paint_sheets", from: library, format: SHEET_FORMAT)
      film = try _make_program("paint_film", from: library, format: FILM_FORMAT)
    } catch {
      Logger(subsystem: "pearl", category: "film").error("Metal cannot draw the film: \(error)")
      return nil
    }
    self.device = device
    self.queue = queue
    self.spectrum = spectrum
  }
}

/// The soft sheets keep more than 8 bits, so that no steps show in them.
let SHEET_FORMAT = MTLPixelFormat.rgba16Float
/// film.metal writes colors that are ready for the screen.
let FILM_FORMAT = MTLPixelFormat.bgra8Unorm

private func _make_program(_ name: String, from library: any MTLLibrary, format: MTLPixelFormat) throws -> any MTLRenderPipelineState {
  let plan = MTLRenderPipelineDescriptor()
  plan.vertexFunction = library.makeFunction(name: "cover_target")
  plan.fragmentFunction = library.makeFunction(name: name)
  plan.colorAttachments[0].pixelFormat = format
  return try library.device.makeRenderPipelineState(descriptor: plan)
}
