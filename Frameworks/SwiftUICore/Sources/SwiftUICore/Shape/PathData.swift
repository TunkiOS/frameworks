//
//  PathData.swift
//  SwiftUICore

#if !canImport(Darwin)

package import CoreGraphics
package import RenderBox

// MARK: - PathData

/// A union-like structure matching the C PathData union layout.
/// Size: 0x60 (96) bytes to match the buffer size.
///
/// C definition:
///
///     typedef union PathData {
///         CGPathRef _Nullable cgPath; // 8 bytes (pointer)
///         RBPath rbPath;            // 16 bytes (2 pointers)
///         uint8_t buffer[0x60];      // 96 bytes
///     } PathData;
package struct PathData {
    // Pointer alignment is required by both the union fields and RenderBox Storage.
    package typealias Buffer = (
        UInt64, UInt64, UInt64, UInt64, UInt64, UInt64,
        UInt64, UInt64, UInt64, UInt64, UInt64, UInt64
    )

    private var storage: Buffer = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)

    package init() {}

    // MARK: - CGPath access

    package init(cgPath: Unmanaged<CGPath>) {
        self.cgPath = cgPath
    }

    package var cgPath: Unmanaged<CGPath>? {
        get {
            withUnsafeBytes(of: storage) { buffer in
                buffer.load(as: Unmanaged<CGPath>?.self)
            }
        }
        set {
            withUnsafeMutableBytes(of: &storage) { buffer in
                buffer.storeBytes(of: newValue, as: Unmanaged<CGPath>?.self)
            }
        }
    }

    // MARK: - RBPath access

    package init(rbPath: RBPath) {
        self.rbPath = rbPath
    }

    package var rbPath: RBPath {
        get {
            withUnsafeBytes(of: storage) { buffer in
                buffer.load(as: RBPath.self)
            }
        }
        set {
            withUnsafeMutableBytes(of: &storage) { buffer in
                buffer.storeBytes(of: newValue, as: RBPath.self)
            }
        }
    }

    // MARK: - Buffer access

    package init(buffer: Buffer) {
        self.storage = buffer
    }

    package var buffer: Buffer {
        get { storage }
        set { storage = newValue }
    }
}

#endif
