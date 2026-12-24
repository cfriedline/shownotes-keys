// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "ShowNotesKeys",
  platforms: [.macOS(.v13)],
  targets: [
    .executableTarget(name: "CardKeys", path: "Sources")
  ]
)
