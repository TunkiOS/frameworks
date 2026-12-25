import Foundation
import MetadataPrivate

// Queries. There is no index to ask, so a query finds nothing: it gathers no results and then says that it is
// done, as the system's does for a place that is not indexed.

/// What an MDQueryRef points to.
final class Query: NSObject, @unchecked Sendable {
    let text: String
    let valueLists: [String]
    private(set) var sorting: [String]
    private let lock = NSLock()
    private var state = QueryState()
    private var queue = DispatchQueue.main
    private var sortFlags: [String: UInt32] = [:]
    /// What the caller handed in to shape results, kept and, with no results, never called.
    private var kept: [Any] = []

    init?(text: String?, valueLists: NSArray?, sorting: NSArray?) {
        guard let text, QueryText.isValid(text) else { return nil }
        self.text = text
        self.valueLists = valueLists?.compactMap { $0 as? String } ?? []
        self.sorting = sorting?.compactMap { $0 as? String } ?? []
    }

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { ObjectType.query }

    func change<Result>(_ body: (inout QueryState) -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body(&state)
    }

    func keep(_ thing: Any?) {
        guard let thing else { return }
        lock.lock()
        kept.append(thing)
        lock.unlock()
    }

    func setQueue(_ newQueue: DispatchQueue?) {
        lock.lock()
        queue = newQueue ?? .main
        lock.unlock()
    }

    /// Sorts by other attributes, which must be among those the query was made to sort by.
    func setSorting(_ names: [String]) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard names.allSatisfy(sorting.contains) else { return false }
        sorting = names
        return true
    }

    func setSortFlags(_ flags: UInt32, for name: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard sorting.contains(name) else { return false }
        sortFlags[name] = flags
        return true
    }

    private func tell(_ events: [QueryEvent]) {
        let center = CFNotificationCenterGetLocalCenter()
        let object = Unmanaged.passUnretained(self).toOpaque()
        for event in events {
            switch event {
            case .progress:
                CFNotificationCenterPostNotification(center, CFNotificationName("kMDQueryProgressNotification" as CFString), object, [:] as CFDictionary, true)
            case .finish:
                CFNotificationCenterPostNotification(center, CFNotificationName("kMDQueryDidFinishNotification" as CFString), object, nil, true)
            }
        }
    }

    /// Runs the query: at once when asked to, else from the query's queue after the caller has gone on.
    func execute(synchronous: Bool, wantsUpdates: Bool) -> Bool {
        let wasIdle = change { $0.phase == .idle }
        guard change({ $0.execute(wantsUpdates: wantsUpdates) }) else { return false }
        guard wasIdle else { return true }
        if synchronous {
            tell(change { $0.finishGathering() })
        } else {
            lock.lock()
            let queue = queue
            lock.unlock()
            queue.async { self.tell(self.change { $0.finishGathering() }) }
        }
        return true
    }
}

private let synchronousFlag: UInt = 1, wantsUpdatesFlag: UInt = 4

/// The Core Foundation type of a query.
@_cdecl("MDQueryGetTypeID")
public func queryTypeID() -> CFTypeID { ObjectType.query }

/// A query for an expression, retained, with the attributes whose values it lists and those it sorts by.
/// Nothing for text that is no query.
@_cdecl("MDQueryCreate")
public func createQuery(_ allocator: CFAllocator?, _ text: NSString?, _ valueLists: NSArray?, _ sorting: NSArray?) -> Unmanaged<AnyObject>? {
    Query(text: text as String?, valueLists: valueLists, sorting: sorting).map { .passRetained($0) }
}

/// A query over the results of another. With no results to narrow down, it is a query like any other.
@_cdecl("MDQueryCreateSubset")
public func createSubsetQuery(_ allocator: CFAllocator?, _ parent: AnyObject?, _ text: NSString?, _ valueLists: NSArray?, _ sorting: NSArray?) -> Unmanaged<AnyObject>? {
    guard parent is Query else { return nil }
    return Query(text: text as String?, valueLists: valueLists, sorting: sorting).map { .passRetained($0) }
}

/// A query over given items. The expression is not worked out against them: this query, too, finds nothing.
@_cdecl("MDQueryCreateForItems")
public func createItemsQuery(_ allocator: CFAllocator?, _ text: NSString?, _ valueLists: NSArray?, _ sorting: NSArray?, _ items: NSArray?) -> Unmanaged<AnyObject>? {
    Query(text: text as String?, valueLists: valueLists, sorting: sorting).map { .passRetained($0) }
}

/// The expression a query was made with, retained.
@_cdecl("MDQueryCopyQueryString")
public func copyQueryString(_ reference: AnyObject?) -> Unmanaged<NSString>? {
    (reference as? Query).map { .passRetained($0.text as NSString) }
}

/// The attributes whose values a query lists, in a new array, which is empty when it was made with none.
@_cdecl("MDQueryCopyValueListAttributes")
public func copyValueListAttributes(_ reference: AnyObject?) -> Unmanaged<NSArray>? {
    (reference as? Query).map { .passRetained($0.valueLists as NSArray) }
}

/// The attributes a query sorts by, in a new array, which is empty when it was made with none.
@_cdecl("MDQueryCopySortingAttributes")
public func copySortingAttributes(_ reference: AnyObject?) -> Unmanaged<NSArray>? {
    (reference as? Query).map { .passRetained($0.sorting as NSArray) }
}

/// How often a query tells of what it has gathered.
@_cdecl("MDQueryGetBatchingParameters")
public func batchingParameters(_ reference: AnyObject?) -> MDQueryBatchingParams {
    let batching = (reference as? Query)?.change { $0.batching } ?? BatchingParameters()
    return MDQueryBatchingParams(
        first_max_num: batching.firstMaximumCount, first_max_ms: batching.firstMaximumMilliseconds,
        progress_max_num: batching.progressMaximumCount, progress_max_ms: batching.progressMaximumMilliseconds,
        update_max_num: batching.updateMaximumCount, update_max_ms: batching.updateMaximumMilliseconds)
}

/// Changes how often a query tells of what it has gathered.
@_cdecl("MDQuerySetBatchingParameters")
public func setBatchingParameters(_ reference: AnyObject?, _ parameters: MDQueryBatchingParams) {
    (reference as? Query)?.change {
        $0.batching.firstMaximumCount = parameters.first_max_num
        $0.batching.firstMaximumMilliseconds = parameters.first_max_ms
        $0.batching.progressMaximumCount = parameters.progress_max_num
        $0.batching.progressMaximumMilliseconds = parameters.progress_max_ms
        $0.batching.updateMaximumCount = parameters.update_max_num
        $0.batching.updateMaximumMilliseconds = parameters.update_max_ms
    }
}

/// Keeps the function that would make a query's results.
@_cdecl("MDQuerySetCreateResultFunction")
public func setCreateResultFunction(_ reference: AnyObject?, _ function: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ callbacks: UnsafeRawPointer?) {
    (reference as? Query)?.keep(function)
}

/// Keeps the function that would make the values a query lists.
@_cdecl("MDQuerySetCreateValueFunction")
public func setCreateValueFunction(_ reference: AnyObject?, _ function: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ callbacks: UnsafeRawPointer?) {
    (reference as? Query)?.keep(function)
}

/// Has a query tell of itself from a queue. With none, it tells from the main queue.
@_cdecl("MDQuerySetDispatchQueue")
public func setDispatchQueue(_ reference: AnyObject?, _ queue: DispatchQueue?) {
    (reference as? Query)?.setQueue(queue)
}

/// Bounds how many results a query gathers.
@_cdecl("MDQuerySetMaxCount")
public func setMaximumCount(_ reference: AnyObject?, _ count: Int) {
    (reference as? Query)?.change { $0.maximumCount = count }
}

/// Keeps where a query is to look.
@_cdecl("MDQuerySetSearchScope")
public func setSearchScope(_ reference: AnyObject?, _ directories: NSArray?, _ options: UInt32) {
    (reference as? Query)?.keep(directories)
}

/// Keeps the function that would order a query's results.
@_cdecl("MDQuerySetSortComparator")
public func setSortComparator(_ reference: AnyObject?, _ comparator: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    (reference as? Query)?.keep(comparator)
}

/// Keeps the block that would order a query's results.
@_cdecl("MDQuerySetSortComparatorBlock")
public func setSortComparatorBlock(_ reference: AnyObject?, _ comparator: AnyObject?) {
    (reference as? Query)?.keep(comparator)
}

/// Sets whether results are ordered backwards by an attribute, which must be one the query sorts by.
@_cdecl("MDQuerySetSortOptionFlagsForAttribute")
public func setSortFlags(_ reference: AnyObject?, _ name: NSString?, _ flags: UInt32) -> UInt8 {
    guard let query = reference as? Query, let name else { return 0 }
    return query.setSortFlags(flags, for: name as String) ? 1 : 0
}

/// Orders results by other attributes, which must be among those the query was made to sort by.
@_cdecl("MDQuerySetSortOrder")
public func setSortOrder(_ reference: AnyObject?, _ names: NSArray?) -> UInt8 {
    guard let query = reference as? Query, let names = names as? [String] else { return 0 }
    return query.setSorting(names) ? 1 : 0
}

/// Runs a query. True when it runs afterwards.
// QUIRK: a query that is gathering answers true when it is run again, one that was stopped answers false, and
// nothing is told from inside the call unless it is asked to be synchronous. Observed on macOS 27.0 with a
// query that matches nothing. Pinned by TestQueries in Tests/main.m.
@_cdecl("MDQueryExecute")
public func executeQuery(_ reference: AnyObject?, _ options: UInt) -> UInt8 {
    guard let query = reference as? Query else { return 0 }
    return query.execute(synchronous: options & synchronousFlag != 0, wantsUpdates: options & wantsUpdatesFlag != 0) ? 1 : 0
}

/// Stops a query for good. Its gathering then counts as over.
@_cdecl("MDQueryStop")
public func stopQuery(_ reference: AnyObject?) {
    (reference as? Query)?.change { $0.stop() }
}

/// Holds back a query's updates until they are enabled as often.
@_cdecl("MDQueryDisableUpdates")
public func disableUpdates(_ reference: AnyObject?) {
    (reference as? Query)?.change { $0.disableUpdates() }
}

/// Takes back one call that held a query's updates back.
@_cdecl("MDQueryEnableUpdates")
public func enableUpdates(_ reference: AnyObject?) {
    (reference as? Query)?.change { $0.enableUpdates() }
}

/// Whether a query's gathering is over.
@_cdecl("MDQueryIsGatheringComplete")
public func isGatheringComplete(_ reference: AnyObject?) -> UInt8 {
    (reference as? Query)?.change { $0.isGatheringComplete } == true ? 1 : 0
}

/// How many results a query has: none.
@_cdecl("MDQueryGetResultCount")
public func resultCount(_ reference: AnyObject?) -> Int { 0 }

/// The result at a place. There is none at any.
@_cdecl("MDQueryGetResultAtIndex")
public func result(_ reference: AnyObject?, at index: Int) -> UnsafeRawPointer? { nil }

/// Where a result is among a query's results: -1, since it has none.
@_cdecl("MDQueryGetIndexOfResult")
public func index(_ reference: AnyObject?, ofResult result: UnsafeRawPointer?) -> Int { -1 }

/// An attribute's value for the result at a place. There is no result at any.
@_cdecl("MDQueryGetAttributeValueOfResultAtIndex")
public func attributeValue(_ reference: AnyObject?, _ name: NSString?, at index: Int) -> UnsafeMutableRawPointer? { nil }

/// The different values an attribute has among a query's results, in a new array, which is empty.
@_cdecl("MDQueryCopyValuesOfAttribute")
public func copyValues(_ reference: AnyObject?, _ name: NSString?) -> Unmanaged<NSArray>? {
    reference is Query ? .passRetained(NSArray()) : nil
}

/// How many results have a value for an attribute: none.
@_cdecl("MDQueryGetCountOfResultsWithAttributeValue")
public func resultCount(_ reference: AnyObject?, _ name: NSString?, withValue value: AnyObject?) -> Int { 0 }
