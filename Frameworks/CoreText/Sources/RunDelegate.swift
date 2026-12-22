import CoreGraphics
@_exported import CoreText
import CoreTextPrivate
import Foundation

/// What a CTRunDelegateRef is to: a program's functions, that say how much room characters take.
final class NativeRunDelegate: NSObject {
    private let callbacks: CTRunDelegateCallbacks
    let context: UnsafeMutableRawPointer?

    init(_ callbacks: CTRunDelegateCallbacks, context: UnsafeMutableRawPointer?) { (self.callbacks, self.context) = (callbacks, context) }

    deinit { call(callbacks.dealloc) { $0($1) } }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.runDelegate }

    // A context may be null, though the functions' types say otherwise.
    private func call<Function, Result>(_ function: Function?, _ body: (Function, UnsafeMutableRawPointer) -> Result) -> Result? {
        function.map { body($0, unsafeBitCast(context, to: UnsafeMutableRawPointer.self)) }
    }

    /// The room a character takes.
    func measure() -> (width: Double, metrics: TextMetrics) {
        (call(callbacks.getWidth) { $0($1) } ?? 0,
         TextMetrics(ascent: call(callbacks.getAscent) { $0($1) } ?? 0, descent: call(callbacks.getDescent) { $0($1) } ?? 0))
    }
}

/// The type of run delegates.
@c(CTRunDelegateGetTypeID)
public func runDelegateTypeID() -> UInt { NativeTextTypeID.runDelegate }

/// Makes a run delegate of a program's functions, which are each given a value of its own.
@c(CTRunDelegateCreate)
public func createRunDelegate(_ callbacks: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> OpaquePointer? {
    callbacks.flatMap { retained(NativeRunDelegate($0.load(as: CTRunDelegateCallbacks.self), context: context)) }
}

/// The value the functions are given.
@c(CTRunDelegateGetRefCon)
public func runDelegateContext(_ delegate: OpaquePointer?) -> UnsafeMutableRawPointer? { object(delegate, as: NativeRunDelegate.self)?.context }
