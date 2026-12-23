import Foundation
import PackageKit

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let folder = FileManager.default.temporaryDirectory.appendingPathComponent("packagekit-\(getpid())")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

func run(_ tool: String, _ arguments: String...) throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: tool)
    process.arguments = arguments
    process.currentDirectoryURL = folder
    process.standardOutput = nil
    process.standardError = nil
    try process.run()
    process.waitUntilExit()
    check(process.terminationStatus == 0, tool)
}

/// A package that the system's own tool makes.
func testPackage() throws {
    try run("/usr/bin/pkgbuild", "--nopayload", "--identifier", "test.package", "--version", "1.2.3", "a.pkg")
    let url = folder.appendingPathComponent("a.pkg"), package = PKPackage(path: url.path)!
    check(package.packageIdentifier == "test.package" && package.packageVersion == "1.2.3" && package.packageType == "PKPackageTypeLeopard", "a package")
    check(package.fileURL.path == url.path && package.description.contains("<id=test.package, version=1.2.3, url="), "a package")
    var count = 0
    package.enumerateBundleComponents { _, _ in count += 1 }
    check(count == 0 && PKPackage(url: url)?.packageIdentifier == "test.package" && PKPackage.canInit(with: url), "a package")
}

/// The other ways in which a file is stored.
func testEncodings() throws {
    try Data("<?xml version=\"1.0\"?><pkg-info format-version=\"2\" identifier=\"test.&amp;\" version=\"4\"/>".utf8)
        .write(to: folder.appendingPathComponent("PackageInfo"))
    for encoding in ["none", "gzip", "bzip2"] {
        try run("/usr/bin/xar", "-c", "-f", "\(encoding).pkg", "--compression", encoding, "PackageInfo")
        let package = PKPackage(path: folder.appendingPathComponent("\(encoding).pkg").path)
        check(package?.packageIdentifier == "test.&" && package?.packageVersion == "4", encoding)
    }
}

/// What is no package, or only a part of one.
func testOthers() throws {
    check(PKPackage(path: "/none.pkg") == nil, "no file")
    let whole = try Data(contentsOf: folder.appendingPathComponent("a.pkg")), junk = folder.appendingPathComponent("junk.pkg")
    for length in [0, 3, 27, 28, 100, whole.count - 200] {
        try whole.prefix(length).write(to: junk)
        check(PKPackage(path: junk.path) == nil, "a part of a package")
    }
    try Data(repeating: 65, count: 100).write(to: junk)
    check(PKPackage(path: junk.path) == nil && PKPackage.canInit(with: junk), "no package")
}

func testReceipts() {
    check(PKReceipt(identifier: "none.such", volume: "/") == nil && PKReceipt.receiptsOnVolume(atPath: "/none").isEmpty, "receipts")
}

try testPackage()
try testEncodings()
try testOthers()
testReceipts()
try? FileManager.default.removeItem(at: folder)
print("PackageKit tests passed")
