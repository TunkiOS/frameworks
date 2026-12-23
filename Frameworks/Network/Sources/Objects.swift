import Dispatch
import Foundation
import NetworkPrivate

// What the functions give out are objects of the classes here. The headers know them by the protocols that the classes conform to.
//
// The functions aren't available on every platform the framework is built for, so that they can't be written as implementations of the
// headers' declarations. The tests call them through the headers.

/// An object that the caller releases.
func owned(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passRetained) }

@_cdecl("nw_retain") public func retain(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(object) }
@_cdecl("nw_release") public func release(_ object: UnsafeRawPointer?) { if let object { Unmanaged<AnyObject>.fromOpaque(object).release() } }

/// A value that several threads use.
final class Guarded<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: Value
    init(_ value: Value) { stored = value }
    var value: Value {
        get { lock.withLock { stored } }
        set {
            // What the old value held on to is let go outside the lock: that can call the program.
            let old = lock.withLock { () -> Value in
                let old = stored
                stored = newValue
                return old
            }
            withExtendedLifetime(old) {}
        }
    }
    func access<Result>(_ body: (inout Value) -> Result) -> Result { lock.withLock { body(&stored) } }
}

public typealias CText = UnsafePointer<CChar>

/// A text that lives as long as the object that has it.
final class Text: @unchecked Sendable {
    let string: String
    let pointer: CText
    init(_ string: String) {
        self.string = string
        pointer = CText(strdup(string))
    }
    convenience init?(_ text: CText?) {
        guard let text else { return nil }
        self.init(String(cString: text))
    }
    deinit { free(UnsafeMutablePointer(mutating: pointer)) }
}

/// Text that the caller frees.
func allocated(_ text: String) -> UnsafeMutablePointer<CChar>? { strdup(text) }

extension Array where Element == UInt8 {
    /// The bytes of a dispatch_data_t.
    init(data object: AnyObject?) { self = (object as? DispatchData).map { Array($0) } ?? [] }
    /// A dispatch_data_t with the bytes.
    var dispatchData: AnyObject { withUnsafeBytes { DispatchData(bytes: $0) } as AnyObject }
}

/// Numbers for the descriptions of objects of a kind, as in "C1".
struct Counter {
    private let last = Guarded(0)
    func next() -> Int { last.access { $0 += 1; return $0 } }
}
