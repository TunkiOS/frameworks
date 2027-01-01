//
//  CommandMenu.swift
//  SwiftUI
//
//  Status: Partial
//
//  CommandMenu on macOS: a top-level menu of the menu bar, made as a command
//  group with a placement of its own. Each CommandMenu value gets a new
//  placement, so a menu is rebuilt when its commands are made again.

#if os(macOS)
import Foundation
public import SwiftUICore

@available(SwiftUI_v2_0, *)
extension CommandGroupPlacement {
    fileprivate init(menuTitle: Text) {
        menuTitle.assertUnstyled()
        name = menuTitle
        id = UUID()
    }
}

@available(SwiftUI_v2_0, *)
extension CommandGroup {
    fileprivate init(menu: CommandGroupPlacement, content: Content) {
        change = CommandOperation(mutation: .topLevel, placement: menu, content: content)
    }
}

/// A menu of its own in the app's menu bar, placed among the app's other
/// top-level menus, with the given title and items.
@available(SwiftUI_v2_0, *)
public struct CommandMenu<Content: View>: Commands {
    private let group: CommandGroup<Content>

    /// Creates a menu titled by a text view, holding the given controls as
    /// its items.
    public init(_ name: Text, @ViewBuilder content: () -> Content) {
        // Keep the placement stable across body reads. The menu bar resolves
        // its Text in the current environment when building the menu.
        group = CommandGroup(menu: CommandGroupPlacement(menuTitle: name), content: content())
    }

    /// Creates a menu whose title is looked up from a localized string key.
    public init(_ nameKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.init(Text(nameKey), content: content)
    }

    /// Creates a menu titled by a string used as it is, without localization.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ name: S, @ViewBuilder content: () -> Content) {
        self.init(Text(verbatim: String(name)), content: content)
    }

    /// The commands that make up the menu: one group placed as a menu of
    /// its own.
    public var body: some Commands { group }
}
#endif
