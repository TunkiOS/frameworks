import Foundation
import UIKit

// Decoding and encoding images, the bundle lookup of imageNamed:, and
// stand-ins for system symbols.

func runImageFileTests() {
    let red = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2), format: {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return format
    }()).image { _ in
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 2))
    }
    guard let png = red.pngData(), let jpeg = red.jpegData(compressionQuality: 0.8) else {
        check(false, "an image with pixels encodes")
        return
    }
    check(png.starts(with: [0x89, 0x50, 0x4E, 0x47]), "PNG data has the PNG signature")
    check(jpeg.starts(with: [0xFF, 0xD8]), "JPEG data has the JPEG signature")
    check(UIImage().pngData() == nil, "an image without pixels has no data")

    let decoded = UIImage(data: png)
    check(decoded?.size == CGSize(width: 4, height: 2) && decoded?.scale == 1, "PNG data decodes at scale 1")
    check(UIImage(data: png, scale: 2)?.size == CGSize(width: 2, height: 1), "a scale divides the size")
    check(UIImage(data: Data([1, 2, 3])) == nil, "data that is no image gives nil")

    let turned = UIImage(cgImage: red.cgImage!, scale: 1, orientation: .right)
    check(UIImage(data: turned.pngData()!)?.imageOrientation == .right, "the orientation goes through the data")

    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("uikit-image-files-\(getpid())")
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    try? png.write(to: folder.appendingPathComponent("tile.png"))
    try? png.write(to: folder.appendingPathComponent("tile@2x.png"))
    let fromFile = UIImage(contentsOfFile: folder.appendingPathComponent("tile@2x.png").path)
    check(fromFile?.scale == 2, "a file's scale comes from its name")
    check(UIImage(contentsOfFile: folder.appendingPathComponent("none.png").path) == nil, "a missing file gives nil")

    if let bundle = Bundle(path: folder.path) {
        let named = UIImage(named: "tile", in: bundle, compatibleWith: UITraitCollection(displayScale: 2))
        check(named?.scale == 2, "the file for the scale is chosen")
        let single = UIImage(named: "tile", in: bundle, compatibleWith: UITraitCollection(displayScale: 1))
        check(single?.scale == 1, "the unscaled file at scale 1")
        check(UIImage(named: "missing", in: bundle, compatibleWith: nil) == nil, "an unknown name gives nil")
    }

    let drawn = UIImage(systemName: "star")
    check(drawn?.isSymbolImage == true, "system symbols are drawn")
    UIImage._compatRegisterSystemImage(red, named: "star")
    check(UIImage(systemName: "star")?.size == red.size, "a registered stand-in is used before the drawing")
    UIImage._compatRegisterSystemImage(nil, named: "star")
    check(UIImage(systemName: "star")?.size == drawn?.size && UIImage(systemName: "star")?.isSymbolImage == true,
          "forgetting the stand-in brings the drawing back")
}
