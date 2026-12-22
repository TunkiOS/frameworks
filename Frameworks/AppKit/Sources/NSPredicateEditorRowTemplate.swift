#if os(macOS)
import CoreData
import Foundation

// A predicate editor's row template. A comparison template shows three
// views: a pop-up of left expressions, a pop-up of operators and either a
// pop-up of right expressions or a field for a typed value. A compound
// template shows a pop-up of compound types and a pop-up holding the words
// that end the sentence. The template reads its predicate from these views
// and sets them to show one.

/// What a template was made from.
private struct RowTemplateSpec {
    var left: [NSExpression]?
    var right: [NSExpression]?
    var attributeType: NSAttributeType = .undefinedAttributeType
    var modifier: NSComparisonPredicate.Modifier = .direct
    var operators: [NSNumber]?
    var options: UInt = 0
    var compound: [NSNumber]?
}

/// The words shown for operators, compound types and expressions.
private enum RowTemplateWords {
    static func title(ofOperator raw: UInt) -> String {
        switch raw {
        case 0: return "is less than"
        case 1: return "is less than or equal to"
        case 2: return "is greater than"
        case 3: return "is greater than or equal to"
        case 4: return "is"
        case 5: return "is not"
        case 6: return "matches"
        case 7: return "is like"
        case 8: return "begins with"
        case 9: return "ends with"
        case 10: return "in"
        case 99: return "contains"
        case 100: return "between"
        default: return "(unknown predicate operator \(raw))"
        }
    }
    static func title(ofCompound raw: UInt) -> String {
        switch raw {
        case 0: return "None"
        case 1: return "All"
        default: return "Any"
        }
    }
    static func title(of expression: NSExpression) -> String {
        switch expression.expressionType {
        case .keyPath: return expression.keyPath
        case .constantValue: return expression.constantValue.map { "\($0)" } ?? "nil"
        default: return expression.description
        }
    }
}

@objc @implementation
extension NSPredicateEditorRowTemplate {
    private final var templateSpec = RowTemplateSpec()
    private final var templateViewList: [NSView] = []

    /// A template made of nothing; it shows no views and matches no predicate.
    @objc override init() { super.init() }

    /// A comparison template with a pop-up of right expressions.
    @objc(initWithLeftExpressions:rightExpressions:modifier:operators:options:)
    init(leftExpressions: [NSExpression], rightExpressions: [NSExpression], modifier: NSComparisonPredicate.Modifier, operators: [NSNumber], options: UInt) {
        super.init()
        configure(RowTemplateSpec(left: leftExpressions, right: rightExpressions, modifier: modifier, operators: operators, options: options))
    }

    /// A comparison template with a field for a value of the attribute type.
    /// QUIRK: binary data, transformable, object ID, URI, UUID and composite types raise NSInvalidArgumentException; observed on macOS 27.0.1 through this initializer, pinned by RuleEditorTests.
    @objc(initWithLeftExpressions:rightExpressionAttributeType:modifier:operators:options:)
    init(leftExpressions: [NSExpression], rightExpressionAttributeType attributeType: NSAttributeType, modifier: NSComparisonPredicate.Modifier, operators: [NSNumber], options: UInt) {
        super.init()
        configure(RowTemplateSpec(left: leftExpressions, attributeType: attributeType, modifier: modifier, operators: operators, options: options))
    }

    /// A compound template; the pop-up lists the types in the order given.
    @objc(initWithCompoundTypes:) init(compoundTypes: [NSNumber]) {
        super.init()
        configure(RowTemplateSpec(compound: compoundTypes))
    }

    /// A template read from an archive: made again from what it was made from, with new views.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        var spec = RowTemplateSpec()
        spec.left = coder.decodeObject(forKey: "NSPredicateTemplateLeftExpressions") as? [NSExpression]
        spec.right = coder.decodeObject(forKey: "NSPredicateTemplateRightExpressions") as? [NSExpression]
        spec.attributeType = NSAttributeType(rawValue: UInt(coder.decodeInteger(forKey: "NSPredicateTemplateAttributeType"))) ?? .undefinedAttributeType
        spec.modifier = NSComparisonPredicate.Modifier(rawValue: UInt(coder.decodeInteger(forKey: "NSPredicateTemplateModifier"))) ?? .direct
        spec.operators = coder.decodeObject(forKey: "NSPredicateTemplateOperators") as? [NSNumber]
        spec.options = UInt(coder.decodeInteger(forKey: "NSPredicateTemplateOptions"))
        spec.compound = coder.decodeObject(forKey: "NSPredicateTemplateCompoundTypes") as? [NSNumber]
        configure(spec)
    }

    /// Writes what the template was made from.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(templateSpec.left, forKey: "NSPredicateTemplateLeftExpressions")
        coder.encode(templateSpec.right, forKey: "NSPredicateTemplateRightExpressions")
        coder.encode(Int(templateSpec.attributeType.rawValue), forKey: "NSPredicateTemplateAttributeType")
        coder.encode(Int(templateSpec.modifier.rawValue), forKey: "NSPredicateTemplateModifier")
        coder.encode(templateSpec.operators, forKey: "NSPredicateTemplateOperators")
        coder.encode(Int(templateSpec.options), forKey: "NSPredicateTemplateOptions")
        coder.encode(templateSpec.compound, forKey: "NSPredicateTemplateCompoundTypes")
    }

    /// A template of the same class made from the same things, with new views in their first state.
    /// QUIRK: what the views show is not copied; observed on macOS 27.0.1 through -copy after -setPredicate:, pinned by RuleEditorTests.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = (Swift.type(of: self) as NSObject.Type).init() as! NSPredicateEditorRowTemplate
        copy.configure(templateSpec)
        return copy
    }

    /// How well the template shows the predicate.
    /// QUIRK: a compound template answers 0.5 for a compound type it lists (a negation only when it wraps an "or"); a comparison template answers 0.99 when its right side is a list of expressions and 0.81 when it is typed, times 0.9 when the options differ, and 0 unless the left expression, operator and (for a list) right expression are among its own; the modifier does not count. Observed on macOS 27.0.1 through matchForPredicate:, pinned by RuleEditorTests.
    @objc(matchForPredicate:) func match(for predicate: NSPredicate) -> Double {
        if let types = templateSpec.compound {
            guard let compound = predicate as? NSCompoundPredicate,
                  types.contains(where: { $0.uintValue == compound.compoundPredicateType.rawValue }) else { return 0 }
            if compound.compoundPredicateType == .not {
                guard let inner = compound.subpredicates.first as? NSCompoundPredicate, inner.compoundPredicateType == .or else { return 0 }
            }
            return 0.5
        }
        guard let left = templateSpec.left, let operators = templateSpec.operators,
              let comparison = predicate as? NSComparisonPredicate, comparison.predicateOperatorType != .customSelector,
              left.contains(comparison.leftExpression),
              operators.contains(where: { $0.uintValue == comparison.predicateOperatorType.rawValue }) else { return 0 }
        var score: Double
        if let right = templateSpec.right {
            guard right.contains(comparison.rightExpression) else { return 0 }
            score = 0.99
        } else {
            guard comparison.rightExpression.expressionType == .constantValue else { return 0 }
            score = 0.81
        }
        if comparison.options.rawValue != templateSpec.options { score *= 0.9 }
        return score
    }

    /// The views.
    @objc var templateViews: [NSView] { templateViewList }

    /// Sets the views to show the predicate.
    /// QUIRK: a predicate of the other kind, or a part the pop-ups do not list, raises NSInvalidArgumentException; the template's own options and modifier stay. Observed on macOS 27.0.1 through setPredicate:, pinned by RuleEditorTests.
    @objc(setPredicate:) func setPredicate(_ predicate: NSPredicate) {
        if templateSpec.compound != nil {
            guard let compound = predicate as? NSCompoundPredicate else { return refuse(predicate) }
            select(NSNumber(value: compound.compoundPredicateType.rawValue), in: 0, naming: "compound predicate type")
            return
        }
        guard templateSpec.left != nil else { return }
        guard let comparison = predicate as? NSComparisonPredicate else { return refuse(predicate) }
        select(comparison.leftExpression, in: 0, naming: "left expression")
        select(NSNumber(value: comparison.predicateOperatorType.rawValue), in: 1, naming: "operator type")
        if templateSpec.right != nil {
            select(comparison.rightExpression, in: 2, naming: "right expression")
        } else if templateViewList.count > 2 {
            show(comparison.rightExpression, in: templateViewList[2])
        }
    }

    /// The predicate the views show.
    /// QUIRK: no subpredicates count as none; an empty "and" is true and an empty "or" false, and "none" is the negation of an "or". Observed on macOS 27.0.1 through predicateWithSubpredicates:, pinned by RuleEditorTests.
    @objc(predicateWithSubpredicates:) func predicate(withSubpredicates subpredicates: [NSPredicate]?) -> NSPredicate {
        if templateSpec.compound != nil {
            let parts = subpredicates ?? []
            let raw = (selectedObject(in: 0) as? NSNumber)?.uintValue ?? NSCompoundPredicate.LogicalType.and.rawValue
            switch NSCompoundPredicate.LogicalType(rawValue: raw) ?? .and {
            case .not: return NSCompoundPredicate(notPredicateWithSubpredicate: NSCompoundPredicate(orPredicateWithSubpredicates: parts))
            case .or: return NSCompoundPredicate(orPredicateWithSubpredicates: parts)
            default: return NSCompoundPredicate(andPredicateWithSubpredicates: parts)
            }
        }
        guard let left = selectedObject(in: 0) as? NSExpression,
              let operatorNumber = selectedObject(in: 1) as? NSNumber,
              let type = NSComparisonPredicate.Operator(rawValue: operatorNumber.uintValue) else { return NSPredicate(value: true) }
        let right = (templateSpec.right != nil ? selectedObject(in: 2) as? NSExpression : nil) ?? typedExpression()
        return NSComparisonPredicate(leftExpression: left, rightExpression: right, modifier: templateSpec.modifier, type: type,
                                     options: NSComparisonPredicate.Options(rawValue: templateSpec.options))
    }

    /// The subpredicates of a compound predicate; a negation gives the parts of the "or" it wraps, or the predicate it wraps.
    @objc(displayableSubpredicatesOfPredicate:) func displayableSubpredicates(of predicate: NSPredicate) -> [NSPredicate]? {
        guard let compound = predicate as? NSCompoundPredicate else { return nil }
        let parts = compound.subpredicates.compactMap { $0 as? NSPredicate }
        if compound.compoundPredicateType == .not, let inner = parts.first {
            if let or = inner as? NSCompoundPredicate, or.compoundPredicateType == .or { return or.subpredicates.compactMap { $0 as? NSPredicate } }
            return [inner]
        }
        return parts
    }

    /// The left expressions.
    @objc var leftExpressions: [NSExpression]? { templateSpec.left }
    /// The right expressions.
    @objc var rightExpressions: [NSExpression]? { templateSpec.right }
    /// The type of the typed right side.
    @objc var rightExpressionAttributeType: NSAttributeType { templateSpec.attributeType }
    /// The modifier.
    @objc var modifier: NSComparisonPredicate.Modifier { templateSpec.modifier }
    /// The operators.
    @objc var operators: [NSNumber]? { templateSpec.operators }
    /// The options.
    @objc var options: UInt { templateSpec.options }
    /// The compound types.
    @objc var compoundTypes: [NSNumber]? { templateSpec.compound }

    /// A template for each key path, following relationships to the attribute at its end.
    /// QUIRK: numbers and dates get is, is not, less, greater, at most and at least; strings get contains, is, is not, begins with and ends with; Booleans get is and is not; a key path without an attribute raises NSInvalidArgumentException. Observed on macOS 27.0.1 through this method, pinned by RuleEditorTests.
    @objc(templatesWithAttributeKeyPaths:inEntityDescription:)
    class func templates(withAttributeKeyPaths keyPaths: [String], in entityDescription: NSEntityDescription) -> [NSPredicateEditorRowTemplate] {
        keyPaths.map { keyPath in
            guard let attribute = attribute(at: keyPath, in: entityDescription) else {
                NSException(name: .invalidArgumentException, reason: "The entity \(entityDescription.name ?? "(null)") has no attribute for the key path \(keyPath)").raise()
                return NSPredicateEditorRowTemplate()
            }
            let operators: [UInt]
            switch attribute.attributeType {
            case .stringAttributeType: operators = [99, 4, 5, 8, 9]
            case .booleanAttributeType: operators = [4, 5]
            default: operators = [4, 5, 0, 2, 1, 3]
            }
            return NSPredicateEditorRowTemplate(leftExpressions: [NSExpression(forKeyPath: keyPath)], rightExpressionAttributeType: attribute.attributeType,
                                                modifier: .direct, operators: operators.map { NSNumber(value: $0) }, options: 0)
        }
    }
}

extension NSPredicateEditorRowTemplate {
    /// Keeps what the template is made from and makes its views.
    @nonobjc fileprivate func configure(_ spec: RowTemplateSpec) {
        templateSpec = spec
        if let types = spec.compound {
            templateViewList = [popUp(types.map { (RowTemplateWords.title(ofCompound: $0.uintValue), $0) }),
                                popUp([("of the following are true", nil)])]
            return
        }
        guard let left = spec.left, let operators = spec.operators else { templateViewList = []; return }
        let right: NSView
        if let expressions = spec.right {
            right = popUp(expressions.map { (RowTemplateWords.title(of: $0), $0) })
        } else {
            right = Self.field(for: spec.attributeType)
        }
        templateViewList = [popUp(left.map { (RowTemplateWords.title(of: $0), $0) }),
                            popUp(operators.map { (RowTemplateWords.title(ofOperator: $0.uintValue), $0) }),
                            right]
    }

    /// A pop-up of the titles, each item representing its object.
    @nonobjc private func popUp(_ items: [(String, Any?)]) -> NSPopUpButton {
        let button = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 50, height: 25), pullsDown: false)
        for (title, object) in items {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.representedObject = object
            button.menu?.addItem(item)
        }
        if !items.isEmpty { button.selectItem(at: 0) }
        return button
    }

    /// The field a typed value is entered in.
    @nonobjc private static func field(for type: NSAttributeType) -> NSView {
        switch type {
        case .integer16AttributeType, .integer32AttributeType, .integer64AttributeType, .decimalAttributeType,
             .doubleAttributeType, .floatAttributeType, .booleanAttributeType:
            return NSTextField(frame: NSRect(x: 0, y: 0, width: 25, height: 18))
        case .stringAttributeType, .undefinedAttributeType:
            return NSTextField(frame: NSRect(x: 0, y: 0, width: 160, height: 18))
        case .dateAttributeType:
            let picker = NSDatePicker(frame: NSRect(x: 0, y: 0, width: 120, height: 22))
            picker.datePickerElements = .yearMonthDay
            picker.datePickerStyle = .textFieldAndStepper
            picker.dateValue = Date()
            return picker
        default:
            NSException(name: .invalidArgumentException, reason: "A row template cannot show attributes of type \(type.rawValue)").raise()
            return NSView()
        }
    }

    /// The object the pop-up at the index has chosen.
    @nonobjc private func selectedObject(in index: Int) -> Any? {
        guard index < templateViewList.count, let button = templateViewList[index] as? NSPopUpButton else { return nil }
        return button.selectedItem?.representedObject
    }

    /// Chooses the pop-up item that represents an object equal to the one given, or raises.
    @nonobjc private func select(_ object: NSObject, in index: Int, naming: String) {
        guard index < templateViewList.count, let button = templateViewList[index] as? NSPopUpButton,
              let position = button.itemArray.firstIndex(where: { ($0.representedObject as? NSObject)?.isEqual(object) == true }) else {
            NSException(name: .invalidArgumentException, reason: "No menu item matches the \(naming) \(object)").raise()
            return
        }
        button.selectItem(at: position)
    }

    /// Raises for a predicate of the kind the template does not show.
    @nonobjc private func refuse(_ predicate: NSPredicate) {
        NSException(name: .invalidArgumentException, reason: "A \(Swift.type(of: predicate)) does not fit the template \(self)").raise()
    }

    /// Shows a constant in the typed field.
    @nonobjc private func show(_ expression: NSExpression, in view: NSView) {
        guard expression.expressionType == .constantValue else { return }
        let value = expression.constantValue
        if let picker = view as? NSDatePicker {
            if let date = value as? Date { picker.dateValue = date }
        } else if let field = view as? NSTextField {
            field.stringValue = value.map { "\($0)" } ?? ""
        }
    }

    /// The typed value as a constant expression of the attribute type.
    @nonobjc private func typedExpression() -> NSExpression {
        guard templateViewList.count > 2 else { return NSExpression(forConstantValue: nil) }
        if let picker = templateViewList[2] as? NSDatePicker { return NSExpression(forConstantValue: picker.dateValue) }
        guard let field = templateViewList[2] as? NSTextField else { return NSExpression(forConstantValue: nil) }
        let value: Any
        switch templateSpec.attributeType {
        case .integer16AttributeType, .integer32AttributeType, .integer64AttributeType: value = NSNumber(value: field.integerValue)
        case .decimalAttributeType:
            let number = NSDecimalNumber(string: field.stringValue)
            value = number == .notANumber ? NSDecimalNumber.zero : number
        case .doubleAttributeType: value = NSNumber(value: field.doubleValue)
        case .floatAttributeType: value = NSNumber(value: field.floatValue)
        case .booleanAttributeType: value = NSNumber(value: field.integerValue != 0)
        default: value = field.stringValue
        }
        return NSExpression(forConstantValue: value)
    }

    /// The attribute at the end of a key path, following relationships from the entity.
    @nonobjc private static func attribute(at keyPath: String, in entity: NSEntityDescription) -> NSAttributeDescription? {
        var current: NSEntityDescription? = entity
        let parts = keyPath.split(separator: ".").map(String.init)
        for (position, part) in parts.enumerated() {
            guard let here = current else { return nil }
            if position == parts.count - 1 { return here.attributesByName[part] }
            current = here.relationshipsByName[part]?.destinationEntity
        }
        return nil
    }
}

extension NSPredicateEditorRowTemplate {
    /// The pop-up item chosen at each view, -1 for a view that is not a pop-up.
    @nonobjc var chosenItems: [Int] {
        templateViews.map { ($0 as? NSPopUpButton)?.indexOfSelectedItem ?? -1 }
    }
}
#endif
