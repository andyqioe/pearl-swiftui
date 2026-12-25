import MetalKit
import SwiftUI

/// The Metal view of the film.
struct FilmCanvas: UIViewRepresentable {
  let programs: FilmPrograms
  let look: FilmLook
  /// The film stands still. It draws a new picture only when its look changes.
  let is_resting: Bool

  func makeCoordinator() -> FilmLoop {
    FilmLoop(FilmPainter(programs), look)
  }

  func makeUIView(context: Context) -> MTKView {
    let view = MTKView(frame: .zero, device: programs.device)
    view.colorPixelFormat = FILM_FORMAT
    view.autoResizeDrawable = false
    view.delegate = context.coordinator
    (view.layer as? CAMetalLayer)?.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
    return view
  }

  func updateUIView(_ view: MTKView, context: Context) {
    let density = min(context.environment.displayScale, _MOST_DENSITY)
    context.coordinator.look = look
    view.drawableSize = CGSize(width: (look.size.width * density).rounded(), height: (look.size.height * density).rounded())
    view.isPaused = is_resting
    view.enableSetNeedsDisplay = is_resting
    if is_resting { view.setNeedsDisplay() }
  }
}

/// Pixels for one point. The film is soft, so it does not need all pixels of the screen.
private let _MOST_DENSITY: CGFloat = 2

/// Paints the film again and again. It has its own clock, so a new speed does not make the film jump.
@MainActor
final class FilmLoop: NSObject, @MainActor MTKViewDelegate {
  var look: FilmLook
  private let painter: FilmPainter
  private var film_s = _FIRST_TIME_S
  private var last_s = CACurrentMediaTime()

  init(_ painter: FilmPainter, _ look: FilmLook) {
    self.painter = painter
    self.look = look
  }

  /// Nobody sees the film behind a different tab, where it has no window, or in the background. Then it draws nothing.
  func draw(in view: MTKView) {
    guard let scene = view.window?.windowScene, scene.activationState != .background else { return }
    _move_clock()
    _match_power(of: view)
    guard let drawable = view.currentDrawable,
      let commands = painter.programs.queue.makeCommandBuffer()
    else { return }
    painter.paint(FilmFrame(look, time_s: film_s), on: drawable.texture, with: commands)
    commands.present(drawable)
    commands.commit()
  }

  func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

  private func _move_clock() {
    let now_s = CACurrentMediaTime()
    let step_s = min(now_s - last_s, _LONGEST_STEP_S)
    last_s = now_s
    film_s = (film_s + step_s * look.tune.flow * FILM_SPEED).truncatingRemainder(dividingBy: _TIME_LOOP_S)
  }

  /// Low Power Mode gets half of the pictures.
  private func _match_power(of view: MTKView) {
    let rate = ProcessInfo.processInfo.isLowPowerModeEnabled ? 30 : 60
    if view.preferredFramesPerSecond != rate { view.preferredFramesPerSecond = rate }
  }
}

/// Seconds of the film in one second.
let FILM_SPEED = 2.0
/// At this time the first eddies are in the picture.
private let _FIRST_TIME_S = 12.0
/// After a pause the film continues where it was.
private let _LONGEST_STEP_S = 0.1
/// The numbers of the GPU stay exact below this time.
private let _TIME_LOOP_S = 3600.0
