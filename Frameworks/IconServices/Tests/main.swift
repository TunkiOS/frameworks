import CoreGraphics
import Foundation
import IconFoundation
import IconServices
import ImageIO

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let isApples = Bundle(for: ISIcon.self).bundlePath.hasPrefix("/System/")

/// A picture of one color, whose left half is empty if it is half.
func picture(_ side: Int, red: CGFloat, half: Bool = false) -> IFImage {
    let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(red: red, green: 0, blue: 0, alpha: 1)
    context.fill(CGRect(x: half ? side / 2 : 0, y: 0, width: side, height: side))
    return IFImage(cgImage: context.makeImage()!, scale: 1)
}
/// The red, green, blue and alpha of a pixel, from 0 to 255.
func pixel(_ image: CGImage, _ x: Int, _ y: Int) -> [Int] {
    var bytes = [UInt8](repeating: 0, count: 4)
    let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(image, in: CGRect(x: -x, y: -y, width: image.width, height: image.height))
    return bytes.map(Int.init)
}

func testDescriptors() {
    let descriptor = ISImageDescriptor()
    check(descriptor.size == CGSize(width: 32, height: 32) && descriptor.scale == 2 && descriptor.appearance == 0, "descriptors")
    check(descriptor.shouldApplyMask && descriptor.drawBadge && !descriptor.drawBorder && !descriptor.selectedVariant && !descriptor.templateVariant, "descriptors")
    check(!descriptor.ignoreCache && descriptor.tintColor == nil, "descriptors")
    let same = descriptor.copy() as! ISImageDescriptor
    check(same.isEqual(descriptor) && same.hash == descriptor.hash, "descriptors")
    same.scale = 3
    check(!same.isEqual(descriptor), "descriptors")
    for (name, side) in [(kISImageDescriptorHomeScreen, 60), (kISImageDescriptorTableUIName, 28), (kISImageDescriptorSpotlight, 40), ("none", 0)] {
        let named = ISImageDescriptor(named: name)
        check(named.size == CGSize(width: side, height: side), "descriptors")
    }
    check(kISImageDescriptorHomeScreen == "com.apple.IconServices.ImageDescriptor.HomeScreen", "names")
}

func testLayers() {
    let image = picture(4, red: 1), layer = ISIconLayerElement(images: [image])
    check(layer.images == [image] && layer.opacity == 1 && !layer.hasEffects && layer.fillColor == nil, "layers")
    layer.opacity = 0.25
    layer.setOpacity(0.5, forAppearance: 1)
    check(layer.opacity == 0.25 && [0, 1, 2].map(layer.opacity(forAppearance:)) == [0.25, 0.5, 0.25], "layers")
    layer.setFill(.white, forAppearance: 1)
    check(layer.fillColor == nil && layer.fillColor(forAppearance: 0) == nil && layer.fillColor(forAppearance: 1)!.isEqual(IFColor.white), "layers")
    layer.hasEffects = true
    check(layer.hasEffects(forAppearance: 1), "layers")

    let group = ISIconLayerGroup(layers: [layer])
    check(group.layers == [layer] && group.opacity == 1 && group.shadow == 0 && group.shadowStyle == 0 && group.blur == 0 && group.translucency == 0, "groups")
    check(!group.hasSpecular && !group.hasOverlappingChildSpecularsCombined && group.specularPlacement == 0, "groups")
    group.shadow = 0.5
    group.setShadowStyle(2, forAppearance: 1)
    group.hasSpecular = true
    check(group.shadow(forAppearance: 3) == 0.5 && group.shadowStyle == 0 && group.shadowStyle(forAppearance: 1) == 2 && group.hasSpecular(forAppearance: 1), "groups")
    check(ISIconLayerGroup().layers == nil, "groups")
}

func testIcons() {
    let descriptor = ISImageDescriptor(size: CGSize(width: 16, height: 16), scale: 2)
    // Nobody has it, and yet there is a picture.
    let icon = ISIcon(bundleIdentifier: "none.such"), image = icon.prepareImage(for: descriptor)!
    check(image.pixelSize == CGSize(width: 32, height: 32) && image.scale == 2, "icons")
    check(icon.isEqual(ISIcon(bundleIdentifier: "none.such")) && !icon.isEqual(ISIcon(bundleIdentifier: "none.other")), "icons")
    var width = 0
    icon.getCGImage(for: descriptor) { width = $0?.width ?? 0 }
    check(width == 32, "icons")
}

/// What an icon of layers looks like. Apple's shapes and lights them, which isn't done here.
func testDrawing() {
    let below = ISIconLayerElement(images: [picture(8, red: 0.2), picture(64, red: 1)]), above = ISIconLayerElement(images: [picture(64, red: 1, half: true)])
    above.setFill(.white, forAppearance: 1)
    let icon = ISIcon(typeIdentifier: "test", layerGroups: [ISIconLayerGroup(layers: [below]), ISIconLayerGroup(layers: [above])])
    let descriptor = ISImageDescriptor(size: CGSize(width: 32, height: 32), scale: 2)
    let light = icon.cgImage(for: descriptor)!
    check(light.width == 64 && pixel(light, 10, 30) == [255, 0, 0, 255] && pixel(light, 50, 30) == [255, 0, 0, 255], "drawing")
    descriptor.appearance = 1
    let dark = icon.cgImage(for: descriptor)!
    check(pixel(dark, 10, 30) == [255, 0, 0, 255] && pixel(dark, 50, 30) == [255, 255, 255, 255], "drawing")
    below.opacity = 0.5
    check((126...129).contains(pixel(icon.cgImage(for: descriptor)!, 10, 30)[3]), "drawing")
    descriptor.size = .zero
    check(icon.image(for: descriptor) == nil, "drawing")
}

/// The icon file of a bundle.
func testBundle() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("iconservices-\(getpid()).bundle")
    defer { try? FileManager.default.removeItem(at: folder) }
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let info = ["CFBundleIdentifier": "test.icons.\(getpid())", "CFBundleIconFile": "Icon.png"]
    try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0).write(to: folder.appendingPathComponent("Info.plist"))
    let file = CGImageDestinationCreateWithURL(folder.appendingPathComponent("Icon.png") as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, picture(64, red: 1).cgImage!, nil)
    check(CGImageDestinationFinalize(file), "bundle")
    let bundle = Bundle(path: folder.path)!
    let image = ISIcon(bundleIdentifier: bundle.bundleIdentifier).image(for: CGSize(width: 32, height: 32), scale: 1)!
    check(image.pixelSize.width == 32 && pixel(image.cgImage!, 16, 16) == [255, 0, 0, 255], "bundle")
}

testDescriptors()
testLayers()
testIcons()
if !isApples {
    testDrawing()
    try testBundle()
}
print("IconServices tests passed")
