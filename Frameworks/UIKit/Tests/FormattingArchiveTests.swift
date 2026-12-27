import Foundation
import UIKit

// The formatting panel's values in archives, and how they copy and compare. The SDK leaves the classes out of Mac Catalyst
// though the library has them, so they are reached by name. Copies, comparisons, the default configuration and the archive's
// keys were read from the system's UIKit on Mac Catalyst 27.0; what a style's attributes read back as differs, as noted.

private let underline = NSAttributedString.Key("NSUnderline")
private let family = "UITextFormattingViewController"
private func type(_ name: String) -> NSObject.Type { NSClassFromString(family + name) as! NSObject.Type }

/// An object made by an initializer of two objects, or of an object and a number.
private func component(_ key: String?, _ size: Int) -> NSObject {
    typealias Make = @convention(c) (AnyObject, Selector, NSString?, Int) -> Unmanaged<NSObject>
    let selector = NSSelectorFromString("initWithComponentKey:preferredSize:"), made = type("Component")
    let allocated = made.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
    return unsafeBitCast(made.instanceMethod(for: selector), to: Make.self)(allocated, selector, key as NSString?, size).takeRetainedValue()
}
private func made(_ name: String, _ selector: String, _ list: NSArray) -> NSObject {
    typealias Make = @convention(c) (AnyObject, Selector, NSArray) -> Unmanaged<NSObject>
    let selector = NSSelectorFromString(selector), made = type(name)
    let allocated = made.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
    return unsafeBitCast(made.instanceMethod(for: selector), to: Make.self)(allocated, selector, list).takeRetainedValue()
}
private func style(_ key: String, _ title: String, _ attributes: [NSAttributedString.Key: Any]) -> NSObject {
    typealias Make = @convention(c) (AnyObject, Selector, NSString, NSString, NSDictionary) -> Unmanaged<NSObject>
    let selector = NSSelectorFromString("initWithStyleKey:title:attributes:"), made = type("FormattingStyle")
    let allocated = made.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
    return unsafeBitCast(made.instanceMethod(for: selector), to: Make.self)(allocated, selector, key as NSString, title as NSString, attributes as NSDictionary).takeRetainedValue()
}

/// What an object's archive reads back as, with and without secure coding.
private func readings(_ object: NSObject) -> [NSObject?] {
    [true, false].map { secure in
        guard let archived = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: secure),
              let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archived) else { return nil }
        unarchiver.requiresSecureCoding = secure
        return unarchiver.decodeObject(of: [Swift.type(of: object)], forKey: NSKeyedArchiveRootObjectKey) as? NSObject
    }
}
private func keys(_ object: NSObject) -> Set<String> {
    guard let archived = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true),
          let list = try? PropertyListSerialization.propertyList(from: archived, format: nil) as? [String: Any],
          let objects = list["$objects"] as? [Any], objects.count > 1, let first = objects[1] as? [String: Any] else { return [] }
    return Set(first.keys)
}
private func copied(_ object: NSObject) -> NSObject { object.copy() as! NSObject }

@MainActor func runFormattingArchiveTests() {
    let fontSize = component(family + "FontSizeComponent", 2), picker = component(family + "FontPickerComponent", 3)
    for read in readings(fontSize) {
        check(read?.value(forKey: "componentKey") as? String == family + "FontSizeComponent" && read?.value(forKey: "preferredSize") as? Int == 2 && read?.isEqual(fontSize) == true, "a component is read back")
    }
    check(copied(fontSize) !== fontSize && copied(fontSize).isEqual(fontSize) && !fontSize.isEqual(picker), "and copied")
    check(keys(fontSize) == ["$class", "_ComponentKey", "_PreferredSize"], "under the system's keys")

    let group = made("ComponentGroup", "initWithComponents:", [fontSize, picker])
    for read in readings(group) {
        check((read?.value(forKey: "components") as? [NSObject]) == [fontSize, picker] && read?.isEqual(group) == true, "a group is read back with its components")
    }
    check(copied(group) !== group && copied(group).isEqual(group) && !group.isEqual(made("ComponentGroup", "initWithComponents:", [fontSize, picker])), "a group is equal to its copy, and not to another of the same components")
    check(keys(group) == ["$class", "_Components", "_Identifier"], "under the system's keys")

    let heading = style("k", "T", [underline: 1, .font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.red])
    for read in readings(heading) {
        // Mac Catalyst 27.0 reads back a style with a font or a color without any attribute.
        let attributes = read?.value(forKey: "attributes") as? [NSAttributedString.Key: Any]
        check(read?.value(forKey: "styleKey") as? String == "k" && read?.value(forKey: "title") as? String == "T", "a style is read back")
        check(attributes?[underline] as? Int == 1 && (attributes?[.font] as? UIFont)?.pointSize == 12 && attributes?[.foregroundColor] is UIColor, "with its attributes")
    }
    check(copied(heading) !== heading && copied(heading).isEqual(heading) && keys(heading) == ["$class", "_AttributesData", "_StyleKey", "_Title"], "and copied")

    let configuration = made("Configuration", "initWithGroups:", [group])
    configuration.setValue([heading], forKey: "formattingStyles")
    let fonts = UIFontPickerViewController.Configuration()
    fonts.includeFaces = true
    fonts.filteredTraits = .traitBold
    configuration.setValue(fonts, forKey: "fontPickerConfiguration")
    for read in readings(configuration) + [copied(configuration)] {
        let picker = read?.value(forKey: "fontPickerConfiguration") as? UIFontPickerViewController.Configuration
        check((read?.value(forKey: "groups") as? [NSObject]) == [group] && (read?.value(forKey: "formattingStyles") as? [NSObject])?.first?.value(forKey: "title") as? String == "T",
              "a configuration is read back and copied with its groups and styles")
        check(picker?.includeFaces == true && picker?.displayUsingSystemFont == false && picker?.filteredTraits == .traitBold, "and its font picker's configuration")
    }
    let groups = type("Configuration").init().value(forKey: "groups") as? [NSObject] ?? []
    let standard = groups.map { ($0.value(forKey: "components") as! [NSObject]).map { "\(($0.value(forKey: "componentKey") as! String).dropFirst(family.count)) \($0.value(forKey: "preferredSize")!)" } }
    check(standard == [["FormattingStylesComponent 5"], ["FontAttributesComponent 5", "TextColorComponent 1", "FontPickerComponent 3", "FontSizeComponent 2",
                                                        "HighlightComponent 1", "TextAlignmentComponent 3", "ListStylesComponent 3"]], "the default configuration: \(standard)")

    let descriptor = type("FormattingDescriptor").init()
    descriptor.setValue([UIFont.systemFont(ofSize: 12)], forKey: "fonts")
    descriptor.setValue([UIColor.red], forKey: "textColors")
    descriptor.setValue(14.0, forKey: "lineHeight")
    descriptor.setValue(true, forKey: "underlinePresent")
    descriptor.setValue(true, forKey: "strikethroughPresent")
    for key in ["textAlignments", "textLists", "highlights"] { descriptor.setValue(Set([key]), forKey: key) }
    descriptor.setValue("s", forKey: "formattingStyleKey")
    for read in readings(descriptor) {
        check((read?.value(forKey: "fonts") as? [UIFont])?.first?.pointSize == 12 && (read?.value(forKey: "textColors") as? [UIColor])?.count == 1
              && read?.value(forKey: "lineHeight") as? Double == 14 && read?.value(forKey: "underlinePresent") as? Bool == true
              && read?.value(forKey: "strikethroughPresent") as? Bool == true && read?.value(forKey: "formattingStyleKey") as? String == "s"
              && ["textAlignments", "textLists", "highlights"].allSatisfy { read?.value(forKey: $0) as? Set<String> == [$0] }, "a descriptor is read back with every value")
    }

    // Nothing was given to these, and they still read back.
    for name in ["Component", "ComponentGroup", "FormattingStyle", "ChangeValue"] {
        let empty = type(name).init()
        check(readings(empty).allSatisfy { $0 != nil } && copied(empty) !== empty, "an empty \(name) is read back and copied")
    }
    check(readings(type("ChangeValue").init()).allSatisfy { $0?.value(forKey: "changeType") == nil && $0?.value(forKey: "textAlignment") as? Int == 0 }, "a change of no kind")
}
