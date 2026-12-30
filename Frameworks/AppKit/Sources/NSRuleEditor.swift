#if os(macOS)
import Foundation

// A rule editor keeps its rows as a tree: each row has a type, a path of
// criteria, the value shown for each criterion and its subrows. Rows are
// numbered in the order they are shown, a parent before its subrows. The
// criteria come from a source: the delegate for a plain rule editor, the row
// templates for a predicate editor. After every change the editor builds its
// predicate again, sizes itself to its rows, lays out their views and tells
// its delegate and observers.

/// One row of a rule editor.
final class RuleRow {
    var type: NSRuleEditor.RowType
    var criteria: [Any]
    var displayValues: [Any]
    weak var parent: RuleRow?
    var subrows: [RuleRow] = []

    init(type: NSRuleEditor.RowType, criteria: [Any], displayValues: [Any]) {
        self.type = type
        self.criteria = criteria
        self.displayValues = displayValues
    }

    /// The row and its subrows, in the order they are shown.
    var flattened: [RuleRow] { [self] + subrows.flatMap(\.flattened) }
    /// How deep the row is nested.
    var depth: Int { parent.map { $0.depth + 1 } ?? 0 }
}

/// Where a rule editor's criteria, display values and predicate come from.
protocol RuleCriteriaSource: AnyObject {
    /// The criteria that may follow a criterion, or begin a row for nil.
    func children(of criterion: Any?, type: NSRuleEditor.RowType, in editor: NSRuleEditor) -> [Any]
    /// The value shown for a criterion in a row.
    func displayValue(for criterion: Any, row: Int, in editor: NSRuleEditor) -> Any
    /// The predicate of all the rows.
    func predicate(in editor: NSRuleEditor) -> NSPredicate?
}

/// The criteria a plain rule editor's delegate gives.
final class DelegateCriteria: RuleCriteriaSource {
    func children(of criterion: Any?, type: NSRuleEditor.RowType, in editor: NSRuleEditor) -> [Any] {
        guard let delegate = editor.delegate else { return [] }
        let count = delegate.ruleEditor(editor, numberOfChildrenForCriterion: criterion, with: type)
        return (0..<max(count, 0)).map { delegate.ruleEditor(editor, child: $0, forCriterion: criterion, with: type) }
    }

    /// QUIRK: a value that is not a string, menu item or view raises NSGenericException; observed on macOS 27.0.1 through ruleEditor:displayValueForCriterion:inRow:, pinned by RuleEditorTests.
    func displayValue(for criterion: Any, row: Int, in editor: NSRuleEditor) -> Any {
        guard let value = editor.delegate?.ruleEditor(editor, displayValueForCriterion: criterion, inRow: row) else { return "" }
        guard value is NSString || value is NSMenuItem || value is NSView else {
            NSException(name: .genericException, reason: "A rule editor shows strings, menu items and views, not \(Swift.type(of: value))").raise()
            return ""
        }
        return value
    }

    /// QUIRK: several rows at the top level are joined by "or"; observed on macOS 27.0.1 through NSRuleEditor.predicate in the list nesting mode, pinned by RuleEditorTests.
    func predicate(in editor: NSRuleEditor) -> NSPredicate? {
        let roots = editor.subrowIndexes(forRow: -1).compactMap { editor.predicate(forRow: $0) }
        switch roots.count {
        case 0: return nil
        case 1: return roots[0]
        default: return NSCompoundPredicate(orPredicateWithSubpredicates: roots)
        }
    }
}

/// The state of a rule editor.
final class RuleEditorState {
    var roots: [RuleRow] = []
    var selected: [RuleRow] = []
    var nesting: NSRuleEditor.NestingMode = .compound
    var rowHeight: CGFloat = 32
    var editable = true
    var canRemoveAll = true
    var predicate: NSPredicate?
    var formattingFile: String?
    var formatting: [String: String]?
    var rowClass: AnyClass = NSMutableDictionary.self
    var rowTypeKeyPath = "rowType"
    var subrowsKeyPath = "subrows"
    var criteriaKeyPath = "criteria"
    var displayValuesKeyPath = "displayValues"
    var source: RuleCriteriaSource = DelegateCriteria()
    let container = RuleRowsView(frame: .zero)

    /// Every row, in the order shown.
    var rows: [RuleRow] { roots.flatMap(\.flattened) }
}

/// The view the rows are laid out in, top to bottom.
final class RuleRowsView: NSView {
    override var isFlipped: Bool { true }
}

@objc @implementation
extension NSRuleEditor {
    private final let ruleState = RuleEditorState()

    /// A rule editor with no rows.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        attachContainer()
    }

    /// A rule editor read from an archive, with no rows.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        attachContainer()
    }

    /// The criteria source.
    @objc weak var delegate: (any NSRuleEditorDelegate)?

    /// The strings file the formatting is read from.
    /// QUIRK: setting a name reads that strings file from the main bundle into the formatting dictionary, which is empty when there is no such file; observed on macOS 27.0.1 through NSRuleEditor.formattingStringsFilename, pinned by RuleEditorTests.
    @objc var formattingStringsFilename: String? {
        get { ruleState.formattingFile }
        set {
            ruleState.formattingFile = newValue
            guard let newValue else { ruleState.formatting = nil; return }
            let path = Bundle.main.path(forResource: newValue, ofType: "strings")
            ruleState.formatting = path.flatMap { NSDictionary(contentsOfFile: $0) as? [String: String] } ?? [:]
        }
    }
    /// The wording of rows.
    @objc var formattingDictionary: [String: String]? {
        get { ruleState.formatting }
        set { ruleState.formatting = newValue; ruleState.formattingFile = nil }
    }

    /// Checks each row's criteria against the source again; a row whose path is no longer offered takes a new one.
    /// QUIRK: the new path is chosen as for a new row, from the rows above it of its type; observed on macOS 27.0.1 through reloadCriteria, pinned by RuleEditorTests.
    @objc func reloadCriteria() {
        let rows = ruleState.rows
        for (index, row) in rows.enumerated() where !isOffered(row) {
            let path = RuleEditorPaths.newPath(for: row.type, row: index, existing: rows[..<index].filter { $0.type == row.type }, editor: self, source: ruleState.source)
            row.criteria = path.criteria
            row.displayValues = path.values
        }
        rowsDidChange()
    }

    /// The nesting mode; compound unless set.
    @objc var nestingMode: NSRuleEditor.NestingMode {
        get { ruleState.nesting }
        set { ruleState.nesting = newValue }
    }
    /// The row height; 32 unless set.
    @objc var rowHeight: CGFloat {
        get { ruleState.rowHeight }
        set { ruleState.rowHeight = newValue; layOutRows() }
    }
    /// Whether the user can change the rows.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { ruleState.editable }
        set { ruleState.editable = newValue; layOutRows() }
    }
    /// Whether the user can remove the last row.
    @objc var canRemoveAllRows: Bool {
        get { ruleState.canRemoveAll }
        set { ruleState.canRemoveAll = newValue; layOutRows() }
    }
    /// The predicate built at the last change.
    @objc var predicate: NSPredicate? { ruleState.predicate }
    /// Builds the predicate again.
    @objc func reloadPredicate() { ruleState.predicate = ruleState.source.predicate(in: self) }

    /// The row's predicate from the parts the delegate gives for its criteria: a compound of its subrows' predicates, or a comparison.
    /// QUIRK: a compound row without subrows, and a row whose parts do not make a comparison, have no predicate and are left out of their parent's; observed on macOS 27.0.1 through NSRuleEditor.predicate, pinned by RuleEditorTests.
    @objc(predicateForRow:) func predicate(forRow row: Int) -> NSPredicate? {
        let entry = checkedRow(row)
        guard let delegate, delegate.responds(to: #selector(NSRuleEditorDelegate.ruleEditor(_:predicatePartsForCriterion:withDisplayValue:inRow:))) else { return nil }
        var parts: [NSRuleEditor.PredicatePartKey: Any] = [:]
        var options: UInt = 0
        for (position, criterion) in entry.criteria.enumerated() {
            let value = position < entry.displayValues.count ? entry.displayValues[position] : ""
            guard let given = delegate.ruleEditor?(self, predicatePartsForCriterion: criterion, withDisplayValue: value, inRow: row) else { continue }
            for (key, part) in given {
                if key == .options { options |= (part as? NSNumber)?.uintValue ?? 0 } else { parts[key] = part }
            }
        }
        if let compound = (parts[.compoundType] as? NSNumber).flatMap({ NSCompoundPredicate.LogicalType(rawValue: $0.uintValue) }) {
            let subpredicates = subrowIndexes(forRow: row).compactMap { predicate(forRow: $0) }
            return subpredicates.isEmpty ? nil : NSCompoundPredicate(type: compound, subpredicates: subpredicates)
        }
        guard let left = parts[.leftExpression] as? NSExpression, let right = parts[.rightExpression] as? NSExpression else { return nil }
        if let selector = parts[.customSelector] as? String {
            return NSComparisonPredicate(leftExpression: left, rightExpression: right, customSelector: NSSelectorFromString(selector))
        }
        guard let type = (parts[.operatorType] as? NSNumber).flatMap({ NSComparisonPredicate.Operator(rawValue: $0.uintValue) }) else { return nil }
        let modifier = (parts[.comparisonModifier] as? NSNumber).flatMap { NSComparisonPredicate.Modifier(rawValue: $0.uintValue) } ?? .direct
        return NSComparisonPredicate(leftExpression: left, rightExpression: right, modifier: modifier, type: type, options: NSComparisonPredicate.Options(rawValue: options))
    }

    /// The number of rows.
    @objc var numberOfRows: Int { ruleState.rows.count }
    /// The indexes of the row's direct subrows, or of the top-level rows for -1.
    @objc(subrowIndexesForRow:) func subrowIndexes(forRow rowIndex: Int) -> IndexSet {
        let rows = ruleState.rows
        let children = rowIndex == -1 ? ruleState.roots : checkedRow(rowIndex).subrows
        return IndexSet(children.compactMap { child in rows.firstIndex { $0 === child } })
    }
    /// The row's criteria.
    @objc(criteriaForRow:) func criteria(forRow row: Int) -> [Any] { checkedRow(row).criteria }
    /// The row's display values.
    @objc(displayValuesForRow:) func displayValues(forRow row: Int) -> [Any] { checkedRow(row).displayValues }
    /// The row showing the object itself.
    /// QUIRK: string values are never found, only views and menu items; observed on macOS 27.0.1 through rowForDisplayValue:, pinned by RuleEditorTests.
    @objc(rowForDisplayValue:) func row(forDisplayValue displayValue: Any) -> Int {
        let target = displayValue as AnyObject
        for (index, row) in ruleState.rows.enumerated()
        where row.displayValues.contains(where: { !($0 is NSString) && ($0 as AnyObject) === target }) {
            return index
        }
        return NSNotFound
    }
    /// The row's type.
    @objc(rowTypeForRow:) func rowType(forRow rowIndex: Int) -> NSRuleEditor.RowType { checkedRow(rowIndex).type }
    /// The row's parent, or -1.
    @objc(parentRowForRow:) func parentRow(forRow rowIndex: Int) -> Int {
        guard let parent = checkedRow(rowIndex).parent else { return -1 }
        return ruleState.rows.firstIndex { $0 === parent } ?? -1
    }

    /// Adds a row at the end.
    /// QUIRK: in the single mode a second row is not added; in the compound and simple modes an empty editor gets a compound row and a simple row under it, and later rows go under the first top-level row. Observed on macOS 27.0.1 through addRow:, pinned by RuleEditorTests.
    @objc(addRow:) func addRow(_ sender: Any?) {
        let count = numberOfRows
        switch ruleState.nesting {
        case .single:
            if count == 0 { insertRow(at: 0, with: .simple, asSubrowOfRow: -1, animate: false) }
        case .list:
            insertRow(at: count, with: .simple, asSubrowOfRow: -1, animate: false)
        default:
            if count == 0 {
                insertRow(at: 0, with: .compound, asSubrowOfRow: -1, animate: false)
                insertRow(at: 1, with: .simple, asSubrowOfRow: 0, animate: false)
            } else if let first = ruleState.roots.first, first.type == .compound {
                insertRow(at: count, with: .simple, asSubrowOfRow: 0, animate: false)
            } else {
                insertRow(at: count, with: .simple, asSubrowOfRow: -1, animate: false)
            }
        }
    }

    /// Inserts a row; its criteria are the next ones not used by a row of its type.
    /// QUIRK: a row at its parent's own index becomes the parent's first subrow, and simple rows can be parents too; observed on macOS 27.0.1 through insertRowAtIndex:withType:asSubrowOfRow:animate:, pinned by RuleEditorTests.
    /// QUIRK: a new row takes, at each level, the first criterion after the one the last row of its type took there that still leads to a path no row uses, passing over criteria shown as menu items; with every path used it takes the first criteria. Observed on macOS 27.0.1 through insertRowAtIndex:withType:asSubrowOfRow:animate:, pinned by RuleEditorTests.
    @objc(insertRowAtIndex:withType:asSubrowOfRow:animate:)
    func insertRow(at rowIndex: Int, with rowType: NSRuleEditor.RowType, asSubrowOfRow parentRow: Int, animate shouldAnimate: Bool) {
        let rows = ruleState.rows
        if ruleState.nesting == .single, !rows.isEmpty {
            NSException(name: .invalidArgumentException, reason: "Single nesting mode forbids multiple rows").raise()
        }
        let rowIndex = parentRow >= 0 && rowIndex == parentRow ? rowIndex + 1 : rowIndex
        if rowIndex > rows.count || rowIndex < 0 {
            NSException(name: .invalidArgumentException, reason: "newRowIndex (\(rowIndex)) is greater than number of rows (\(rows.count))").raise()
        }
        var parent: RuleRow?
        if parentRow >= 0 {
            guard parentRow < rows.count else {
                NSException(name: .rangeException, reason: "parent row (\(parentRow)) is beyond the \(rows.count) rows").raise()
                return
            }
            if rowIndex <= parentRow {
                NSException(name: .invalidArgumentException, reason: "newRowIndex (\(rowIndex)) is less than its parent row (\(parentRow))").raise()
            }
            parent = rows[parentRow]
            if rowIndex > parentRow + parent!.flattened.count {
                NSException(name: .invalidArgumentException, reason: "newRowIndex (\(rowIndex)) is past the subrows of its parent row (\(parentRow))").raise()
            }
        }
        let path = RuleEditorPaths.newPath(for: rowType, row: rowIndex, existing: rows.filter { $0.type == rowType }, editor: self, source: ruleState.source)
        let row = RuleRow(type: rowType, criteria: path.criteria, displayValues: path.values)
        row.parent = parent
        let siblings = parent?.subrows ?? ruleState.roots
        let position = siblings.firstIndex { sibling in (rows.firstIndex { $0 === sibling } ?? 0) >= rowIndex } ?? siblings.count
        if let parent { parent.subrows.insert(row, at: position) } else { ruleState.roots.insert(row, at: position) }
        rowsDidChange()
    }

    /// Sets the row's criteria and display values.
    @objc(setCriteria:andDisplayValues:forRowAtIndex:) func setCriteria(_ criteria: [Any], andDisplayValues values: [Any], forRowAt rowIndex: Int) {
        let row = checkedRow(rowIndex)
        row.criteria = criteria
        row.displayValues = values
        rowsDidChange()
    }

    /// Removes the row and its subrows.
    @objc(removeRowAtIndex:) func removeRow(at rowIndex: Int) {
        let count = numberOfRows
        guard rowIndex >= 0, rowIndex < count else {
            NSException(name: .rangeException, reason: "removeRowAtIndex: \(rowIndex) called with \(count) rows").raise()
            return
        }
        removeRows(at: IndexSet(integer: rowIndex), includeSubrows: true)
    }

    /// Removes the rows; subrows not removed move up into the removed row's place.
    @objc(removeRowsAtIndexes:includeSubrows:) func removeRows(at rowIndexes: IndexSet, includeSubrows: Bool) {
        let rows = ruleState.rows
        if let last = rowIndexes.last, last >= rows.count {
            NSException(name: .rangeException, reason: "row index \(last) is beyond the \(rows.count) rows").raise()
        }
        let doomed = rowIndexes.map { rows[$0] }
        for row in doomed.reversed() {
            let kept = includeSubrows ? [] : row.subrows
            for child in kept { child.parent = row.parent }
            if let parent = row.parent {
                guard let position = parent.subrows.firstIndex(where: { $0 === row }) else { continue }
                parent.subrows.replaceSubrange(position...position, with: kept)
            } else if let position = ruleState.roots.firstIndex(where: { $0 === row }) {
                ruleState.roots.replaceSubrange(position...position, with: kept)
            }
        }
        let remaining = ruleState.rows
        ruleState.selected.removeAll { selected in !remaining.contains { $0 === selected } }
        rowsDidChange()
    }

    /// The selected rows.
    @objc var selectedRowIndexes: IndexSet {
        let rows = ruleState.rows
        return IndexSet(ruleState.selected.compactMap { selected in rows.firstIndex { $0 === selected } })
    }
    /// Selects the rows.
    @objc(selectRowIndexes:byExtendingSelection:) func selectRowIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) {
        let rows = ruleState.rows
        let chosen = indexes.filter { $0 >= 0 && $0 < rows.count }.map { rows[$0] }
        if !extend { ruleState.selected = [] }
        for row in chosen where !ruleState.selected.contains(where: { $0 === row }) { ruleState.selected.append(row) }
        layOutRows()
    }

    /// The class of row objects.
    @objc var rowClass: AnyClass {
        get { ruleState.rowClass }
        set { ruleState.rowClass = newValue }
    }
    /// The row type key path.
    @objc var rowTypeKeyPath: String {
        get { ruleState.rowTypeKeyPath }
        set { ruleState.rowTypeKeyPath = newValue }
    }
    /// The subrows key path.
    @objc var subrowsKeyPath: String {
        get { ruleState.subrowsKeyPath }
        set { ruleState.subrowsKeyPath = newValue }
    }
    /// The criteria key path.
    @objc var criteriaKeyPath: String {
        get { ruleState.criteriaKeyPath }
        set { ruleState.criteriaKeyPath = newValue }
    }
    /// The display values key path.
    @objc var displayValuesKeyPath: String {
        get { ruleState.displayValuesKeyPath }
        set { ruleState.displayValuesKeyPath = newValue }
    }
}

extension NSRuleEditor {
    /// The editor's state, for the predicate editor.
    @nonobjc var ruleModel: RuleEditorState { ruleState }

    /// The row at the index, or raises NSRangeException.
    @nonobjc func checkedRow(_ index: Int) -> RuleRow {
        let rows = ruleState.rows
        guard index >= 0, index < rows.count else {
            NSException(name: .rangeException, reason: "row index \(index) is beyond the \(rows.count) rows").raise()
            fatalError()
        }
        return rows[index]
    }

    /// Builds the predicate, fits the height to the rows, lays them out and tells the delegate and observers.
    /// QUIRK: the height becomes the row height times the number of rows, so an editor with no rows has no height; observed on macOS 27.0.1 through NSRuleEditor.frame, pinned by RuleEditorTests.
    @nonobjc func rowsDidChange() {
        reloadPredicate()
        setFrameSize(NSSize(width: frame.width, height: CGFloat(numberOfRows) * ruleState.rowHeight))
        layOutRows()
        let note = Notification(name: NSNotification.Name("NSRuleEditorRowsDidChangeNotification"), object: self)
        delegate?.ruleEditorRowsDidChange?(note)
        NotificationCenter.default.post(note)
    }

    /// Whether each of the row's criteria is still offered after the one before it.
    @nonobjc private func isOffered(_ row: RuleRow) -> Bool {
        var parent: Any?
        for criterion in row.criteria {
            guard ruleState.source.children(of: parent, type: row.type, in: self).contains(where: { RuleEditorPaths.same($0, criterion) }) else { return false }
            parent = criterion
        }
        return ruleState.source.children(of: parent, type: row.type, in: self).isEmpty
    }

    /// Puts the view the rows are laid out in.
    @nonobjc private func attachContainer() {
        ruleState.container.frame = bounds
        ruleState.container.autoresizingMask = [.width, .height]
        addSubview(ruleState.container)
    }

    /// Lays out a line of controls for each row: a pop-up where a criterion has siblings, its value alone where it has none, and add and remove buttons when the rows can be edited.
    @nonobjc func layOutRows() {
        let container = ruleState.container
        container.subviews.forEach { $0.removeFromSuperview() }
        let rows = ruleState.rows
        let height = ruleState.rowHeight
        for (index, row) in rows.enumerated() {
            let line = NSView(frame: NSRect(x: 0, y: CGFloat(index) * height, width: bounds.width, height: height))
            line.autoresizingMask = [.width]
            var x = 8 + CGFloat(row.depth) * 20
            var parent: Any?
            for (position, criterion) in row.criteria.enumerated() {
                let value = position < row.displayValues.count ? row.displayValues[position] : ""
                let siblings = ruleState.source.children(of: parent, type: row.type, in: self)
                let control = control(for: criterion, value: value, siblings: siblings, row: index, position: position)
                control.setFrameOrigin(NSPoint(x: x, y: (height - control.frame.height) / 2))
                line.addSubview(control)
                x += control.frame.width + 6
                parent = criterion
            }
            if ruleState.editable, ruleState.nesting != .single {
                let canRemove = ruleState.canRemoveAll || rows.count > 1
                for (title, action, enabled) in [("−", #selector(NSRuleEditor.removeRowFromButton(_:)), canRemove), ("+", #selector(NSRuleEditor.addRowFromButton(_:)), true)] {
                    let button = NSButton(frame: .zero)
                    button.title = title
                    button.bezelStyle = .rounded
                    button.target = self
                    button.action = action
                    button.tag = index
                    button.isEnabled = enabled
                    button.sizeToFit()
                    button.setFrameOrigin(NSPoint(x: line.frame.width - button.frame.width - 8 - (title == "−" ? 0 : button.frame.width + 4), y: (height - button.frame.height) / 2))
                    button.autoresizingMask = [.minXMargin]
                    line.addSubview(button)
                }
            }
            container.addSubview(line)
        }
    }

    /// The control showing a criterion.
    @nonobjc private func control(for criterion: Any, value: Any, siblings: [Any], row: Int, position: Int) -> NSView {
        if let view = value as? NSView { return view }
        guard siblings.count > 1 else {
            let label = NSTextField(frame: .zero)
            label.stringValue = (value as? NSMenuItem)?.title ?? "\(value)"
            label.isEditable = false
            label.isSelectable = false
            label.isBordered = false
            label.drawsBackground = false
            label.sizeToFit()
            return label
        }
        let popUp = NSPopUpButton(frame: .zero, pullsDown: false)
        for sibling in siblings {
            let shown = RuleEditorPaths.same(sibling, criterion) ? value : ruleState.source.displayValue(for: sibling, row: row, in: self)
            let item = (shown as? NSMenuItem)?.copy() as? NSMenuItem ?? NSMenuItem(title: (shown as? NSView).map { _ in "" } ?? "\(shown)", action: nil, keyEquivalent: "")
            item.representedObject = sibling
            popUp.menu?.addItem(item)
        }
        if let chosen = siblings.firstIndex(where: { RuleEditorPaths.same($0, criterion) }) { popUp.selectItem(at: chosen) }
        popUp.tag = row * 1000 + position
        popUp.target = self
        popUp.action = #selector(NSRuleEditor.chooseCriterion(_:))
        popUp.sizeToFit()
        return popUp
    }

    /// The user chose a criterion: the row keeps the criteria before it and takes the first ones after it.
    @objc(_compatChooseCriterion:) func chooseCriterion(_ sender: NSPopUpButton) {
        let rowIndex = sender.tag / 1000, position = sender.tag % 1000
        guard rowIndex < numberOfRows, let chosen = sender.selectedItem?.representedObject else { return }
        let row = checkedRow(rowIndex)
        var criteria = Array(row.criteria.prefix(position)) + [chosen]
        var values = Array(row.displayValues.prefix(position)) + [ruleState.source.displayValue(for: chosen, row: rowIndex, in: self)]
        var parent: Any? = chosen
        while let first = ruleState.source.children(of: parent, type: row.type, in: self).first {
            criteria.append(first)
            values.append(ruleState.source.displayValue(for: first, row: rowIndex, in: self))
            parent = first
        }
        setCriteria(criteria, andDisplayValues: values, forRowAt: rowIndex)
    }

    /// The add button: a simple row after the row, under it when it is compound.
    @objc(_compatAddRowFromButton:) func addRowFromButton(_ sender: NSButton) {
        let index = sender.tag
        guard index < numberOfRows else { return }
        let row = checkedRow(index)
        if ruleState.nesting == .list || ruleState.nesting == .single {
            insertRow(at: index + 1, with: .simple, asSubrowOfRow: -1, animate: true)
        } else if row.type == .compound {
            insertRow(at: index + row.flattened.count, with: .simple, asSubrowOfRow: index, animate: true)
        } else {
            insertRow(at: index + 1, with: .simple, asSubrowOfRow: parentRow(forRow: index), animate: true)
        }
    }

    /// The remove button.
    @objc(_compatRemoveRowFromButton:) func removeRowFromButton(_ sender: NSButton) {
        guard sender.tag < numberOfRows else { return }
        removeRow(at: sender.tag)
    }
}

/// Choosing the criteria of new rows.
enum RuleEditorPaths {
    /// Whether two criteria are the same node.
    static func same(_ a: Any, _ b: Any) -> Bool { (a as AnyObject).isEqual(b) }

    /// The criteria and display values of a new row: a path no row of its type uses, else the first criteria.
    static func newPath(for type: NSRuleEditor.RowType, row: Int, existing: [RuleRow], editor: NSRuleEditor, source: RuleCriteriaSource) -> (criteria: [Any], values: [Any]) {
        let used = existing.map(\.criteria)
        func isUsed(_ path: [Any]) -> Bool {
            used.contains { $0.count == path.count && zip($0, path).allSatisfy { same($0, $1) } }
        }
        func lastChoice(after prefix: [Any]) -> Any? {
            existing.last { $0.criteria.count > prefix.count && zip($0.criteria, prefix).allSatisfy { same($0, $1) } }?.criteria[prefix.count]
        }
        func search(_ prefix: [Any], _ parent: Any?) -> [Any]? {
            let kids = source.children(of: parent, type: type, in: editor)
            guard !kids.isEmpty else { return prefix.isEmpty || isUsed(prefix) ? nil : prefix }
            let start = lastChoice(after: prefix).flatMap { last in kids.firstIndex { same($0, last) } }.map { $0 + 1 } ?? 0
            for step in 0..<kids.count {
                let child = kids[(start + step) % kids.count]
                if source.displayValue(for: child, row: row, in: editor) is NSMenuItem { continue }
                if let found = search(prefix + [child], child) { return found }
            }
            return nil
        }
        var criteria = search([], nil) ?? []
        if criteria.isEmpty {
            var parent: Any?
            while let first = source.children(of: parent, type: type, in: editor).first {
                criteria.append(first)
                parent = first
            }
        }
        return (criteria, criteria.map { source.displayValue(for: $0, row: row, in: editor) })
    }
}
#endif
