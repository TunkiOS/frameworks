#if os(macOS)
import Foundation

// The messages tables, outlines and collection views send their data
// sources and delegates. Many of those answer the methods without declaring
// the protocols, so each message is sent when the object responds to it,
// through the method's own function. Every function returns nil when the
// object is nil or does not respond.

enum TableMessage {
    /// Whether the object answers the selector.
    static func responds(_ receiver: AnyObject?, _ selector: Selector) -> Bool {
        guard let object = receiver as? NSObjectProtocol else { return false }
        return object.responds(to: selector)
    }

    /// The function behind a selector, when the object answers it.
    private static func function<F>(_ receiver: AnyObject?, _ selector: Selector, as type: F.Type) -> (AnyObject, F)? {
        guard let receiver, responds(receiver, selector), let object = receiver as? NSObject else { return nil }
        return (receiver, unsafeBitCast(object.method(for: selector), to: F.self))
    }

    /// (object) -> NSInteger.
    static func integer(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?) -> Int? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?) -> Int
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a) }
    }

    /// (object, object) -> NSInteger.
    static func integer(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?) -> Int? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Int
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a, b) }
    }

    /// (object, NSInteger) -> NSInteger.
    static func integer(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, index: Int) -> Int? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, Int) -> Int
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a, index) }
    }

    /// (object, object) -> id.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?) -> AnyObject? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).flatMap { $0.1($0.0, selector, a, b)?.takeUnretainedValue() }
    }

    /// (object, object, object) -> id.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?, _ c: AnyObject?) -> AnyObject? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).flatMap { $0.1($0.0, selector, a, b, c)?.takeUnretainedValue() }
    }

    /// (object, object, NSInteger) -> id, as tableView:objectValueForTableColumn:row:.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?, row: Int) -> AnyObject? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, Int) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).flatMap { $0.1($0.0, selector, a, b, row)?.takeUnretainedValue() }
    }

    /// (object, NSInteger) -> id, as tableView:rowViewForRow:.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, row: Int) -> AnyObject? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, Int) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).flatMap { $0.1($0.0, selector, a, row)?.takeUnretainedValue() }
    }

    /// (object, NSInteger, object) -> id, as outlineView:child:ofItem:.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, index: Int, _ b: AnyObject?) -> AnyObject? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, Int, AnyObject?) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).flatMap { $0.1($0.0, selector, a, index, b)?.takeUnretainedValue() }
    }

    /// (object, object) -> BOOL.
    static func bool(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?) -> Bool? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> ObjCBool
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a, b).boolValue }
    }

    /// (object, NSInteger) -> BOOL, as tableView:shouldSelectRow:.
    static func bool(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, row: Int) -> Bool? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, Int) -> ObjCBool
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a, row).boolValue }
    }

    /// (object, NSInteger) -> CGFloat, as tableView:heightOfRow:.
    static func float(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, row: Int) -> CGFloat? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, Int) -> CGFloat
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a, row) }
    }

    /// (object, object) -> CGFloat, as outlineView:heightOfRowByItem:.
    static func float(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?) -> CGFloat? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> CGFloat
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, a, b) }
    }

    /// (object) -> void; whether it was sent.
    @discardableResult
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
        guard let (object, call) = function(receiver, selector, as: F.self) else { return false }
        call(object, selector, a)
        return true
    }

    /// (object, object) -> void; whether it was sent.
    @discardableResult
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Void
        guard let (object, call) = function(receiver, selector, as: F.self) else { return false }
        call(object, selector, a, b)
        return true
    }

    /// (object, object, object) -> void; whether it was sent.
    @discardableResult
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?, _ c: AnyObject?) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?) -> Void
        guard let (object, call) = function(receiver, selector, as: F.self) else { return false }
        call(object, selector, a, b, c)
        return true
    }

    /// (object, object, NSInteger) -> void, as tableView:didAddRowView:forRow:; whether it was sent.
    @discardableResult
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?, row: Int) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, Int) -> Void
        guard let (object, call) = function(receiver, selector, as: F.self) else { return false }
        call(object, selector, a, b, row)
        return true
    }

    /// (object, object, object, NSInteger) -> void, as tableView:willDisplayCell:forTableColumn:row:; whether it was sent.
    @discardableResult
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?, _ c: AnyObject?, row: Int) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?, Int) -> Void
        guard let (object, call) = function(receiver, selector, as: F.self) else { return false }
        call(object, selector, a, b, c, row)
        return true
    }

    /// (object, object, object, object) -> void, as outlineView:willDisplayCell:forTableColumn:item:; whether it was sent.
    @discardableResult
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ a: AnyObject?, _ b: AnyObject?, _ c: AnyObject?, _ d: AnyObject?) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?, AnyObject?) -> Void
        guard let (object, call) = function(receiver, selector, as: F.self) else { return false }
        call(object, selector, a, b, c, d)
        return true
    }
}
#endif
