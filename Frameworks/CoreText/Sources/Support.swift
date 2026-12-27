import CoreFoundation
import CoreGraphics
internal import CoreTextPrivate
import Foundation

// Core Text's references cross into Swift as pointers: a function named Create or Copy gives its caller
// one to release, and one named Get doesn't.

/// Type identities behind the native references.
enum NativeTextTypeID {
    // QUIRK: CFGetTypeID asks an Objective-C object's _cfTypeID. Observed by calling it with an NSObject of a
    // program's own on macOS 27.0.1; checkTypeIdentifiers pins that each kind has its own.
    static let font: UInt = 0x43540001
    static let fontDescriptor: UInt = 0x43540002
    static let fontCollection: UInt = 0x43540003
    static let line: UInt = 0x43540004
    static let run: UInt = 0x43540005
    static let typesetter: UInt = 0x43540006
    static let glyphInfo: UInt = 0x43540007
    static let runDelegate: UInt = 0x43540008
    static let framesetter: UInt = 0x43540009
    static let frame: UInt = 0x4354000A
    static let paragraphStyle: UInt = 0x4354000B
    static let textTab: UInt = 0x4354000C
    static let rubyAnnotation: UInt = 0x4354000D
}

/// The object a reference is to, if it is one of that class.
func object<Object: AnyObject>(_ reference: OpaquePointer?, as type: Object.Type = Object.self) -> Object? {
    reference.flatMap { Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() as? Object }
}

/// A reference for the caller to release, to the object of a framework above where one stands for it.
func retained(_ object: AnyObject?) -> OpaquePointer? { object.map { OpaquePointer(Unmanaged.passRetained(bridged($0)).toOpaque()) } }

/// The string a reference is to.
func string(_ reference: OpaquePointer?) -> String? { object(reference, as: NSString.self).map { $0 as String } }

/// A string for the caller to release.
func retained(_ string: String?) -> OpaquePointer? { retained(string.map { $0 as NSString }) }

extension FontMatrix {
    init(_ transform: CGAffineTransform) { self.init(a: transform.a, b: transform.b, c: transform.c, d: transform.d) }

    /// The matrix a program gave, if it gave one.
    init?(_ transform: UnsafePointer<CGAffineTransform>?) {
        guard let transform else { return nil }
        self.init(transform.pointee)
    }

    /// The matrix as the transform it is.
    var transform: CGAffineTransform { CGAffineTransform(a: a, b: b, c: c, d: d, tx: 0, ty: 0) }
}

extension CGRect {
    init(_ bounds: GlyphBounds?) {
        self = bounds.map { CGRect(x: $0.left, y: $0.bottom, width: $0.width, height: $0.height) } ?? .zero
    }
}

/// Matches a string by one of Core Text's constants.
func ~= (constant: CFString, string: String) -> Bool { constant as String == string }

/// A reference to what something else keeps, for the caller to borrow.
func unretained(_ object: AnyObject?) -> OpaquePointer? { object.map { OpaquePointer(Unmanaged.passUnretained($0).toOpaque()) } }
