import CoreGraphics
import Foundation
import ImageIO
import QuickLook

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}

let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

/// Writes a red picture.
func picture(_ width: Int, _ height: Int, orientation: Int = 1) -> CFURL {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let url = folder.appendingPathComponent("\(width)x\(height).\(orientation).jpeg") as CFURL
    let destination = CGImageDestinationCreateWithURL(url, "public.jpeg" as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, context.makeImage()!, [kCGImagePropertyOrientation: orientation] as CFDictionary)
    CGImageDestinationFinalize(destination)
    return url
}
func size(_ image: Unmanaged<CGImage>?) -> [Int] {
    guard let image = image?.takeRetainedValue() else { return [] }
    return [image.width, image.height]
}
func thumbnail(_ url: CFURL, _ width: Double, _ height: Double, scale: Double? = nil) -> [Int] {
    let options = scale.map { [kQLThumbnailOptionScaleFactorKey as String: $0] as CFDictionary }
    return size(QLThumbnailImageCreate(nil, url, CGSize(width: width, height: height), options))
}

let big = picture(400, 200), small = picture(20, 10)
check(thumbnail(big, 100, 100) == [100, 50] && thumbnail(big, 100, 20) == [40, 20] && thumbnail(big, 100, 100, scale: 2) == [200, 100], "sizes")
check(thumbnail(small, 100, 100, scale: 2) == [20, 10] && thumbnail(picture(401, 200), 33.5, 33.5) == [34, 17], "sizes")
let turned = picture(400, 200, orientation: 6)
check(thumbnail(turned, 100, 100) == [50, 100] && thumbnail(turned, 100, 50) == [25, 50], "turned pictures")
check(thumbnail(big, 0, 0) == [] && thumbnail(folder.appendingPathComponent("none.png") as CFURL, 100, 100) == [], "sizes")

let options = [kQLThumbnailOptionIconModeKey as String: false] as CFDictionary
let made = QLThumbnailCreate(nil, big, CGSize(width: 100, height: 100), options)!.takeRetainedValue()
check(CFGetTypeID(made) == QLThumbnailGetTypeID() && QLThumbnailRequestGetTypeID() != QLPreviewRequestGetTypeID(), "types")
check(QLThumbnailCopyDocumentURL(made).takeRetainedValue() == big && QLThumbnailGetMaximumSize(made).width == 100, "properties")
check(CFEqual(QLThumbnailCopyOptions(made).takeRetainedValue(), options), "properties")
check(size(QLThumbnailCopyImage(made)) == [100, 50] && QLThumbnailGetContentRect(made) == .zero, "image")

let queue = DispatchQueue(label: "thumbnails"), done = DispatchSemaphore(value: 0)
let other = QLThumbnailCreate(nil, big, CGSize(width: 50, height: 50), nil)!.takeRetainedValue()
check(QLThumbnailCopyOptions(other) == nil, "properties")
QLThumbnailCancel(other)
QLThumbnailDispatchAsync(other, queue) {
    dispatchPrecondition(condition: .onQueue(queue))
    check(size(QLThumbnailCopyImage(other)) == [50, 25], "later")
    done.signal()
}
QLThumbnailCancel(other)
check(done.wait(timeout: .now() + 10) == .success && !QLThumbnailIsCancelled(other), "later")
print("QuickLook tests passed")
