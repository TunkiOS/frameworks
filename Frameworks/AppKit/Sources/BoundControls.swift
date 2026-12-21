#if os(macOS)
import AppKitPrivate
import Foundation

// The bindings a control applies in its own way, rather than through a
// setter of the binding's name: conditions joined from several bindings
// (enabled, enabled2, …), text made of a pattern of several values, a
// pop-up button's items and choice, a segmented control's, a matrix's or a
// tab view's choice, a combo box's list, a progress indicator's animation
// and a text field's placeholders.

extension KeyValueBinding {
    /// Applies the binding's value where the receiver has a way of its own;
    /// false leaves it to the binding's setter.
    func applySpecially(_ value: Any?, to target: NSObject) -> Bool {
        switch kind {
        case "enabled", "hidden", "editable":
            guard !siblings.isEmpty else { return false }
            return applyConditions(to: target)
        case "displayPatternValue", "displayPatternTitle":
            return applyPattern(to: target)
        case "animate":
            guard let indicator = target as? NSProgressIndicator else { return false }
            if Self.truth(value) { indicator.startAnimation(nil) } else { indicator.stopAnimation(nil) }
            return true
        case "value" where target is NSTextField:
            return applyText(value, to: target as! NSTextField)
        case "content", "contentObjects", "contentValues":
            if let popUp = target as? NSPopUpButton {
                fill(popUp)
                return true
            }
            if let combo = target as? NSComboBox, kind != "contentObjects" {
                // The list alone changes, not the text.
                combo.removeAllItems()
                if let list = value as? [Any] { combo.addItems(withObjectValues: list) }
                return true
            }
            return false
        case "selectedIndex", "selectedTag", "selectedObject", "selectedValue":
            if let popUp = target as? NSPopUpButton {
                choose(value, in: popUp)
                return true
            }
            if let segmented = target as? NSSegmentedControl, kind == "selectedIndex" || kind == "selectedTag" {
                guard let number = value as? NSNumber else { return true }
                if kind == "selectedIndex" { segmented.selectedSegment = number.intValue } else { segmented.selectSegment(withTag: number.intValue) }
                return true
            }
            if kind == "selectedTag", let matrix = target as? NSMatrix {
                if let number = value as? NSNumber { _ = matrix.selectCell(withTag: number.intValue) }
                return true
            }
            if kind == "selectedIndex", let tabs = target as? NSTabView {
                if let number = value as? NSNumber, tabs.tabViewItems.indices.contains(number.intValue) {
                    tabs.selectTabViewItem(tabs.tabViewItems[number.intValue])
                }
                return true
            }
            return false
        case "selectedIdentifier", "selectedLabel":
            guard let tabs = target as? NSTabView else { return false }
            // With no such tab the one shown stays.
            guard let value else { return true }
            if kind == "selectedLabel" {
                let label = String(describing: value)
                if let item = tabs.tabViewItems.first(where: { $0.label == label }) { tabs.selectTabViewItem(item) }
            } else if let item = tabs.tabViewItems.first(where: { ($0.identifier as AnyObject?)?.isEqual(value) == true }) {
                tabs.selectTabViewItem(item)
            }
            return true
        default:
            return false
        }
    }

    /// The receiver's other bindings of the same kind.
    private var siblings: [KeyValueBinding] {
        guard let receiver else { return [] }
        return BindingTable.bindings(of: receiver).values.filter { $0 !== self && $0.kind == kind }
    }

    /// Enabled and editable when all the conditions hold, hidden when any does.
    private func applyConditions(to target: NSObject) -> Bool {
        guard target.responds(to: NSSelectorFromString(BindingRules.setterName(for: kind))) else { return true }
        let conditions = ([self] + siblings).map { Self.truth($0.currentValue()) }
        target.setValue(NSNumber(value: BindingRules.combine(conditions, kind: kind)), forKey: kind)
        return true
    }

    /// "%{value1}@ of %{value2}@" with each bound value in its place; one
    /// that is not bound yet stays as it is written.
    private func applyPattern(to target: NSObject) -> Bool {
        let all = [self] + siblings
        let patterns = all.sorted { $0.name < $1.name }.compactMap { $0.option("NSDisplayPattern") as? String }
        guard let pattern = patterns.first else { return true }
        let key = BindingRules.patternKey(forKind: kind)
        var values: [String: String] = [:]
        for binding in all {
            values[BindingRules.number(of: binding.name)] = binding.currentValue().map { String(describing: $0) } ?? ""
        }
        let text = BindingRules.fill(pattern: pattern, key: key, values: values)
        if key == "value", let control = target as? NSControl {
            control.stringValue = text
        } else if target.responds(to: NSSelectorFromString("setTitle:")) {
            target.setValue(text, forKey: "title")
        }
        return true
    }

    /// A text field's value: a placeholder for nothing, no selection or
    /// several values is shown as the field's placeholder, with no text.
    ///
    /// QUIRK: a text field bound with a null placeholder, or to a controller's
    /// selection with none or several selected, is left empty and shows the
    /// placeholder as its placeholder string; observed on macOS 27.0.1 with
    /// NSTextField bound to a dictionary and to an NSArrayController, pinned
    /// by BindingTests.
    private func applyText(_ value: Any?, to field: NSTextField) -> Bool {
        guard let observed else { return false }
        let bound = read(keyPath, of: observed)
        let placeholder: Any?
        if bound is SelectionMarker {
            placeholder = value
        } else if bound == nil || bound is NSNull, let null = option("NSNullPlaceholder"), option("NSValueTransformerName") == nil,
                  option("NSValueTransformer") == nil {
            placeholder = null
        } else {
            return false
        }
        field.objectValue = nil
        field.placeholderString = placeholder.map { String(describing: $0) }
        return true
    }

    // MARK: Pop-up buttons

    /// The button's items: a title for each of the contentValues (or of the
    /// content), standing for the contentObjects' object, its tag its index.
    private func fill(_ popUp: NSPopUpButton) {
        guard let receiver else { return }
        let bindings = BindingTable.bindings(of: receiver)
        let content = bindings["content"]
        // The objects and titles have to be the content's own.
        func belonging(_ name: String) -> KeyValueBinding? {
            guard let binding = bindings[name] else { return nil }
            guard let content else { return binding }
            return binding.keyPath == content.keyPath || binding.keyPath.hasPrefix(content.keyPath + ".") ? binding : nil
        }
        let titles = belonging("contentValues") ?? content ?? belonging("contentObjects")
        let objects = belonging("contentObjects") ?? content
        let shown = titles?.currentValue() as? [Any]
        let represented = objects?.currentValue() as? [Any] ?? []
        let selected = popUp.indexOfSelectedItem
        let menu = popUp.menu ?? NSMenu(title: "")
        menu.removeAllItems()
        func add(_ title: String, tag: Int, object: Any?) {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.tag = tag
            item.representedObject = object
            menu.addItem(item)
        }
        if let shown {
            for (index, value) in shown.enumerated() {
                // With titles alone, an item stands for its index.
                let object: Any? = objects == nil ? NSNumber(value: index) : represented.indices.contains(index) ? represented[index] : nil
                add(String(describing: value), tag: index, object: object)
            }
        } else {
            add(objects == nil ? "" : "No Value", tag: -1, object: objects == nil ? "No Value" : nil)
        }
        if popUp.menu !== menu { popUp.menu = menu }
        if let choice = ["selectedIndex", "selectedTag", "selectedObject", "selectedValue"].lazy.compactMap({ bindings[$0] }).first {
            choice.placeholderItem = nil
            choice.update()
        } else {
            popUp.selectItem(at: menu.items.indices.contains(selected) ? selected : 0)
        }
    }

    /// Chooses the item the value is for. A value no item has gets an item of
    /// its own at the end, gone once another is chosen.
    private func choose(_ value: Any?, in popUp: NSPopUpButton) {
        if let placeholderItem {
            popUp.menu?.removeItem(placeholderItem)
            self.placeholderItem = nil
        }
        let items = popUp.itemArray
        func isEqual(_ one: Any?, _ other: Any?) -> Bool {
            guard let one, let other else { return one == nil && other == nil }
            return (one as AnyObject) === (other as AnyObject) || (one as AnyObject).isEqual(other)
        }
        var index: Int?
        var title = "", tag = -1
        switch kind {
        case "selectedIndex":
            guard let wanted = (value as? NSNumber)?.intValue else { return }
            let bound = receiver.map { BindingTable.bindings(of: $0) } ?? [:]
            if items.indices.contains(wanted) {
                index = wanted
            } else if wanted < 0 || bound["content"] != nil || bound["contentValues"] != nil {
                return popUp.selectItem(at: -1)
            }
        case "selectedTag":
            guard let wanted = (value as? NSNumber)?.intValue else { return }
            index = items.firstIndex { $0.tag == wanted }
        case "selectedObject":
            index = value.flatMap { value in items.firstIndex { isEqual($0.representedObject, value) } }
            title = value.map { String(describing: $0) } ?? "No Value"
            tag = 0
        default:
            title = value.map { String(describing: $0) } ?? ""
            index = value == nil ? nil : items.firstIndex { $0.title == title }
        }
        if index == nil, let menu = popUp.menu {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.tag = tag
            menu.addItem(item)
            placeholderItem = item
            index = menu.numberOfItems - 1
        }
        popUp.selectItem(at: index ?? -1)
    }
}

extension BindingTable {
    /// What the user chose in a control, to the objects its choice is bound to.
    static func pushChoice(of control: NSControl) {
        let bound = bindings(of: control)
        guard !bound.isEmpty else { return }
        if let popUp = control as? NSPopUpButton {
            let item = popUp.selectedItem
            bound["selectedIndex"]?.push(NSNumber(value: popUp.indexOfSelectedItem))
            bound["selectedTag"]?.push(item.map { NSNumber(value: $0.tag) })
            bound["selectedObject"]?.push(item?.representedObject)
            bound["selectedValue"]?.push(item?.title)
        } else if let segmented = control as? NSSegmentedControl {
            let selected = segmented.selectedSegment
            bound["selectedIndex"]?.push(NSNumber(value: selected))
            if selected >= 0 { bound["selectedTag"]?.push(NSNumber(value: segmented.tag(forSegment: selected))) }
        } else if let matrix = control as? NSMatrix {
            bound["selectedTag"]?.push(NSNumber(value: matrix.selectedTag()))
        }
    }

    /// The tab the user chose, to the objects the tab view's choice is bound to.
    static func pushChoice(of tabs: NSTabView) {
        let bound = bindings(of: tabs)
        guard !bound.isEmpty, let item = tabs.selectedTabViewItem else { return }
        bound["selectedIndex"]?.push(tabs.tabViewItems.firstIndex { $0 === item }.map { NSNumber(value: $0) })
        bound["selectedIdentifier"]?.push(item.identifier)
        bound["selectedLabel"]?.push(item.label)
    }
}
#endif
