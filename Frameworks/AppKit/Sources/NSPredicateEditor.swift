#if os(macOS)
import Foundation

// A predicate editor is a rule editor whose criteria come from its row
// templates. Each criterion is one item of one of a template's views; a row
// follows a template's views from first to last. Strings are shown for pop-up
// items, and each row has its own copies of the other views. A row's
// predicate is what a copy of its template, set to the row's choices, makes.

/// One item of one of a template's views.
final class TemplateCriterion: NSObject {
    let template: NSPredicateEditorRowTemplate
    let view: Int
    let item: Int

    init(template: NSPredicateEditorRowTemplate, view: Int, item: Int) {
        self.template = template
        self.view = view
        self.item = item
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? TemplateCriterion else { return false }
        return other.template === template && other.view == view && other.item == item
    }
    override var hash: Int { ObjectIdentifier(template).hashValue ^ (view << 8) ^ item }
}

/// The criteria a predicate editor's templates give.
final class TemplateCriteria: RuleCriteriaSource {
    func children(of criterion: Any?, type: NSRuleEditor.RowType, in editor: NSRuleEditor) -> [Any] {
        guard let editor = editor as? NSPredicateEditor else { return [] }
        if let node = criterion as? TemplateCriterion {
            return nodes(of: node.template, view: node.view + 1)
        }
        return editor.rowTemplates
            .filter { ($0.compoundTypes != nil) == (type == .compound) }
            .flatMap { nodes(of: $0, view: 0) }
    }

    func displayValue(for criterion: Any, row: Int, in editor: NSRuleEditor) -> Any {
        guard let node = criterion as? TemplateCriterion, node.view < node.template.templateViews.count else { return "" }
        if node.item >= 0, let popUp = node.template.templateViews[node.view] as? NSPopUpButton, node.item < popUp.numberOfItems {
            return popUp.item(at: node.item)?.title ?? ""
        }
        let copy = node.template.copy() as! NSPredicateEditorRowTemplate
        return copy.templateViews[node.view]
    }

    /// QUIRK: several rows at the top level are joined by "and"; observed on macOS 27.0.1 through NSPredicateEditor.predicate in the list nesting mode, pinned by RuleEditorTests.
    func predicate(in editor: NSRuleEditor) -> NSPredicate? {
        let roots = editor.ruleModel.roots.compactMap(predicate(of:))
        switch roots.count {
        case 0: return nil
        case 1: return roots[0]
        default: return NSCompoundPredicate(andPredicateWithSubpredicates: roots)
        }
    }

    /// The items of a template's view, one criterion each; a view that is not a pop-up is one criterion.
    private func nodes(of template: NSPredicateEditorRowTemplate, view: Int) -> [Any] {
        let views = template.templateViews
        guard view < views.count else { return [] }
        guard let popUp = views[view] as? NSPopUpButton else { return [TemplateCriterion(template: template, view: view, item: -1)] }
        return (0..<popUp.numberOfItems).map { TemplateCriterion(template: template, view: view, item: $0) }
    }

    /// A row's predicate: a copy of its template set to the row's choices, given its subrows' predicates.
    private func predicate(of row: RuleRow) -> NSPredicate? {
        let nodes = row.criteria.compactMap { $0 as? TemplateCriterion }
        guard let template = nodes.first?.template else { return nil }
        let copy = template.copy() as! NSPredicateEditorRowTemplate
        let views = copy.templateViews
        for (position, node) in nodes.enumerated() where node.view < views.count {
            if let popUp = views[node.view] as? NSPopUpButton, node.item >= 0, node.item < popUp.numberOfItems {
                popUp.selectItem(at: node.item)
            } else if position < row.displayValues.count, let shown = row.displayValues[position] as? NSView {
                Self.copyValue(from: shown, to: views[node.view])
            }
        }
        let subpredicates = row.subrows.compactMap(predicate(of:))
        return copy.predicate(withSubpredicates: row.type == .compound ? subpredicates : nil)
    }

    /// Copies what a row's view shows into the same view of a template copy.
    private static func copyValue(from source: NSView, to target: NSView) {
        if let from = source as? NSDatePicker, let to = target as? NSDatePicker {
            to.dateValue = from.dateValue
        } else if let from = source as? NSControl, let to = target as? NSControl {
            to.objectValue = from.objectValue
        }
    }

    /// The row showing a predicate, with rows for the parts its template shows as subrows.
    /// QUIRK: a predicate no template matches logs a warning and raises NSInvalidArgumentException; observed on macOS 27.0.1 through NSPredicateEditor.objectValue, pinned by RuleEditorTests.
    func row(for predicate: NSPredicate, templates: [NSPredicateEditorRowTemplate]) -> RuleRow {
        var best: (template: NSPredicateEditorRowTemplate, score: Double)?
        for template in templates {
            let score = template.match(for: predicate)
            if score > 0, score > (best?.score ?? 0) { best = (template, score) }
        }
        guard let template = best?.template else {
            NSException(name: .invalidArgumentException, reason: "No row template matches the predicate \(predicate)").raise()
            fatalError()
        }
        let copy = template.copy() as! NSPredicateEditorRowTemplate
        copy.setPredicate(predicate)
        let views = copy.templateViews
        var criteria: [Any] = []
        var values: [Any] = []
        for (index, item) in copy.chosenItems.enumerated() {
            criteria.append(TemplateCriterion(template: template, view: index, item: item))
            if item >= 0, let popUp = views[index] as? NSPopUpButton {
                values.append(popUp.item(at: item)?.title ?? "")
            } else {
                values.append(views[index])
            }
        }
        let row = RuleRow(type: template.compoundTypes != nil ? .compound : .simple, criteria: criteria, displayValues: values)
        if row.type == .compound {
            for part in template.displayableSubpredicates(of: predicate) ?? [] {
                let child = self.row(for: part, templates: templates)
                child.parent = row
                row.subrows.append(child)
            }
        }
        return row
    }
}

@objc @implementation
extension NSPredicateEditor {
    private var editorTemplates: [NSPredicateEditorRowTemplate] = [
        NSPredicateEditorRowTemplate(compoundTypes: [NSNumber(value: NSCompoundPredicate.LogicalType.and.rawValue),
                                                     NSNumber(value: NSCompoundPredicate.LogicalType.or.rawValue),
                                                     NSNumber(value: NSCompoundPredicate.LogicalType.not.rawValue)]),
    ]

    /// A predicate editor with the default template and no rows.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        ruleModel.source = TemplateCriteria()
    }

    /// A predicate editor read from an archive, with the default template and no rows.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        ruleModel.source = TemplateCriteria()
    }

    /// The row templates; setting them builds the rows again from the predicate.
    /// QUIRK: the rows are made again from the current predicate with the new templates, and are all removed when none of them matches it; observed on macOS 27.0.1 through NSPredicateEditor.rowTemplates, pinned by RuleEditorTests.
    @objc var rowTemplates: [NSPredicateEditorRowTemplate] {
        get { editorTemplates }
        set {
            let shown = predicate
            editorTemplates = newValue
            guard let shown, newValue.contains(where: { $0.match(for: shown) > 0 }) else {
                ruleModel.roots = []
                ruleModel.selected = []
                rowsDidChange()
                return
            }
            show(shown)
        }
    }

    /// The predicate; setting one builds the rows that show it, and nil removes them all.
    @objc public override var objectValue: Any? {
        get { predicate }
        set {
            guard let newPredicate = newValue as? NSPredicate else {
                ruleModel.roots = []
                ruleModel.selected = []
                rowsDidChange()
                return
            }
            show(newPredicate)
        }
    }
}

extension NSPredicateEditor {
    /// Makes the rows show the predicate.
    @nonobjc private func show(_ shown: NSPredicate) {
        guard let source = ruleModel.source as? TemplateCriteria else { return }
        let root = source.row(for: shown, templates: rowTemplates)
        ruleModel.roots = [root]
        ruleModel.selected = []
        rowsDidChange()
    }
}
#endif
