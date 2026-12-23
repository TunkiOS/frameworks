#if os(macOS)
import AppKitPrivate
import Foundation

/// The keys whose values follow an array controller's selection.
private let selectionKeys = ["selectionIndexes", "selectionIndex", "selectedObjects", "selection", "canRemove",
                             "canSelectNext", "canSelectPrevious"]

/// Watches the arranged objects' keys an array controller arranges by, and
/// has it arrange them again when one changes.
final class RearrangementObserver: NSObject {
    weak var controller: NSArrayController?
    private var watched: [(object: NSObject, key: String)] = []
    private static let context = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

    func watch(_ objects: [Any], keys: [String]) {
        stop()
        for case let object as NSObject in objects {
            for key in keys {
                object.addObserver(self, forKeyPath: key, options: [], context: Self.context)
                watched.append((object, key))
            }
        }
    }

    func stop() {
        for (object, key) in watched { object.removeObserver(self, forKeyPath: key, context: Self.context) }
        watched = []
    }

    deinit { stop() }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?,
                               context: UnsafeMutableRawPointer?) {
        guard context == Self.context else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
            return
        }
        controller?.rearrangeObjects()
    }
}

/// The key paths a predicate compares, in the order they appear.
private func keyPaths(of predicate: NSPredicate?) -> [String] {
    switch predicate {
    case let compound as NSCompoundPredicate:
        return compound.subpredicates.flatMap { keyPaths(of: $0 as? NSPredicate) }
    case let comparison as NSComparisonPredicate:
        return [comparison.leftExpression, comparison.rightExpression].compactMap { $0.expressionType == .keyPath ? $0.keyPath : nil }
    default:
        return []
    }
}

@objc @implementation
extension NSArrayController {
    private var arranged: [AnyObject] = []
    private var arrangedSelectionIndexes: [Int] = []
    /// The selection, kept as its indexes.
    private final var arrangedSelection: ArrangedSelection {
        get { ArrangedSelection(arrangedSelectionIndexes) }
        set { arrangedSelectionIndexes = newValue.indexes }
    }
    private var arrangedSortDescriptors: [NSSortDescriptor] = []
    private var arrangedFilter: NSPredicate?
    private var arrangedAvoidsEmptySelection = true
    private var arrangedPreservesSelection = true
    private var arrangedSelectsInserted = true
    private var arrangedClearsFilter = true
    private var arrangedAutomatically = false
    private var arrangedAlwaysMultiple = false
    private var arrangedObserver: RearrangementObserver?

    /// Makes a controller with no content.
    @objc public override init() { super.init() }

    /// Makes a controller of the array's objects.
    @objc(initWithContent:) public override init(content: Any?) { super.init(content: content) }

    /// Makes a controller from an archive: its selection settings and sort descriptors.
    @objc public required init?(coder: NSCoder) {
        super.init(coder: coder)
        // A setting the archive leaves out is off.
        arrangedAvoidsEmptySelection = coder.decodeBool(forKey: "NSAvoidsEmptySelection")
        arrangedPreservesSelection = coder.decodeBool(forKey: "NSPreservesSelection")
        arrangedSelectsInserted = coder.decodeBool(forKey: "NSSelectsInsertedObjects")
        arrangedClearsFilter = coder.decodeBool(forKey: "NSClearsFilterPredicateOnInsertion")
        arrangedAlwaysMultiple = coder.decodeBool(forKey: "NSAlwaysUsesMultipleValuesMarker")
        arrangedAutomatically = coder.decodeBool(forKey: "NSAutomaticallyRearrangesObjects")
        arrangedFilter = coder.decodeObject(forKey: "NSPredicate") as? NSPredicate
        arrangedSortDescriptors = coder.decodeObject(forKey: "NSSortDescriptors") as? [NSSortDescriptor] ?? []
    }

    /// Archives the selection settings and sort descriptors.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        for (setting, key) in [(arrangedAvoidsEmptySelection, "NSAvoidsEmptySelection"), (arrangedPreservesSelection, "NSPreservesSelection"),
                               (arrangedSelectsInserted, "NSSelectsInsertedObjects"), (arrangedClearsFilter, "NSClearsFilterPredicateOnInsertion"),
                               (arrangedAlwaysMultiple, "NSAlwaysUsesMultipleValuesMarker"),
                               (arrangedAutomatically, "NSAutomaticallyRearrangesObjects")] where setting {
            coder.encode(true, forKey: key)
        }
        coder.encodePresent(arrangedFilter, forKey: "NSPredicate")
        if !arrangedSortDescriptors.isEmpty { coder.encode(arrangedSortDescriptors, forKey: "NSSortDescriptors") }
    }

    /// Observers of the arrangement and the selection are told by the controller itself.
    @objc public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        key == "arrangedObjects" || selectionKeys.contains(key) ? false : super.automaticallyNotifiesObservers(forKey: key)
    }

    /// Nothing depends on the content but through the arrangement.
    @objc public override class func keyPathsForValuesAffectingValue(forKey key: String) -> Set<String> {
        selectionKeys.contains(key) ? [] : super.keyPathsForValuesAffectingValue(forKey: key)
    }

    /// The content's objects as a list: an array's, a set's, or the one object.
    private var contentObjects: [AnyObject] {
        switch super.content {
        case nil: return []
        case let array as NSArray: return array.map { $0 as AnyObject }
        case let set as NSSet: return set.allObjects.map { $0 as AnyObject }
        case let object?: return [object as AnyObject]
        }
    }

    /// The content; an empty array when there is none.
    /// QUIRK: an array controller with no content reports an empty array, also after content is set to nil; observed on macOS 27.0.1 with NSArrayController.content, pinned by BindingTests.
    @objc public override var content: Any? {
        get { super.content ?? NSArray() }
        set {
            super.content = newValue
            arrange(avoidingEmpty: true)
        }
    }

    /// Replaces the content's objects without arranging them again.
    private func replaceContent(_ objects: [AnyObject]) {
        willChangeValue(forKey: "content")
        super.content = NSMutableArray(array: objects)
        didChangeValue(forKey: "content")
    }

    /// Tells observers of the keys around a change.
    private func telling(_ keys: [String], _ change: () -> Void) {
        for key in keys { willChangeValue(forKey: key) }
        change()
        for key in keys.reversed() { didChangeValue(forKey: key) }
    }

    /// Filters and sorts the content again, keeping the selected objects if the controller preserves its selection.
    @objc func rearrangeObjects() { arrange(avoidingEmpty: false) }

    private func arrange(avoidingEmpty: Bool) {
        let objects = arrange(contentObjects).map { $0 as AnyObject }
        telling(["arrangedObjects"] + selectionKeys) {
            let old = arranged
            arranged = objects
            arrangedSelection.rearrange(from: old.map(ObjectIdentifier.init), to: objects.map(ObjectIdentifier.init),
                                        preserving: arrangedPreservesSelection)
            if avoidingEmpty { arrangedSelection.avoidEmpty(count: objects.count, avoiding: arrangedAvoidsEmptySelection) }
        }
        watchArrangementKeys()
    }

    /// Watches the keys the objects are arranged by, when arranging is automatic.
    private func watchArrangementKeys() {
        guard arrangedAutomatically, let keys = automaticRearrangementKeyPaths, !keys.isEmpty else {
            arrangedObserver?.stop()
            return
        }
        if arrangedObserver == nil {
            let observer = RearrangementObserver()
            observer.controller = self
            arrangedObserver = observer
        }
        arrangedObserver?.watch(contentObjects, keys: keys)
    }

    /// Whether a change of a key the objects are arranged by arranges them again.
    @objc var automaticallyRearrangesObjects: Bool {
        get { arrangedAutomatically }
        set {
            arrangedAutomatically = newValue
            watchArrangementKeys()
        }
    }

    /// The sort keys and the filter's keys, when arranging is automatic.
    /// QUIRK: the keys are those of the sort descriptors when the controller arranges automatically, and nil otherwise; observed on macOS 27.0.1 with NSArrayController.automaticRearrangementKeyPaths, pinned by BindingTests.
    @objc var automaticRearrangementKeyPaths: [String]? {
        guard arrangedAutomatically else { return nil }
        var keys: [String] = []
        for key in arrangedSortDescriptors.compactMap(\.key) + keyPaths(of: arrangedFilter) where !keys.contains(key) {
            keys.append(key)
        }
        return keys
    }

    /// Arranges the objects again by the changed criteria.
    @objc func didChangeArrangementCriteria() { rearrangeObjects() }

    /// The sort descriptors; setting them arranges the objects again.
    @objc var sortDescriptors: [NSSortDescriptor] {
        get { arrangedSortDescriptors }
        set {
            arrangedSortDescriptors = newValue
            rearrangeObjects()
        }
    }

    /// The filter; setting it arranges the objects again.
    @objc var filterPredicate: NSPredicate? {
        get { arrangedFilter }
        set {
            arrangedFilter = newValue
            rearrangeObjects()
        }
    }

    /// Whether adding objects clears the filter; yes by default.
    @objc var clearsFilterPredicateOnInsertion: Bool {
        get { arrangedClearsFilter }
        set { arrangedClearsFilter = newValue }
    }

    /// The objects that pass the filter, sorted.
    @objc(arrangeObjects:) func arrange(_ objects: [Any]) -> [Any] {
        var result = objects as NSArray
        if let arrangedFilter { result = result.filtered(using: arrangedFilter) as NSArray }
        if !arrangedSortDescriptors.isEmpty { result = result.sortedArray(using: arrangedSortDescriptors) as NSArray }
        return result as? [Any] ?? []
    }

    /// The arranged objects.
    @objc var arrangedObjects: Any { arranged as NSArray }

    /// Whether new content selects its first object; yes by default.
    @objc var avoidsEmptySelection: Bool {
        get { arrangedAvoidsEmptySelection }
        set { arrangedAvoidsEmptySelection = newValue }
    }

    /// Whether arranging keeps the selected objects; yes by default.
    @objc var preservesSelection: Bool {
        get { arrangedPreservesSelection }
        set { arrangedPreservesSelection = newValue }
    }

    /// Whether added objects become the selection; yes by default.
    @objc var selectsInsertedObjects: Bool {
        get { arrangedSelectsInserted }
        set { arrangedSelectsInserted = newValue }
    }

    /// Whether several equal values still read as several.
    @objc var alwaysUsesMultipleValuesMarker: Bool {
        get { arrangedAlwaysMultiple }
        set { arrangedAlwaysMultiple = newValue }
    }

    /// Changes the selection, observers hearing of it.
    private final func changeSelection(_ change: (inout ArrangedSelection) -> Void) {
        var next = arrangedSelection
        change(&next)
        guard next != arrangedSelection else { return }
        telling(selectionKeys) { arrangedSelection = next }
    }

    /// Selects the arranged objects at the indexes, ignoring those past the end.
    @objc(setSelectionIndexes:) func setSelectionIndexes(_ indexes: IndexSet) -> Bool {
        changeSelection { $0.select(Array(indexes), count: arranged.count) }
        return true
    }

    /// The selected indexes.
    @objc var selectionIndexes: IndexSet { IndexSet(arrangedSelection.indexes) }

    /// Selects the object at the index alone; an index past the end selects nothing.
    @objc(setSelectionIndex:) func setSelectionIndex(_ index: UInt) -> Bool {
        changeSelection { $0.select(index > UInt(Int.max) ? [] : [Int(index)], count: arranged.count) }
        return true
    }

    /// The first selected index, or NSNotFound.
    @objc var selectionIndex: UInt { arrangedSelection.first.map(UInt.init) ?? UInt(NSNotFound) }

    /// Adds the indexes to the selection.
    @objc(addSelectionIndexes:) func addSelectionIndexes(_ indexes: IndexSet) -> Bool {
        changeSelection { $0.add(Array(indexes), count: arranged.count) }
        return true
    }

    /// Takes the indexes out of the selection.
    @objc(removeSelectionIndexes:) func removeSelectionIndexes(_ indexes: IndexSet) -> Bool {
        changeSelection { $0.remove(Array(indexes)) }
        return true
    }

    /// The indexes of the arranged objects that are among the objects.
    private func indexes(of objects: [Any]) -> [Int] {
        let wanted = Set(objects.map { ObjectIdentifier($0 as AnyObject) })
        return arranged.indices.filter { wanted.contains(ObjectIdentifier(arranged[$0])) }
    }

    /// Selects the arranged objects among those given.
    @objc(setSelectedObjects:) func setSelectedObjects(_ objects: [Any]) -> Bool {
        let found = indexes(of: objects)
        changeSelection { $0.select(found, count: arranged.count) }
        return true
    }

    /// Adds the objects to the selection.
    @objc(addSelectedObjects:) func addSelectedObjects(_ objects: [Any]) -> Bool {
        let found = indexes(of: objects)
        changeSelection { $0.add(found, count: arranged.count) }
        return true
    }

    /// Takes the objects out of the selection.
    @objc(removeSelectedObjects:) func removeSelectedObjects(_ objects: [Any]) -> Bool {
        let found = indexes(of: objects)
        changeSelection { $0.remove(found) }
        return true
    }

    /// The selected objects, in arranged order.
    @objc public override var selectedObjects: [Any] { arrangedSelection.indexes.map { arranged[$0] } }

    /// Whether there is a selection to remove.
    @objc public override var canRemove: Bool { isEditable && !arrangedSelection.indexes.isEmpty }

    /// Adds a new object once the current event is handled.
    @objc(insert:) func insert(_ sender: Any?) { add(sender) }

    /// Whether objects can be inserted: when the controller is editable.
    @objc var canInsert: Bool { isEditable }

    /// Moves the selection on, once the current event is handled.
    /// QUIRK: the selection moves on the next pass of the run loop; observed on macOS 27.0.1 with NSArrayController's -selectNext: and -selectPrevious:, pinned by BindingTests.
    @objc(selectNext:) func selectNext(_ sender: Any?) {
        RunLoop.current.perform(inModes: [.common]) { [weak self] in
            guard let self else { return }
            self.changeSelection { $0.selectNext(count: self.arranged.count) }
        }
    }

    /// Moves the selection back, once the current event is handled.
    @objc(selectPrevious:) func selectPrevious(_ sender: Any?) {
        RunLoop.current.perform(inModes: [.common]) { [weak self] in
            guard let self else { return }
            self.changeSelection { $0.selectPrevious(count: self.arranged.count) }
        }
    }

    /// Whether the selection can move on.
    @objc var canSelectNext: Bool { arrangedSelection.canSelectNext(count: arranged.count) }

    /// Whether the selection can move back.
    @objc var canSelectPrevious: Bool { arrangedSelection.canSelectPrevious(count: arranged.count) }

    /// Adds the object at the end of the content and of the arranged objects, clearing the filter first if the controller does.
    /// QUIRK: an added object goes at the end of the arranged objects without sorting them; observed on macOS 27.0.1 with NSArrayController's -addObject: after setting sort descriptors, pinned by BindingTests.
    @objc(addObject:) public override func addObject(_ object: Any) { add(contentsOf: [object]) }

    /// Adds the objects at the end of the content and of the arranged objects.
    @objc(addObjects:) func add(contentsOf objects: [Any]) {
        insert(objects, at: nil)
    }

    /// Adds the object to the content and puts it at the index of the arranged objects.
    /// QUIRK: the object is put at the end of the content and at the index of the arranged objects; observed on macOS 27.0.1 with NSArrayController's -insertObject:atArrangedObjectIndex:, pinned by BindingTests.
    @objc(insertObject:atArrangedObjectIndex:) func insert(_ object: Any, atArrangedObjectIndex index: UInt) {
        insert([object], at: [Int(min(index, UInt(arranged.count)))])
    }

    /// Adds the objects to the content and puts them at the indexes of the arranged objects.
    @objc(insertObjects:atArrangedObjectIndexes:) func insert(contentsOf objects: [Any], atArrangedObjectIndexes indexes: IndexSet) {
        insert(objects, at: Array(indexes))
    }

    /// Adds the objects to the content and puts them at the arranged indexes, or at the end when there are none.
    private func insert(_ objects: [Any], at positions: [Int]?) {
        guard !objects.isEmpty else { return }
        if arrangedClearsFilter, arrangedFilter != nil { filterPredicate = nil }
        let positions = positions ?? Array(arranged.count..<(arranged.count + objects.count))
        let added = objects.map { $0 as AnyObject }
        replaceContent(contentObjects + added)
        telling(["arrangedObjects"] + selectionKeys) {
            var placed: [Int] = []
            for (object, position) in zip(added, positions) {
                let at = max(0, min(position, arranged.count))
                arranged.insert(object, at: at)
                placed.append(at)
            }
            arrangedSelection.insert(at: placed, selectingInserted: arrangedSelectsInserted)
        }
        watchArrangementKeys()
    }

    /// Removes the arranged object at the index from the content.
    @objc(removeObjectAtArrangedObjectIndex:) func remove(atArrangedObjectIndex index: UInt) {
        guard index < UInt(arranged.count) else { return }
        remove(atArrangedObjectIndexes: IndexSet(integer: Int(index)))
    }

    /// Removes the arranged objects at the indexes from the content.
    @objc(removeObjectsAtArrangedObjectIndexes:) func remove(atArrangedObjectIndexes indexes: IndexSet) {
        let valid = indexes.filter { $0 < arranged.count }
        removeFromContent(valid.map { arranged[$0] }, arrangedIndexes: Array(valid))
    }

    /// Removes the object from the content.
    @objc(removeObject:) public override func removeObject(_ object: Any) { remove(contentsOf: [object]) }

    /// Removes the objects from the content.
    @objc(removeObjects:) func remove(contentsOf objects: [Any]) {
        removeFromContent(objects.map { $0 as AnyObject }, arrangedIndexes: indexes(of: objects))
    }

    private func removeFromContent(_ objects: [AnyObject], arrangedIndexes: [Int]) {
        let gone = Set(objects.map(ObjectIdentifier.init))
        guard !gone.isEmpty else { return }
        replaceContent(contentObjects.filter { !gone.contains(ObjectIdentifier($0)) })
        telling(["arrangedObjects"] + selectionKeys) {
            let removed = Set(arrangedIndexes)
            arranged = arranged.indices.filter { !removed.contains($0) }.map { arranged[$0] }
            arrangedSelection.remove(at: arrangedIndexes, count: arranged.count, avoiding: arrangedAvoidsEmptySelection)
        }
        watchArrangementKeys()
    }

    /// Removes the selected objects at once.
    /// Adds a new object once the current event is handled, as any controller does.
    @objc(add:) public override func add(_ sender: Any?) { super.add(sender) }

    @objc(remove:) public override func remove(_ sender: Any?) {
        remove(atArrangedObjectIndexes: IndexSet(arrangedSelection.indexes))
    }

    /// Makes a new object the content's only object.
    @objc public override func prepareContent() { content = NSMutableArray(object: newObject()) }
}
#endif
