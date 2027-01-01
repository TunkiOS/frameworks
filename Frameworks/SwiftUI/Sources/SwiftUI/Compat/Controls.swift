//
//  Controls.swift
//  SwiftUI
//
//  Status: Implemented, interim
//
//  Picker, as a row that steps through its options when tapped; the
//  refresh action scroll views run; and file import, which shows nothing
//  yet.

#if os(iOS) || os(visionOS)
public import Foundation
public import SwiftUICore
public import UniformTypeIdentifiers

// MARK: - Modifiers without an effect yet

// MARK: - refreshable

/// An action that initiates a refresh operation: the action a view's
/// `refreshable` modifier gives the views in it. A scroll view pulled down
/// past its top runs it.
@available(SwiftUI_v3_0, *)
public struct RefreshAction: Sendable {
    let action: @Sendable () async -> Void

    public func callAsFunction() async {
        await action()
    }
}

struct RefreshActionKey: EnvironmentKey {
    static let defaultValue: RefreshAction? = nil
}

@available(SwiftUI_v3_0, *)
extension EnvironmentValues {
    /// A refresh action stored in a view's environment.
    public var refresh: RefreshAction? {
        get { self[RefreshActionKey.self] }
    }

    var refreshAction: RefreshAction? {
        get { self[RefreshActionKey.self] }
        set { self[RefreshActionKey.self] = newValue }
    }
}

@available(SwiftUI_v3_0, *)
extension View {
    /// Marks this view as refreshable: scroll views in it run the action
    /// when pulled down past their top.
    nonisolated public func refreshable(@_inheritActorContext action: @escaping @Sendable () async -> Void) -> some View {
        environment(\.refreshAction, RefreshAction(action: action))
    }
}

@available(SwiftUI_v2_0, *)
extension View {
    /// Presents a system interface for allowing the user to import an
    /// existing file. No interface is shown yet.
    public func fileImporter(
        isPresented: Binding<Bool>,
        allowedContentTypes: [UTType],
        allowsMultipleSelection: Bool,
        onCompletion: @escaping (_ result: Result<[URL], any Error>) -> Void
    ) -> some View {
        self
    }
}

#endif

// The task modifiers use SwiftUI's view lifecycle on macOS too.
#if os(iOS) || os(visionOS) || os(macOS)
public import SwiftUICore
// MARK: - _TaskModifier2

/// The modifier `task` uses from iOS 26, which names its task and may give
/// it an executor; it runs the action as `_TaskModifier` does.
@available(SwiftUI_v3_0, *)
public struct _TaskModifier2: ViewModifier {
    var name: String
    var priority: TaskPriority
    nonisolated(unsafe) var action: @isolated(any) () async -> Void

    @usableFromInline
    nonisolated init(
        name: String,
        executorPreference taskExecutor: (any TaskExecutor)?,
        priority: TaskPriority,
        action: sending @escaping @isolated(any) () async -> Void
    ) {
        self.name = name
        self.priority = priority
        self.action = action
    }

    public func body(content: Content) -> some View {
        nonisolated(unsafe) let action = action
        return content.modifier(_TaskModifier(priority: priority) { await action() })
    }
}
// MARK: - _TaskValueModifier2

/// The modifier `task(id:)` uses from iOS 26.4, which names its task and
/// may give it an executor; it runs the action as `_TaskValueModifier`
/// does, again whenever the identity changes.
@available(SwiftUI_v3_0, *)
public struct _TaskValueModifier2<ID>: ViewModifier where ID: Equatable {
    var id: ID
    var priority: TaskPriority
    nonisolated(unsafe) var action: @isolated(any) () async -> Void

    @usableFromInline
    nonisolated init(
        id: ID,
        name: String,
        executorPreference taskExecutor: (any TaskExecutor)?,
        priority: TaskPriority,
        action: sending @escaping @isolated(any) () async -> Void
    ) {
        self.id = id
        self.priority = priority
        self.action = action
    }

    public func body(content: Content) -> some View {
        nonisolated(unsafe) let action = action
        return content.modifier(_TaskValueModifier(value: id, priority: priority) { await action() })
    }
}

/// `_TaskValueModifier.init(value:priority:action:)` under the name apps
/// built against Apple's SDK call, whose action is `@Sendable` in the
/// mangling; this module's own initializer mangles without it.
@available(SwiftUI_v3_0, *)
@_silgen_name("$s7SwiftUI18_TaskValueModifierV5value8priority6actionACyxGx_ScPyyYaYbctcfC")
public func _compatTaskValueModifierInit<Value>(
    value: Value,
    priority: TaskPriority,
    action: @escaping @Sendable () async -> Void
) -> _TaskValueModifier<Value> where Value: Equatable {
    _TaskValueModifier(value: value, priority: priority, action: action)
}
#endif
