import CoreGraphics
import Foundation
import IconFoundation

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

func testColors() {
    let color = IFColor(red: 1, green: 0.5, blue: 0, alpha: 0.5)
    check(color.cgColor?.components == [1, 0.5, 0, 0.5] && color.isEqual(IFColor(red: 1, green: 0.5, blue: 0, alpha: 0.5)), "colors")
    check(color.description.hasSuffix("- 1,0.5,0,0.5"), "colors")
    check(IFColor.white.cgColor?.components == [1, 1, 1, 1] && IFColor.black.isEqual(IFColor(white: 0, alpha: 1)) && !IFColor.white.isEqual(color), "colors")
    check(IFColor.white.blend(withFraction: 0.25, of: .black).cgColor?.components == [0.75, 0.75, 0.75, 1], "blends")
    check((color.copy() as! IFColor).isEqual(color), "copies")
}

func testImages() {
    let context = CGContext(data: nil, width: 40, height: 20, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let picture = context.makeImage()!, image = IFImage(cgImage: picture, scale: 2)
    check(image.cgImage === picture && image.scale == 2 && image.pixelSize == CGSize(width: 40, height: 20) && image.size == CGSize(width: 20, height: 10), "images")
    check(image.dimension == 20 && image.iconSize == image.size && image.minimumSize == .zero && !image.placeholder && !image.largest, "images")
    let other = IFImage(cgImage: picture, scale: 1, minimumSize: CGSize(width: 5, height: 5), placeholder: true)
    check(other.minimumSize == CGSize(width: 5, height: 5) && other.placeholder, "images")
    check(IFImage(cgImage: nil, scale: 2).cgImage == nil && IFImage(contentsOf: URL(fileURLWithPath: "/none.png")).cgImage == nil, "files")
}

testColors()
testImages()
print("IconFoundation tests passed")
