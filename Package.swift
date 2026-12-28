// swift-tools-version: 6.0
// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
// If a copy of the MPL was not distributed with this file, You can obtain one at
// https://mozilla.org/MPL/2.0/.

import Foundation
import PackageDescription

// The built library, from this version's GitHub release. A build of your own in Vendor/
// (see README) is used instead when it's there.
func builtLibrary(_ name: String, version: String, checksum: String) -> Target {
    if FileManager.default.fileExists(atPath: "\(Context.packageDirectory)/Vendor/\(name).xcframework") {
        return .binaryTarget(name: name, path: "Vendor/\(name).xcframework")
    }
    return .binaryTarget(
        name: name, url: "https://github.com/OWCramer/SiglusKit/releases/download/\(version)/\(name).xcframework.zip",
        checksum: checksum)
}

// Siglus games run on siglus_rs (MPL-2.0), fetched and patched by Scripts/siglus/fetch-siglus.sh
// and built as ShioriSiglus.framework. This package is its C interface with that framework.
let package = Package(
    name: "SiglusKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "CSiglus", targets: ["CSiglus"]),
    ],
    targets: [
        .target(name: "CSiglus", dependencies: [.target(name: "ShioriSiglus", condition: .when(platforms: [.iOS]))]),
        // Written by the Release workflow.
        builtLibrary("ShioriSiglus",
                     version: "0.1.3",
                     checksum: "59672942413af5737cc3f59f5a7d9c6ecb1076fff5abca4bc6460364a00fc46c"),
    ]
)
