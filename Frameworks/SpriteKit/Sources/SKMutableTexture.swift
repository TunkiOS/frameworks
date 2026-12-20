import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKMutableTexture {
    /// Makes a transparent texture of the size, in pixels; nil when the size is empty.
    @objc(initWithSize:) init!(size: CGSize) {
        super.init()
        guard allocate(size) else { return nil }
    }
    /// Makes a transparent texture of the size; the pixels are four bytes each whatever the format.
    @objc(initWithSize:pixelFormat:) init!(size: CGSize, pixelFormat format: Int32) {
        super.init()
        guard allocate(size) else { return nil }
    }
    /// Gives the block the texture's pixels, row by row from the top, to change in place.
    @objc(modifyPixelDataWithBlock:) func modifyPixelData(_ block: (@Sendable (UnsafeMutableRawPointer?, Int) -> Void)!) {
        guard let image = TextureStore.shared.image(of: engineTexture) else { return }
        var bytes = image.pixels
        let count = bytes.count
        bytes.withUnsafeMutableBytes { buffer in block?(buffer.baseAddress, count) }
        TextureStore.shared.replace(engineTexture, with: PixelBuffer(width: image.width, height: image.height, pixels: bytes))
    }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKMutableTexture {
    /// Gives the texture transparent pixels of the size, four bytes each. Returns false for an empty size.
    @nonobjc final fileprivate func allocate(_ size: CGSize) -> Bool {
        let width = Int(size.width.rounded(.up)), height = Int(size.height.rounded(.up))
        guard width > 0, height > 0, width * height <= 1 << 26 else { return false }
        engineTexture = TextureStore.shared.register(PixelBuffer(width: width, height: height))
        return true
    }
}
