//
//  Toolbar.swift
//  SwiftUI
//
//  Status: Implemented
//
//  Toolbar content: items with a placement, which `toolbar` draws over the
//  enclosing navigation stack's bar, leading, centered or trailing, as
//  `navigationBarItems` does. Items for the keyboard or the bottom bar
//  aren't shown. Toolbar content's graph-making requirements are there for
//  the ABI; toolbars read the items' values instead.

#if os(iOS) || os(visionOS)
public import SwiftUICore

// MARK: - ToolbarContent
/// An item or group that can render in this implementation’s navigation bar.
@MainActor
protocol ResolvedToolbarContent {
    var resolvedItems: [ResolvedToolbarItem] { get }
}

struct ResolvedToolbarItem {
    var placement: ToolbarItemPlacement
    var view: AnyView
}

extension ToolbarItem: ResolvedToolbarContent {
    var resolvedItems: [ResolvedToolbarItem] {
        MainActor.assumeIsolated { [.init(placement: placement, view: AnyView(content))] }
    }
}

extension ToolbarItemGroup: ResolvedToolbarContent {
    var resolvedItems: [ResolvedToolbarItem] {
        MainActor.assumeIsolated { [.init(placement: placement, view: AnyView(HStack(spacing: 16) { content }))] }
    }
}

extension TupleToolbarContent: ResolvedToolbarContent {
    var resolvedItems: [ResolvedToolbarItem] {
        MainActor.assumeIsolated {
            Mirror(reflecting: value).children.flatMap { child in
                (child.value as? any ToolbarContent)?.resolvedItems ?? []
            }
        }
    }
}

@available(SwiftUI_v5_5, *)
extension LimitedAvailabilityToolbarContent: ResolvedToolbarContent {
    var resolvedItems: [ResolvedToolbarItem] { storage.compatResolvedItems }
}

extension ToolbarItemPlacement {
    enum BarSlot { case leading, principal, trailing }

    var barSlot: BarSlot? {
        switch role {
        case .navigation, .navigationBarLeading, ._navigationBarLeading, .cancellationAction: .leading
        case .principal: .principal
        case .keyboard, .bottomBar, .status, .marker: nil
        default: .trailing
        }
    }
}

extension ToolbarContent {
    /// The items this content shows, through its body when it isn't an
    /// item itself.
    @MainActor
    var resolvedItems: [ResolvedToolbarItem] {
        if let content = self as? ResolvedToolbarContent {
            return content.resolvedItems
        }
        if Body.self == Never.self {
            return []
        }
        return body.resolvedItems
    }
}

// MARK: - Navigation and tab bars
@available(SwiftUI_v2_0, *)
extension View {
    nonisolated func compatToolbarVisibility(_ visibility: Visibility, bars: [ToolbarPlacement]) -> some View {
        let roles = bars.map(\.storage)
        let navigation = roles.isEmpty || roles.contains(.automatic) || roles.contains(.role(.navigationBar))
        let tabs = roles.contains(.role(.tabBar))
        let hidden = visibility == .hidden
        return transformPreference(StackBarHiddenKey.self) { if navigation { $0 = $0 ?? hidden } }
            .transformPreference(TabBarHiddenKey.self) { if tabs { $0 = $0 ?? hidden } }
    }

    /// Populates the toolbar or navigation bar with the specified items.
    nonisolated func compatToolbar<Content>(@ToolbarContentBuilder content: () -> Content) -> some View where Content: ToolbarContent {
        let items = MainActor.assumeIsolated { content().resolvedItems }
        func views(_ slot: ToolbarItemPlacement.BarSlot) -> [AnyView] {
            items.filter { $0.placement.barSlot == slot }.map(\.view)
        }
        return modifier(NavigationBarItemsModifier(
            leading: HStack(spacing: 16) { ForEach(views(.leading).indices, id: \.self) { views(.leading)[$0] } },
            trailing: HStack(spacing: 16) { ForEach(views(.trailing).indices, id: \.self) { views(.trailing)[$0] } },
            principal: views(.principal).first
        ))
    }
}

/// Whether the shown page hides the navigation bar.
struct StackBarHiddenKey: PreferenceKey {
    static let defaultValue: Bool? = nil
    static func reduce(value: inout Bool?, nextValue: () -> Bool?) {
        value = value ?? nextValue()
    }
}

/// Whether the shown tab hides the tab bar.
struct TabBarHiddenKey: PreferenceKey {
    static let defaultValue: Bool? = nil
    static func reduce(value: inout Bool?, nextValue: () -> Bool?) {
        value = value ?? nextValue()
    }
}

/// Whether the shown page hides the bar's back button.
struct StackBackButtonHiddenKey: PreferenceKey {
    static let defaultValue: Bool? = nil
    static func reduce(value: inout Bool?, nextValue: () -> Bool?) {
        value = value ?? nextValue()
    }
}

// MARK: - NavigationBarItem

/// A configuration for a navigation bar that represents a view at the top
/// of a navigation stack.
@available(SwiftUI_v1_0, *)
public struct NavigationBarItem: Sendable {
    /// A style for displaying the title of a navigation bar.
    public enum TitleDisplayMode: Sendable {
        case automatic
        case inline
        case large
    }
}

@available(SwiftUI_v1_0, *)
extension View {
    /// Hides the navigation bar for this view.
    nonisolated public func navigationBarHidden(_ hidden: Bool) -> some View {
        transformPreference(StackBarHiddenKey.self) { $0 = $0 ?? hidden }
    }

    /// Hides the navigation bar back button for the view.
    nonisolated public func navigationBarBackButtonHidden(_ hidesBackButton: Bool = true) -> some View {
        transformPreference(StackBackButtonHiddenKey.self) { $0 = $0 ?? hidesBackButton }
    }

    /// Configures the title display mode for this view. Titles are always
    /// shown inline in the bar here.
    nonisolated public func navigationBarTitleDisplayMode(_ displayMode: NavigationBarItem.TitleDisplayMode) -> some View {
        self
    }
}
extension _ConditionalContent: ResolvedToolbarContent where TrueContent: ToolbarContent, FalseContent: ToolbarContent {
    var resolvedItems: [ResolvedToolbarItem] {
        MainActor.assumeIsolated {
            switch storage {
            case let .trueContent(content): content.resolvedItems
            case let .falseContent(content): content.resolvedItems
            }
        }
    }
}


// MARK: - Newer toolbar modifiers

/// How a toolbar item lays out along the bar.
@available(SwiftUI_v6_0, *)
public struct ToolbarItemAxisBehavior: Hashable, Sendable {
    let rawValue: Int
    public static var automatic: ToolbarItemAxisBehavior { ToolbarItemAxisBehavior(rawValue: 0) }
    public static var horizontalOnly: ToolbarItemAxisBehavior { ToolbarItemAxisBehavior(rawValue: 1) }
    public static var verticalPreferred: ToolbarItemAxisBehavior { ToolbarItemAxisBehavior(rawValue: 2) }
}

@available(SwiftUI_v6_0, *)
extension ToolbarContent {
    /// Sets how the content lays out along the bar; This implementation's bars are
    /// horizontal.
    nonisolated public func axisBehavior(_ behavior: ToolbarItemAxisBehavior) -> some ToolbarContent {
        self
    }

    /// Sets whether the items share a background; This implementation draws none.
    nonisolated public func sharedBackgroundVisibility(_ visibility: Visibility) -> some ToolbarContent {
        self
    }
}

@available(SwiftUI_v6_0, *)
extension EnvironmentValues {
    /// The edge of a vertical toolbar the view is in; This implementation's toolbars are
    /// horizontal.
    public var toolbarVerticalEdge: HorizontalEdge? { nil }
}

#endif
