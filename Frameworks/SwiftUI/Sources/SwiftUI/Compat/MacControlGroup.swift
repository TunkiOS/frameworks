//
//  MacControlGroup.swift
//  SwiftUI
//
//  Status: Partial
//
//  ControlGroup and its styles on macOS: the controls in a row, and the
//  navigation style, which sets them closer. There is no label, and the
//  configuration's content has a body, where the SDK's is a primitive view.

#if os(macOS)
public import SwiftUICore

/// A type that decides how the control groups inside a view are drawn.
@MainActor
public protocol ControlGroupStyle {
    /// The view this style produces for one control group.
    associatedtype Body: View
    /// The parts of a control group that a style receives.
    typealias Configuration = ControlGroupStyleConfiguration

    /// Builds the view for a control group from its parts.
    @ViewBuilder func makeBody(configuration: Configuration) -> Body
}

/// What a control group hands to its style: a stand-in for its controls.
public struct ControlGroupStyleConfiguration {
    /// A view standing for the group's controls, for a style to place.
    public struct Content: View {
        fileprivate let row: @MainActor (Bool) -> AnyView
        /// The group's controls in a row with default spacing.
        public var body: some View { row(false) }
    }

    /// The controls of the group.
    public let content: Content
}

/// A control group style for navigation controls, such as back and forward:
/// the controls sit close together in one row.
public struct NavigationControlGroupStyle: ControlGroupStyle {
    /// Creates the navigation control group style.
    nonisolated public init() {}

    /// Lays the group's controls out in a tightly spaced row.
    public func makeBody(configuration: Configuration) -> some View {
        configuration.content.row(true)
    }
}

extension ControlGroupStyle where Self == NavigationControlGroupStyle {
    /// The style for groups of navigation controls.
    public static var navigation: Self { .init() }
}

private struct GroupStyleKey: EnvironmentKey {
    typealias Value = @MainActor (ControlGroupStyleConfiguration) -> AnyView
    static let defaultValue: Value = { AnyView($0.content) }
}

extension EnvironmentValues {
    fileprivate var groupStyle: GroupStyleKey.Value {
        get { self[GroupStyleKey.self] }
        set { self[GroupStyleKey.self] = newValue }
    }
}

extension View {
    /// Sets the style that control groups inside this view are drawn with.
    nonisolated public func controlGroupStyle<S: ControlGroupStyle>(_ style: S) -> some View {
        environment(\.groupStyle, { AnyView(style.makeBody(configuration: $0)) })
    }
}

/// Controls that belong together, shown as one unit by the current control
/// group style.
nonisolated public struct ControlGroup<Content: View>: View {
    @Environment(\.groupStyle) private var style
    private let content: Content

    /// Creates a group from the given controls.
    nonisolated public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    /// The group's controls as arranged by the style found in the environment.
    @MainActor public var body: some View {
        // Lay out the controls before erasing their type so a tuple of buttons
        // keeps its order and each button remains independently interactive.
        let controls = ControlGroupStyleConfiguration.Content { [content] compact in
            AnyView(HStack(spacing: compact ? 4 : nil) { content })
        }
        return style(.init(content: controls))
    }
}
#endif
