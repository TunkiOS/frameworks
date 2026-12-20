import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKMutableTexture {
    @objc(initWithSize:) init!(size: CGSize) { super.init() }
    @objc(initWithSize:pixelFormat:) init!(size: CGSize, pixelFormat format: Int32) { super.init() }
    @objc(modifyPixelDataWithBlock:) func modifyPixelData(_ block: (@Sendable (UnsafeMutableRawPointer?, Int) -> Void)!) {}
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
