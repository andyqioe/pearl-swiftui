import Metal

/// Draws pictures of the film in two passes: soft sheets in a small texture, then the sharp light on top of them.
final class FilmPainter {
  let programs: FilmPrograms
  private var sheets: (any MTLTexture)?

  /// One pass that covers its target.
  private struct Pass {
    let program: any MTLRenderPipelineState
    let source: (any MTLTexture)?
    let target: any MTLTexture
  }

  init(_ programs: FilmPrograms) {
    self.programs = programs
  }

  /// Draw one picture that fills the target.
  func paint(_ frame: FilmFrame, on target: any MTLTexture, with commands: any MTLCommandBuffer) {
    guard let sheets = _fit_sheets(to: target) else { return }
    _draw(Pass(program: programs.sheets, source: nil, target: sheets), frame, with: commands)
    _draw(Pass(program: programs.film, source: sheets, target: target), frame, with: commands)
  }

  private func _draw(_ pass: Pass, _ frame: FilmFrame, with commands: any MTLCommandBuffer) {
    let plan = MTLRenderPassDescriptor()
    plan.colorAttachments[0].texture = pass.target
    plan.colorAttachments[0].loadAction = .dontCare
    plan.colorAttachments[0].storeAction = .store
    guard let encoder = commands.makeRenderCommandEncoder(descriptor: plan) else { return }
    withUnsafeBytes(of: frame) { bytes in
      encoder.setVertexBytes(bytes.baseAddress!, length: bytes.count, index: 0)
      encoder.setFragmentBytes(bytes.baseAddress!, length: bytes.count, index: 0)
    }
    encoder.setRenderPipelineState(pass.program)
    encoder.setFragmentBuffer(programs.spectrum, offset: 0, index: 1)
    encoder.setFragmentTexture(pass.source, index: 0)
    encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
    encoder.endEncoding()
  }

  /// The soft sheets have no sharp edges, so a quarter of the size is enough for them.
  private func _fit_sheets(to target: any MTLTexture) -> (any MTLTexture)? {
    let width = (target.width + 3) / 4
    let height = (target.height + 3) / 4
    if let sheets, sheets.width == width, sheets.height == height { return sheets }
    let plan = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: SHEET_FORMAT, width: width, height: height, mipmapped: false)
    plan.usage = [.renderTarget, .shaderRead]
    plan.storageMode = .private
    sheets = programs.device.makeTexture(descriptor: plan)
    return sheets
  }
}
