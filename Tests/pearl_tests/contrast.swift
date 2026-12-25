/// WCAG 2 contrast of two luminance values.
func measure_contrast(_ first: Float, _ second: Float) -> Float {
  (max(first, second) + 0.05) / (min(first, second) + 0.05)
}
