//
//  ToolbarBehaviors.swift
//  SwiftUI
//
//  Status: Implemented, mostly inert
//
//  More toolbar content and the options that tune bars: customizable
//  content, the system's default items, spacers, overflow menus, further
//  placements, and how bars minimize, hide or lay out, for toolbars, search
//  fields and tab bars. This implementation's bars are a navigation bar with leading,
//  centered and trailing items and a tab bar; they don't minimize, can't be
//  customized and have no subtitle, so most of what is here is taken and
//  ignored. What does have an effect: an overflow menu shows as a menu in
//  the bar, pinned trailing and title placements put items trailing and in
//  the middle, and `toolbarVisibility` hides bars as `toolbar(_:for:)` does.

#if os(iOS) || os(visionOS)
@_spi(ForSwiftUIOnly)
public import SwiftUICore

// MARK: - Content that shows nothing

private protocol CompatPrimitiveToolbarContent: PrimitiveToolbarContent {}

extension CompatPrimitiveToolbarContent {
    nonisolated public static func _makeContent(
        content: _GraphValue<Self>, inputs: _GraphInputs, resolved: inout _ToolbarItemList
    ) {}

    nonisolated public static func _makeToolbar(
        content: _GraphValue<Self>, inputs: _ToolbarInputs
    ) -> _ToolbarOutputs {
        _ToolbarOutputs(preferences: .init(), nextImplicitID: inputs.implicitID)
    }
}

/// Stands for one of the system's own toolbar items, to give it another
/// placement. This implementation's bars place the title and the search field
/// themselves, so this adds no item and moves none.
@available(SwiftUI_v1_0, *)
nonisolated public struct DefaultToolbarItem: ToolbarContent, ResolvedToolbarContent {
    var kind: ToolbarDefaultItemKind
    var placement: ToolbarItemPlacement

    /// Creates the stand-in for the system item of the given kind.
    nonisolated public init(kind: ToolbarDefaultItemKind, placement: ToolbarItemPlacement = .automatic) {
        self.kind = kind
        self.placement = placement
    }

    nonisolated public var body: some ToolbarContent {
        EmptyToolbarContent()
    }

    var resolvedItems: [ResolvedToolbarItem] { [] }
}

@available(*, unavailable)
extension DefaultToolbarItem: Sendable {}

// MARK: - Spacers

/// How much room a spacer takes: as much as there is, or a set amount.
@available(SwiftUI_v1_0, *)
public struct SpacerSizing: Sendable {
    var isFixed: Bool

    /// The spacer grows to fill the room between its neighbours.
    public static let flexible = SpacerSizing(isFixed: false)

    /// The spacer keeps a standard width.
    public static let fixed = SpacerSizing(isFixed: true)
}

/// Space between the items of a toolbar. This implementation's bars lay their items out
/// in three groups with a set spacing, so a spacer adds nothing to them.
@available(SwiftUI_v1_0, *)
nonisolated public struct ToolbarSpacer: CompatPrimitiveToolbarContent, CustomizableToolbarContent, ResolvedToolbarContent {
    public typealias Body = Never

    var sizing: SpacerSizing
    var placement: ToolbarItemPlacement

    /// Creates a spacer of the given sizing in a part of the toolbar.
    nonisolated public init(_ sizing: SpacerSizing = .flexible, placement: ToolbarItemPlacement = .automatic) {
        self.sizing = sizing
        self.placement = placement
    }

    var resolvedItems: [ResolvedToolbarItem] { [] }
}

@available(*, unavailable)
extension ToolbarSpacer: Sendable {}

// MARK: - Overflow menu

/// Actions kept in the toolbar's "more" menu. Here they are the items of a
/// menu at the trailing end of the navigation bar, under a label of three
/// dots.
@available(SwiftUI_v1_0, *)
nonisolated public struct ToolbarOverflowMenu<Content>: CompatPrimitiveToolbarContent, CustomizableToolbarContent, ResolvedToolbarContent where Content: View {
    public typealias Body = Never

    var content: Content

    /// Creates an overflow menu holding the given actions.
    nonisolated public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var resolvedItems: [ResolvedToolbarItem] {
        MainActor.assumeIsolated {
            let menu = Menu {
                content
            } label: {
                Text(verbatim: "\u{2022}\u{2022}\u{2022}")
            }
            return [ResolvedToolbarItem(placement: .primaryAction, view: AnyView(menu))]
        }
    }
}

@available(*, unavailable)
extension ToolbarOverflowMenu: Sendable {}

// MARK: - Visibility priority and margins

/// How readily an item stays in the bar when room runs out. This implementation's bars
/// never move items to an overflow menu, so the priority changes nothing.
@available(SwiftUI_v1_0, *)
public struct ToolbarItemVisibilityPriority: Hashable, Sendable {
    var level: Int

    /// The system decides when the item leaves the bar.
    public static let automatic = ToolbarItemVisibilityPriority(level: 0)

    /// The item is among the last to leave the bar.
    public static let high = ToolbarItemVisibilityPriority(level: 1)
}

@available(SwiftUI_v1_0, *)
extension ToolbarContent {
    /// Sets how readily the content stays visible when the bar is short of
    /// room; all of this implementation's items stay.
    @MainActor
    @preconcurrency
    public func visibilityPriority(_ priority: ToolbarItemVisibilityPriority) -> some ToolbarContent {
        self
    }

    /// Removes the margins the bar keeps around the content; This implementation's bars
    /// keep their spacing.
    nonisolated public func contentMarginsRemoved(_ removed: Bool = true) -> some ToolbarContent {
        self
    }
}

// MARK: - Placements

@available(SwiftUI_v1_0, *)
extension ToolbarItemPlacement {
    /// The trailing edge of the top bar, for items that stay there rather
    /// than moving to an overflow menu: the bar's trailing items here.
    public static let topBarPinnedTrailing = ToolbarItemPlacement(role: .navigationBarTrailing)

    /// The place of the bar's title, which `title` resolves to: the middle
    /// of the bar here, as `principal`.
    @usableFromInline
    static let _title = ToolbarItemPlacement(role: .principal)

    /// The place of the bar's subtitle. This implementation's bar has none, and items
    /// placed there are not shown.
    public static let subtitle = ToolbarItemPlacement(role: .marker)
}

// MARK: - How bars minimize and lay out

/// When a bar shrinks out of the way as content scrolls. This implementation's bars keep
/// their size.
@available(SwiftUI_v1_0, *)
public struct ToolbarMinimizationBehavior: Hashable, Sendable {
    var rawValue: Int

    /// The system's choice for the bar.
    public static var automatic: ToolbarMinimizationBehavior {
        ToolbarMinimizationBehavior(rawValue: 0)
    }

    /// The bar never minimizes.
    public static let never = ToolbarMinimizationBehavior(rawValue: 3)
}

/// Whether a toolbar may stand along a vertical edge. This implementation's toolbars are
/// horizontal.
@available(SwiftUI_v1_0, *)
public struct ToolbarVerticalBehavior: Hashable, Sendable {
    var rawValue: Int

    /// The system's choice for the toolbar.
    public static let automatic = ToolbarVerticalBehavior(rawValue: 0)

    /// The toolbar stays horizontal.
    public static let disabled = ToolbarVerticalBehavior(rawValue: 1)
}

@available(SwiftUI_v1_0, *)
extension View {

    /// Sets when the given bars minimize; This implementation's bars don't.
    nonisolated public func toolbarMinimizationBehavior(_ behavior: ToolbarMinimizationBehavior, for bars: ToolbarPlacement...) -> some View {
        self
    }

    /// Gives the navigation title a menu of the given actions. This implementation's
    /// title can't be tapped, and the menu isn't shown.
    nonisolated public func toolbarTitleMenu<C>(@ViewBuilder content: () -> C) -> some View where C: View {
        self
    }

    /// Sets whether the toolbar may stand along a vertical edge; This implementation's
    /// toolbars are horizontal.
    nonisolated public func toolbarVerticalBehavior(_ behavior: ToolbarVerticalBehavior) -> some View {
        self
    }

}

// MARK: - Search

/// What the toolbar does while a search is presented.
@available(SwiftUI_v1_0, *)
public struct SearchPresentationToolbarBehavior {
    var avoidsHidingContent: Bool

    /// The system's choice.
    public static var automatic: SearchPresentationToolbarBehavior {
        SearchPresentationToolbarBehavior(avoidsHidingContent: false)
    }

    /// The bar keeps its title and items while searching.
    public static var avoidHidingContent: SearchPresentationToolbarBehavior {
        SearchPresentationToolbarBehavior(avoidsHidingContent: true)
    }
}

@available(*, unavailable)
extension SearchPresentationToolbarBehavior: Sendable {}

/// How a search field in a toolbar shows itself.
@available(SwiftUI_v1_0, *)
public struct SearchToolbarBehavior: Hashable, Sendable {
    var rawValue: Int

    /// The search field may shrink to a button.
    public static var minimize: SearchToolbarBehavior {
        SearchToolbarBehavior(rawValue: 1)
    }
}

@available(SwiftUI_v1_0, *)
extension View {
    /// Sets what the toolbar does while a search is presented. This implementation's
    /// search field sits above the content and leaves the bar as it is.
    nonisolated public func searchPresentationToolbarBehavior(_ behavior: SearchPresentationToolbarBehavior) -> some View {
        self
    }

    /// Sets how the search field shows itself in the toolbar; This implementation's is
    /// always a whole field.
    nonisolated public func searchToolbarBehavior(_ behavior: SearchToolbarBehavior) -> some View {
        self
    }
}

// MARK: - Tab bar

/// When a tab bar shrinks out of the way as content scrolls. This implementation's tab
/// bar keeps its size.
@available(SwiftUI_v1_0, *)
public struct TabBarMinimizeBehavior: Hashable, Sendable {
    var rawValue: Int

    /// The system's choice for the tab bar.
    public static let automatic = TabBarMinimizeBehavior(rawValue: 0)
}

@available(SwiftUI_v1_0, *)
extension View {
    /// Sets when the tab bar minimizes; This implementation's doesn't.
    nonisolated public func tabBarMinimizeBehavior(_ behavior: TabBarMinimizeBehavior) -> some View {
        self
    }
}

#endif
