import Foundation
import OSLogPrivate

@objc @implementation
extension OSLogPosition {
    /// Seconds since 1970.
    @nonobjc fileprivate final var time = 0.0

    override init() { super.init() }

    @nonobjc fileprivate static func at(_ time: Double) -> OSLogPosition {
        let position = unsafeDowncast((OSLogPosition.self as NSObject.Type).init(), to: OSLogPosition.self)
        position.time = time
        return position
    }
}

/// Makes the store of a scope, for OSLogStoreFactories.m. An unknown scope has none, and no error says so,
/// as in the system's library.
@_cdecl("OSLogMakeStore")
func makeStore(_ scope: Int, _ error: UnsafeMutablePointer<Unmanaged<NSError>?>?) -> OSLogStore? {
    guard scope == 0 || scope == 1 else { return nil }
    // Only this process's messages are kept, so the system's store can't be read.
    guard scope == 1, Recorder() != nil else {
        error?.pointee = Unmanaged.passRetained(NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError)).autorelease()
        return nil
    }
    return (OSLogStore.self as NSObject.Type).init() as? OSLogStore
}

@objc @implementation
extension OSLogStore {
    /// Reads the entries from a position on, or from it back, that a predicate matches. A predicate that uses
    /// a name entries don't have fails.
    @objc(entriesEnumeratorWithOptions:position:predicate:error:)
    func __entriesEnumerator(options: OSLogEnumerator.Options = [], position: OSLogPosition?, predicate: NSPredicate?) throws -> OSLogEnumerator {
        guard let source = Recorder() else { throw CocoaError(.featureUnsupported) }
        guard predicate.map({ LogRecord.predicateKeys.isSuperset(of: $0.keyPaths) }) ?? true else {
            throw CocoaError(.featureUnsupported)
        }
        return OSLogEnumerator.make(LogCursor(source: source, from: position?.time, reversed: options.contains(.reverse)) { record in
            predicate?.evaluate(with: EntryContents(record).predicateValues) ?? true
        })
    }

    @objc(positionWithDate:)
    func position(date: Date) -> OSLogPosition { .at(date.timeIntervalSince1970) }

    /// The position that long after the newest entry, or after now when there is none. Earlier ones are negative.
    @objc(positionWithTimeIntervalSinceEnd:)
    func position(timeIntervalSinceEnd seconds: TimeInterval) -> OSLogPosition {
        .at((Recorder()?.end ?? Date().timeIntervalSince1970) + seconds)
    }

    @objc(positionWithTimeIntervalSinceLatestBoot:)
    func position(timeIntervalSinceLatestBoot seconds: TimeInterval) -> OSLogPosition {
        var time = timespec()
        clock_gettime(CLOCK_MONOTONIC_RAW, &time)
        return .at(Date().timeIntervalSince1970 - Double(time.tv_sec) - Double(time.tv_nsec) / 1e9 + seconds)
    }
}

/// Holds a cursor: a class laid out for its interface can't hold another module's.
private final class CursorBox {
    var cursor: LogCursor?
}

@objc @implementation
extension OSLogEnumerator {
    @nonobjc private final let box = CursorBox()

    @nonobjc fileprivate static func make(_ cursor: LogCursor) -> OSLogEnumerator {
        let enumerator = unsafeDowncast((OSLogEnumerator.self as NSObject.Type).init(), to: OSLogEnumerator.self)
        enumerator.box.cursor = cursor
        return enumerator
    }

    open override func nextObject() -> Any? {
        guard let record = box.cursor?.next() else { return nil }
        let entry = unsafeDowncast((OSLogEntryLog.self as NSObject.Type).init(), to: OSLogEntryLog.self)
        entry.contents = EntryContents(record)
        return entry
    }
}

private extension NSPredicate {
    /// The names it reads from an entry.
    var keyPaths: Set<String> {
        switch self {
        case let compound as NSCompoundPredicate:
            Set(compound.subpredicates.flatMap { ($0 as? NSPredicate)?.keyPaths ?? [] })
        case let comparison as NSComparisonPredicate:
            comparison.leftExpression.keyPaths.union(comparison.rightExpression.keyPaths)
        default: []
        }
    }
}

private extension NSExpression {
    var keyPaths: Set<String> {
        switch expressionType {
        case .keyPath: [keyPath]
        case .function: Set((arguments ?? []).flatMap(\.keyPaths))
        case .aggregate: Set((collection as? [NSExpression] ?? []).flatMap(\.keyPaths))
        default: []
        }
    }
}
