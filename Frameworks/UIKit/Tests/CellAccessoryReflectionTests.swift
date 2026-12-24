import Foundation
import UIKit

// What reflection shows of the cell accessory values: the stored fields that Mirror, print and
// dump list, in order. The expected text was recorded from the system's UIKit on Mac Catalyst
// 27.0 by running this same code against it; addresses are masked, and a font or a view is
// compared by its type, since their own descriptions differ between libraries.

/// The value's description with every hexadecimal address replaced by `0x`.
private func masked(_ text: String) -> String {
    text.replacingOccurrences(of: "0x[0-9a-f]+", with: "0x", options: .regularExpression)
}

/// The labels of a value's reflected children, in order.
private func labels(_ value: Any) -> [String] {
    Mirror(reflecting: value).children.map { $0.label ?? "" }
}

private let accessoryPath = "UIKit.UICellAccessory"
private let monochromatic = "_monochromaticTreatment: \(accessoryPath)._MonochromaticTreatment.automatic"

private func shared(_ width: String, hidden: Bool = false, tint: String = "nil") -> String {
    "isHidden: \(hidden), reservedLayoutWidth: \(accessoryPath).LayoutDimension.\(width), tintColor: \(tint)"
}

@MainActor func runCellAccessoryReflectionTests() {
    typealias A = UICellAccessory
    let common = ["isHidden", "reservedLayoutWidth", "tintColor"]

    // Each kind's default options, as print shows them.
    let defaults: [(Any, String, [String])] = [
        (A.DisclosureIndicatorOptions(), "DisclosureIndicatorOptions(\(shared("actual")), \(monochromatic))", common),
        (A.DetailOptions(), "DetailOptions(\(shared("standard")), \(monochromatic))", common),
        (A.CheckmarkOptions(), "CheckmarkOptions(\(shared("standard")), \(monochromatic))", common),
        (A.DeleteOptions(), "DeleteOptions(\(shared("standard")), backgroundColor: nil, \(monochromatic))", common + ["backgroundColor"]),
        (A.InsertOptions(), "InsertOptions(\(shared("standard")), backgroundColor: nil, \(monochromatic))", common + ["backgroundColor"]),
        (A.ReorderOptions(), "ReorderOptions(\(shared("standard")), showsVerticalSeparator: true, \(monochromatic))", common + ["showsVerticalSeparator"]),
        (A.MultiselectOptions(), "MultiselectOptions(\(shared("standard")), backgroundColor: nil, \(monochromatic))", common + ["backgroundColor"]),
        (A.OutlineDisclosureOptions(),
         "OutlineDisclosureOptions(style: \(accessoryPath).OutlineDisclosureOptions.Style.automatic, \(shared("actual")), __customImage: nil, \(monochromatic))",
         ["style"] + common + ["__customImage"]),
        (A.PopUpMenuOptions(), "PopUpMenuOptions(\(shared("actual")), \(monochromatic))", common),
    ]
    for (value, text, fields) in defaults {
        check(String(describing: value) == text, "default options print as the system's: \(String(describing: value))")
        check(String(reflecting: value) == "\(accessoryPath).\(text)", "default options' debug text: \(String(reflecting: value))")
        check(labels(value) == fields + ["_monochromaticTreatment"], "default options' reflected fields: \(labels(value))")
        check(Mirror(reflecting: value).displayStyle == .struct, "options reflect as a struct")
    }

    // Values given to the initializer are the ones reflected.
    let checkmark = A.CheckmarkOptions(isHidden: true, reservedLayoutWidth: .actual, tintColor: nil)
    check(String(describing: checkmark) == "CheckmarkOptions(\(shared("actual", hidden: true)), \(monochromatic))",
          "given options print as given: \(checkmark)")
    let header = A.OutlineDisclosureOptions(style: .header)
    check(String(describing: header).hasPrefix("OutlineDisclosureOptions(style: \(accessoryPath).OutlineDisclosureOptions.Style.header, "),
          "a given style prints: \(header)")
    var reorder = A.ReorderOptions()
    reorder.showsVerticalSeparator = false
    reorder.reservedLayoutWidth = .custom(12)
    check(String(describing: reorder) == "ReorderOptions(\(shared("custom(12.0)")), showsVerticalSeparator: false, \(monochromatic))",
          "options set after the fact print as set: \(reorder)")

    // A label's options: a private background between the tint and the font.
    let label = A.LabelOptions()
    check(labels(label) == common + ["_backgroundColor", "font", "adjustsFontForContentSizeCategory", "_monochromaticTreatment"],
          "label options' reflected fields: \(labels(label))")
    let labelText = String(describing: label)
    check(labelText.hasPrefix("LabelOptions(\(shared("actual")), _backgroundColor: nil, font: ")
          && labelText.hasSuffix(", adjustsFontForContentSizeCategory: true, \(monochromatic))"), "label options print: \(labelText)")
    let font = Mirror(reflecting: label).children.first { $0.label == "font" }?.value
    check(font is UIFont && (font as? UIFont)?.pointSize == 17, "a label's default font is reflected as a 17-point font")

    // A custom view's configuration: the view and placement first, as constants.
    let view = UIView()
    let custom = A.CustomViewConfiguration(customView: view, placement: .leading())
    check(labels(custom) == ["customView", "placement"] + common + ["maintainsFixedSize", "_monochromaticTreatment"],
          "custom view configuration's reflected fields: \(labels(custom))")
    let customText = String(describing: custom).replacingOccurrences(of: String(describing: view), with: "VIEW")
    check(customText == "CustomViewConfiguration(customView: VIEW, placement: \(accessoryPath).Placement.leading(displayed: \(accessoryPath).DisplayedState.always, at: (Function)), \(shared("standard")), maintainsFixedSize: false, \(monochromatic))",
          "custom view configuration prints: \(customText)")
    let reflectedView = Mirror(reflecting: custom).children.first?.value as AnyObject?
    check(reflectedView === view, "the configuration reflects the view itself")

    // An accessory: its kind, then the Objective-C accessory behind it.
    let accessories: [(A, String, String)] = [
        (.checkmark(), "checkmark", "UICellAccessoryCheckmark"),
        (.delete(), "delete", "UICellAccessoryDelete"),
        (.disclosureIndicator(), "disclosureIndicator", "UICellAccessoryDisclosureIndicator"),
        (.outlineDisclosure(), "outlineDisclosure", "UICellAccessoryOutlineDisclosure"),
        (.label(text: "Hi"), "label", "UICellAccessoryLabel"),
        (.reorder(), "reorder", "UICellAccessoryReorder"),
    ]
    for (accessory, kind, className) in accessories {
        let text = masked(String(describing: accessory))
        check(text == "UICellAccessory(accessoryType: \(accessoryPath).AccessoryType.\(kind), _impl: <\(className): 0x>)",
              "an accessory prints its kind and object: \(text)")
        check(labels(accessory) == ["accessoryType", "_impl"], "an accessory's reflected fields: \(labels(accessory))")
    }
    let shown = A.customView(configuration: .init(customView: view, placement: .trailing(displayed: .whenEditing)))
    let shownText = masked(String(describing: shown).replacingOccurrences(of: String(describing: view), with: "VIEW"))
    check(shownText == "UICellAccessory(accessoryType: \(accessoryPath).AccessoryType.customView(VIEW), _impl: <UICellAccessoryCustomView: 0x>)",
          "a custom view accessory prints its view: \(shownText)")

    // dump lists the same fields.
    var dumped = ""
    dump(A.CheckmarkOptions(), to: &dumped)
    check(dumped == """
        ▿ \(accessoryPath).CheckmarkOptions
          - isHidden: false
          - reservedLayoutWidth: \(accessoryPath).LayoutDimension.standard
          - tintColor: nil
          - \(monochromatic)

        """, "dump of default checkmark options: \(dumped)")

    // The stored values still reach the accessory that a factory makes.
    var deleteOptions = A.DeleteOptions(reservedLayoutWidth: .custom(30), backgroundColor: .blue)
    deleteOptions.isHidden = true
    let deleted = A.delete(options: deleteOptions)
    check(deleted.accessoryType == .delete, "a delete accessory's kind")
    let impl = Mirror(reflecting: deleted).children.first { $0.label == "_impl" }?.value as? NSObject
    check(impl?.value(forKey: "reservedLayoutWidth") as? CGFloat == 30 && impl?.value(forKey: "hidden") as? Bool == true
          && impl?.value(forKey: "backgroundColor") as? UIColor == .blue, "the options reach the accessory object")

    // Every other factory hands its non-default options to the object it makes, read back through
    // the Objective-C accessory's public properties.
    func object(_ accessory: A) -> NSObject? {
        Mirror(reflecting: accessory).children.first { $0.label == "_impl" }?.value as? NSObject
    }
    func carries(_ made: NSObject?, width: CGFloat, hidden: Bool, tint: UIColor?, displayed: Int) -> Bool {
        made?.value(forKey: "reservedLayoutWidth") as? CGFloat == width && made?.value(forKey: "hidden") as? Bool == hidden
            && made?.value(forKey: "tintColor") as? UIColor == tint && made?.value(forKey: "displayedState") as? Int == displayed
    }

    let standard = object(.checkmark())?.value(forKey: "reservedLayoutWidth") as? CGFloat ?? -1
    let checked = object(.checkmark(displayed: .whenNotEditing, options: .init(isHidden: true, reservedLayoutWidth: .custom(7), tintColor: .red)))
    check(carries(checked, width: 7, hidden: true, tint: .red, displayed: 2), "checkmark options reach the object")

    let indicator = object(.disclosureIndicator(displayed: .whenEditing, options: .init(reservedLayoutWidth: .standard, tintColor: .green)))
    check(carries(indicator, width: standard, hidden: false, tint: .green, displayed: 1),
          "disclosure indicator options reach the object")

    if #available(iOS 15.4, *) {
        let detail = object(.detail(displayed: .whenEditing, options: .init(isHidden: true, reservedLayoutWidth: .actual, tintColor: .orange)))
        check(carries(detail, width: 0, hidden: true, tint: .orange, displayed: 1), "detail options reach the object")
    }

    let inserted = object(.insert(displayed: .always, options: .init(isHidden: true, reservedLayoutWidth: .custom(22), tintColor: .white, backgroundColor: .purple)))
    check(carries(inserted, width: 22, hidden: true, tint: .white, displayed: 0)
          && inserted?.value(forKey: "backgroundColor") as? UIColor == .purple, "insert options reach the object")

    let selected = object(.multiselect(displayed: .always, options: .init(tintColor: .cyan, backgroundColor: .yellow)))
    check(carries(selected, width: standard, hidden: false, tint: .cyan, displayed: 0)
          && selected?.value(forKey: "backgroundColor") as? UIColor == .yellow, "multiselect options reach the object")

    let reordered = object(.reorder(options: .init(reservedLayoutWidth: .custom(5), tintColor: .brown, showsVerticalSeparator: false)))
    check(carries(reordered, width: 5, hidden: false, tint: .brown, displayed: 1)
          && reordered?.value(forKey: "showsVerticalSeparator") as? Bool == false, "reorder options reach the object")

    let outlined = object(.outlineDisclosure(displayed: .whenNotEditing, options: .init(style: .header, isHidden: true, tintColor: .magenta)))
    check(carries(outlined, width: 0, hidden: true, tint: .magenta, displayed: 2)
          && outlined?.value(forKey: "style") as? Int == 1, "outline disclosure options reach the object")
    let cellStyle = object(.outlineDisclosure(options: .init(style: .cell)))
    check(cellStyle?.value(forKey: "style") as? Int == 2, "an outline disclosure's cell style reaches the object")

    let labelFont = UIFont.systemFont(ofSize: 31)
    let labelled = object(.label(text: "Hi", displayed: .whenEditing,
                                 options: .init(reservedLayoutWidth: .custom(40), tintColor: .gray, font: labelFont, adjustsFontForContentSizeCategory: false)))
    check(carries(labelled, width: 40, hidden: false, tint: .gray, displayed: 1)
          && (labelled?.value(forKey: "font") as? UIFont)?.pointSize == 31
          && labelled?.value(forKey: "adjustsFontForContentSizeCategory") as? Bool == false
          && labelled?.value(forKey: "text") as? String == "Hi", "label options reach the object")

    let fixed = object(.customView(configuration: .init(customView: view, placement: .leading(displayed: .whenNotEditing), isHidden: true,
                                                        reservedLayoutWidth: .custom(9), tintColor: .black, maintainsFixedSize: true)))
    check(carries(fixed, width: 9, hidden: true, tint: .black, displayed: 2)
          && fixed?.value(forKey: "maintainsFixedSize") as? Bool == true
          && fixed?.value(forKey: "customView") as AnyObject? === view, "custom view configuration reaches the object")

    let menu = UIMenu(title: "", children: [UIAction(title: "One") { _ in }])
    let popped = object(.popUpMenu(menu, displayed: .whenEditing, options: .init(isHidden: true, reservedLayoutWidth: .custom(14), tintColor: .blue)))
    check(carries(popped, width: 14, hidden: true, tint: .blue, displayed: 1)
          && (popped?.value(forKey: "menu") as? UIMenu)?.identifier == menu.identifier, "pop-up menu options reach the object")
}
