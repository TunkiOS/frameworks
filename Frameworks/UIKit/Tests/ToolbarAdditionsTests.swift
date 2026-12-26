import Foundation
import UIKit

// UIKit's additions to AppKit's toolbar and Touch Bar classes on Mac Catalyst,
// as a Swift program has them through UIKit's module alone. What they do is
// recorded against the system's frameworks in CatalystToolbarAdditions.m;
// here are the names Swift gives them, and the item that shows a view, which
// the system's UIKit does not make in a program with no running application.

@MainActor func runToolbarAdditionsTests() {
#if targetEnvironment(macCatalyst)
    // The item that shows a view keeps the view it is given, and the one set later.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
    let item = NSUIViewToolbarItem(itemIdentifier: NSToolbarItem.Identifier("org.example.view"), uiView: view)
    check(item.uiView === view && item.itemIdentifier.rawValue == "org.example.view", "a view toolbar item keeps its identifier and its view")
    check(view.superview == nil, "and does not move the view anywhere by itself")
    let other = UIView()
    item.uiView = other
    check(item.uiView === other, "a view that is set replaces the first")
    check((item as NSToolbarItem).label == "", "it is a toolbar item, with no label of its own")

    // A toolbar item made from a bar button item.
    let titled = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("org.example.titled"), barButtonItem: UIBarButtonItem(title: "Hello", style: .plain, target: nil, action: nil))
    check(titled.label == "Hello" && titled.paletteLabel == "Hello" && titled.title == "Hello" && titled.toolTip == "Hello" && !titled.isBordered,
          "the bar button item's title is the label, the title and the help text")
    let add = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("org.example.add"), barButtonItem: UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil))
    check(add.label == "Add" && add.title == "" && add.image != nil && add.isBordered, "a system item has its name as label and its symbol as image")
    // Apple documents that a custom view is taken since macOS 13. The system's view item raises in a
    // program with no running application, so the record cannot hold this.
    let custom = UIView()
    let shown = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("org.example.custom"), barButtonItem: UIBarButtonItem(customView: custom))
    check((shown as? NSUIViewToolbarItem)?.uiView === custom && shown.itemIdentifier.rawValue == "org.example.custom",
          "a bar button item with a custom view gives the item that shows that view")
    let menu = UIMenu(title: "Menu", children: [])
    let withMenu = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("org.example.menu"), barButtonItem: UIBarButtonItem(title: "More", menu: menu))
    check((withMenu as? NSMenuToolbarItem)?.itemMenu.title == "Menu" && (withMenu as? NSMenuToolbarItem)?.itemMenu !== menu, "a menu makes it a menu toolbar item with a copy of the menu")

    // The menu form representation and the sharing items' configurations.
    let plain = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("org.example.plain"))
    check(plain.itemMenuFormRepresentation == nil, "a new item has no menu form representation")
    plain.itemMenuFormRepresentation = menu
    check(plain.itemMenuFormRepresentation?.title == "Menu" && plain.itemMenuFormRepresentation !== menu, "and keeps a copy of the one set")
    let configuration = UIActivityItemsConfiguration(objects: ["text" as NSString])
    let touch = NSSharingServicePickerTouchBarItem(identifier: NSTouchBarItem.Identifier("org.example.touch"))
    touch.activityItemsConfiguration = configuration
    check(touch.activityItemsConfiguration === configuration, "a sharing Touch Bar item keeps its configuration")

    // The identifiers of the separators that follow a sidebar.
    check(NSToolbarItem.Identifier.primarySidebarTrackingSeparatorItemIdentifier.rawValue == "NSToolbarPrimarySidebarTrackingSeparatorItem"
          && NSToolbarItem.Identifier.supplementarySidebarTrackingSeparatorItemIdentifier.rawValue == "NSToolbarSupplementarySidebarTrackingSeparatorItem",
          "the tracking separators are toolbar item identifiers")

    // A responder provides a Touch Bar.
    let responder = UIResponder()
    let provider: NSTouchBarProvider = responder
    check(provider.touchBar == nil, "a responder is a Touch Bar provider, with no bar of its own")
    let bar = NSTouchBar()
    responder.touchBar = bar
    check(provider.touchBar === bar, "and provides the bar it is set")
#endif
}
