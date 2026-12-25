import Foundation

// Interference colors of a thin film of water in air.
//
// Light reflects from the two faces of the film. The path difference between the two reflections
// sets the color. This file adds the reflected light over the visible spectrum with the CIE 1931
// observer, and gives linear sRGB.
//
// Observer: Wyman, Sloan and Shirley, "Simple Analytic Approximations to the CIE XYZ Color
// Matching Functions", JCGT 2013, table 1.

/// Number of colors in the table. film.metal has the same number.
let SPECTRUM_STEPS = 512

/// Longest path difference in the table. film.metal has the same length.
private let _MAX_PATH_NM: Float = 2000

/// One part of an observer curve. It has a different width on each side of its peak.
private struct Lobe {
  let scale: Float
  let peak_nm: Float
  let left: Float
  let right: Float

  func read(_ wave_nm: Float) -> Float {
    let spread = (wave_nm - peak_nm) * (wave_nm < peak_nm ? left : right)
    return scale * exp(-0.5 * spread * spread)
  }
}

private let _X_LOBES = [
  Lobe(scale: 0.362, peak_nm: 442.0, left: 0.0624, right: 0.0374),
  Lobe(scale: 1.056, peak_nm: 599.8, left: 0.0264, right: 0.0323),
  Lobe(scale: -0.065, peak_nm: 501.1, left: 0.0490, right: 0.0382),
]
private let _Y_LOBES = [
  Lobe(scale: 0.821, peak_nm: 568.8, left: 0.0213, right: 0.0247),
  Lobe(scale: 0.286, peak_nm: 530.9, left: 0.0613, right: 0.0322),
]
private let _Z_LOBES = [
  Lobe(scale: 1.217, peak_nm: 437.0, left: 0.0845, right: 0.0278),
  Lobe(scale: 0.681, peak_nm: 459.0, left: 0.0385, right: 0.0725),
]

/// One wave of light, and what the eye sees of it (CIE XYZ).
private struct Wave {
  let length_nm: Float
  let seen: SIMD3<Float>

  init(_ length_nm: Float) {
    let sum_lobes = { (lobes: [Lobe]) in lobes.reduce(0) { $0 + $1.read(length_nm) } }
    self.length_nm = length_nm
    seen = SIMD3(sum_lobes(_X_LOBES), sum_lobes(_Y_LOBES), sum_lobes(_Z_LOBES))
  }
}

private let _WAVES = stride(from: Float(380), through: 780, by: 5).map(Wave.init)

/// XYZ to linear sRGB (IEC 61966-2-1).
private func _convert_xyz(_ xyz: SIMD3<Float>) -> SIMD3<Float> {
  let from_x = SIMD3<Float>(3.2406, -0.9689, 0.0557) * xyz.x
  let from_y = SIMD3<Float>(-1.5372, 1.8758, -0.2040) * xyz.y
  let from_z = SIMD3<Float>(-0.4986, 0.0415, 1.0570) * xyz.z
  return from_x + from_y + from_z
}

/// The color of all waves together. `reflect` gives the share of each wave that comes back.
private func _add_waves(_ reflect: (_ length_nm: Float) -> Float) -> SIMD3<Float> {
  _convert_xyz(_WAVES.reduce(.zero) { $0 + $1.seen * reflect($1.length_nm) })
}

/// A mirror that reflects all waves is the white reference.
private let _WHITE = _add_waves { _ in 1 }

/// The color for one path difference. White light gives 1, 1, 1 at full reflection.
func read_spectrum(_ path_nm: Float) -> SIMD3<Float> {
  let color = _add_waves { length_nm in pow(sin(.pi * path_nm / length_nm), 2) }
  return pointwiseMax(color / _WHITE, .zero)
}

/// The color table for the GPU. Its path differences go from 0 to 2000 nm in equal steps.
func build_spectrum() -> [SIMD3<Float>] {
  (0..<SPECTRUM_STEPS).map { step in
    read_spectrum(_MAX_PATH_NM * Float(step) / Float(SPECTRUM_STEPS - 1))
  }
}
