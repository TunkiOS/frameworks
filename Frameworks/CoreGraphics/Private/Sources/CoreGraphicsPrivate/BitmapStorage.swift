#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Silica

/// A bitmap with stable caller-visible storage and an Onyx2D drawing context.
public final class BitmapStorage {
    /// Width and height in pixels.
    public let width: Int
    public let height: Int
    /// Number of bytes separating consecutive rows in caller-visible memory.
    public let bytesPerRow: Int
    /// Bitmap information describing component and byte order.
    public let bitmapInfo: UInt32
    /// The buffer remains valid until this instance is released.
    public let data: UnsafeMutableRawPointer
    /// The underlying renderer.
    public let bitmap: BitmapContext

    private let ownsData: Bool
    private let release: ((UnsafeMutableRawPointer) -> Void)?
    private let offsets: (red: Int, green: Int, blue: Int, alpha: Int)
    private let opaque: Bool

    /// Creates a 32-bit RGB bitmap with a premultiplied alpha or skipped component.
    /// A zero stride requests a tightly packed buffer. Caller-provided row padding
    /// is preserved when the renderer synchronizes its pixels.
    public init?(data: UnsafeMutableRawPointer?, width: Int, height: Int, bytesPerRow: Int,
                 bitmapInfo: UInt32, release: ((UnsafeMutableRawPointer) -> Void)? = nil) {
        guard width > 0, height > 0, width <= Int.max / 4 else { return nil }
        let row = bytesPerRow == 0 ? width * 4 : bytesPerRow
        guard row >= width * 4, row % 4 == 0, row <= Int.max / height else { return nil }
        let alpha = bitmapInfo & 31
        let order = bitmapInfo & 0x7000
        guard [UInt32(1), 2, 5, 6].contains(alpha), [UInt32(0), 0x2000, 0x4000].contains(order),
              bitmapInfo & ~UInt32(0x701f) == 0,
              let bitmap = BitmapContext(width: width, height: height) else { return nil }
        let alphaFirst = alpha == 2 || alpha == 6
        let littleEndian = order == 0x2000
        if alphaFirst {
            offsets = littleEndian ? (2, 1, 0, 3) : (1, 2, 3, 0)
        } else {
            offsets = littleEndian ? (3, 2, 1, 0) : (0, 1, 2, 3)
        }
        opaque = alpha == 5 || alpha == 6
        self.width = width
        self.height = height
        self.bytesPerRow = row
        self.bitmapInfo = bitmapInfo
        self.bitmap = bitmap
        self.release = release
        ownsData = data == nil
        self.data = data ?? UnsafeMutableRawPointer.allocate(byteCount: row * height, alignment: 16)
        if ownsData { self.data.initializeMemory(as: UInt8.self, repeating: 0, count: row * height) }
        importPixels()
    }

    deinit {
        if let release { release(data) }
        else if ownsData { data.deallocate() }
    }

    /// Runs a drawing operation after importing external writes and then
    /// commits the resulting pixels to caller-visible storage.
    public func draw(_ operation: (GraphicsContext) -> Void) {
        importPixels()
        operation(bitmap.graphics)
        exportPixels()
    }

    /// Captures the latest bitmap, including direct writes by its owner.
    public func image() -> Silica.Image? {
        importPixels()
        return bitmap.image
    }

    private func importPixels() {
        let source = data.assumingMemoryBound(to: UInt8.self)
        var rgba = Data(count: width * height * 4)
        rgba.withUnsafeMutableBytes { (raw: UnsafeMutableRawBufferPointer) in
            for y in 0..<height {
                for x in 0..<width {
                    let input = y * bytesPerRow + x * 4
                    let output = (y * width + x) * 4
                    raw[output] = source[input + offsets.red]
                    raw[output + 1] = source[input + offsets.green]
                    raw[output + 2] = source[input + offsets.blue]
                    raw[output + 3] = opaque ? 255 : source[input + offsets.alpha]
                }
            }
        }
        bitmap.replacePixels(rgba)
    }

    private func exportPixels() {
        guard let image = bitmap.image else { return }
        let destination = data.assumingMemoryBound(to: UInt8.self)
        image.data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
            for y in 0..<height {
                for x in 0..<width {
                    let input = (y * width + x) * 4
                    let output = y * bytesPerRow + x * 4
                    destination[output + offsets.red] = raw[input]
                    destination[output + offsets.green] = raw[input + 1]
                    destination[output + offsets.blue] = raw[input + 2]
                    if !opaque { destination[output + offsets.alpha] = raw[input + 3] }
                }
            }
        }
    }
}
