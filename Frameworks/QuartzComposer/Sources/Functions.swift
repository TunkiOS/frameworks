import CoreGraphics
import CoreVideo
import Foundation
import QuartzComposerPrivate
import Synchronization

/// Functions of the program's that are kept for when compositions run.
private let callbacks = Mutex((log: UInt(0), allocate: UInt(0), deallocate: UInt(0)))

/// Where messages go. None are written yet.
@_cdecl("GFSetLogMessageCallback") public func setLogMessageCallback(_ callback: UnsafeRawPointer?) {
    callbacks.withLock { $0.log = UInt(bitPattern: callback) }
}

/// What takes and gives back the memory of images. Only both together make sense.
@_cdecl("QCProFXRegisterAllocationCallbacks") public func registerAllocationCallbacks(_ allocate: UnsafeRawPointer?, _ deallocate: UnsafeRawPointer?) {
    let areBoth = allocate != nil && deallocate != nil
    callbacks.withLock { ($0.allocate, $0.deallocate) = areBoth ? (UInt(bitPattern: allocate), UInt(bitPattern: deallocate)) : (0, 0) }
}

/// 16 bytes that tell strings apart. No public header declares their type, and this one is passed like it.
@_cdecl("QCMD5WithString") public func digest(_ string: NSString?) -> CFUUIDBytes {
    var result = CFUUIDBytes()
    guard let string else { return result }
    var units = [UInt16](repeating: 0, count: string.length)
    string.getCharacters(&units, range: NSRange(location: 0, length: units.count))
    withUnsafeMutableBytes(of: &result) { $0.copyBytes(from: stringDigest(units)) }
    return result
}

// MARK: - Color spaces

/// The spaces that compositions name by a number, each made once.
///
/// QUIRK: which number is which, that there are no others, and the exception for them, was observed with `QCGetIndexedColorSpace` on macOS 27.0, where
/// 9 to 11 are equal to what Core Video makes for the attachments here. Pinned by Tests/main.m.
private final class ColorSpaces: Sendable {
    static let shared = ColorSpaces()
    private let made = Mutex<[Int32: CGColorSpace]>([:])

    subscript(index: Int32) -> CGColorSpace? {
        made.withLock { made in
            if let space = made[index] { return space }
            made[index] = Self.make(index)
            return made[index]
        }
    }

    private static func make(_ index: Int32) -> CGColorSpace? {
        switch index {
        case 1: CGColorSpace(name: "kCGColorSpaceGenericGray" as CFString)
        case 2: CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString)
        case 3: CGColorSpace(name: CGColorSpace.genericCMYK)
        case 4: CGColorSpaceCreateDeviceGray()
        case 5: CGColorSpaceCreateDeviceRGB()
        case 6: CGColorSpaceCreateDeviceCMYK()
        case 7: display() ?? CGColorSpace(name: CGColorSpace.sRGB)
        case 8: CGColorSpace(name: CGColorSpace.genericRGBLinear)
        case 9: video(kCVImageBufferColorPrimaries_SMPTE_C)
        case 10: video(kCVImageBufferColorPrimaries_EBU_3213)
        case 11: video(kCVImageBufferColorPrimaries_ITU_R_709_2)
        default: nil
        }
    }

    /// The main display's. The functions are looked up, since not every Core Graphics knows displays.
    private static func display() -> CGColorSpace? {
        typealias Main = @convention(c) () -> UInt32
        typealias Copy = @convention(c) (UInt32) -> Unmanaged<CGColorSpace>?
        let everywhere = UnsafeMutableRawPointer(bitPattern: -2)
        guard let main = dlsym(everywhere, "CGMainDisplayID"), let copy = dlsym(everywhere, "CGDisplayCopyColorSpace") else { return nil }
        return unsafeBitCast(copy, to: Copy.self)(unsafeBitCast(main, to: Main.self)())?.takeRetainedValue()
    }

    private static func video(_ primaries: CFString) -> CGColorSpace? {
        let attachments = [kCVImageBufferColorPrimariesKey: primaries, kCVImageBufferTransferFunctionKey: kCVImageBufferTransferFunction_ITU_R_709_2,
                           kCVImageBufferYCbCrMatrixKey: kCVImageBufferYCbCrMatrix_ITU_R_601_4] as CFDictionary
        return CVImageBufferCreateColorSpaceFromAttachments(attachments)?.takeRetainedValue()
    }
}

/// A color space by its number, which stays the library's.
@_cdecl("QCGetIndexedColorSpace") public func indexedColorSpace(_ index: Int32) -> UnsafeMutableRawPointer? {
    guard (1...11).contains(index) else {
        NSException(name: .invalidArgumentException, reason: "Colorspace index (\(index)) is not valid").raise()
        return nil
    }
    return ColorSpaces.shared[index].map { Unmanaged.passUnretained($0).toOpaque() }
}
