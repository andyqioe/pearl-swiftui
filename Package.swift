// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "pearl-swiftui",
  platforms: [.iOS(.v26)],
  products: [.library(name: "pearl", targets: ["pearl"])],
  targets: [
    .target(name: "pearl", resources: [.process("film/film.metal"), .process("fonts")]),
    .testTarget(name: "pearl_tests", dependencies: ["pearl"]),
  ]
)
