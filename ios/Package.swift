// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "WBSBrowserCore", platforms: [.macOS(.v13), .iOS("18.0")], products: [.library(name: "WBSBrowserCore", targets: ["WBSBrowserCore"])], targets: [.target(name: "WBSBrowserCore",path:"WBSBrowser/Core"), .testTarget(name:"CoreTests",dependencies:["WBSBrowserCore"],path:"Tests/CoreTests")])
