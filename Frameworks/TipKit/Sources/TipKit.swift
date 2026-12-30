// TipKit's Swift API, as far as apps declare tips with it: there is no
// datastore here, so no rule is ever met, every tip stays pending and a
// tip's view shows nothing. The declarations follow the iOS SDK's TipKit
// interface, so apps built against Apple's bind to them by the same symbols.

public import Foundation
@_exported public import SwiftUI
#if canImport(UIKit) && !os(macOS)
public import UIKit
#endif

// MARK: - Tips

@available(iOS 17.0, *)
/// Namespace for the types and functions that set up and drive tips.
@frozen public enum Tips {}

@available(iOS 17.0, *)
extension Tips: @unchecked Sendable {}

@available(iOS 17.0, *)
extension Tips {
    /// Loads the datastore: there is none.
    public static func configure(_ configuration: [ConfigurationOption] = []) throws {}

    /// Clears stored tip state; there is none to clear.
    public static func resetDatastore() throws {}
    /// Testing hook that would force every tip to display; has no effect here.
    public static func showAllTipsForTesting() {}
    /// Testing hook that would force the listed tips to display; has no effect here.
    public static func showTipsForTesting(_ tips: [any Tip.Type]) {}
    /// Testing hook that would hide every tip; has no effect here.
    public static func hideAllTipsForTesting() {}
    /// Testing hook that would hide the listed tips; has no effect here.
    public static func hideTipsForTesting(_ tips: [any Tip.Type]) {}
}

@available(iOS 17.0, *)
extension Tips {
    /// One setting passed to `Tips.configure(_:)`.
    public struct ConfigurationOption: Sendable {
        init() {}
    }
}

@available(iOS 17.0, *)
extension Tips.ConfigurationOption {
    /// Option choosing where tip state would be stored.
    public static func datastoreLocation(_ storeLocation: DatastoreLocation) -> Tips.ConfigurationOption { Tips.ConfigurationOption() }

    /// A place where tip state can be kept.
    public struct DatastoreLocation: Equatable, Sendable {
        let url: URL?

        /// The default location inside the app's own storage.
        public static var applicationDefault: DatastoreLocation { DatastoreLocation(url: nil) }
        /// A location in the app group container with the given identifier.
        public static func groupContainer(identifier: String) throws -> DatastoreLocation { DatastoreLocation(url: nil) }
        /// A location at an explicit file URL.
        public static func url(_ url: URL) -> DatastoreLocation { DatastoreLocation(url: url) }
    }

    /// Option choosing a CloudKit container for syncing tip state.
    public static func cloudKitContainer(_ cloudKitContainer: CloudKitContainer?) -> Tips.ConfigurationOption { Tips.ConfigurationOption() }

    /// A CloudKit container that tip state could sync through.
    public struct CloudKitContainer: Equatable, Sendable {
        let name: String?

        /// The container the app uses by default.
        public static var automatic: CloudKitContainer { CloudKitContainer(name: nil) }
        /// The container with the given name.
        public static func named(_ containerName: String) -> CloudKitContainer { CloudKitContainer(name: containerName) }
    }

    /// Option limiting how often tips may appear.
    public static func displayFrequency(_ displayFrequency: DisplayFrequency) -> Tips.ConfigurationOption { Tips.ConfigurationOption() }

    /// The minimum gap between two tips being shown.
    public struct DisplayFrequency: Equatable, Sendable {
        let interval: TimeInterval

        /// No gap: tips may follow one another at once.
        public static var immediate: DisplayFrequency { DisplayFrequency(interval: 0) }
        /// At most one tip per hour.
        public static var hourly: DisplayFrequency { DisplayFrequency(interval: 3600) }
        /// At most one tip per day.
        public static var daily: DisplayFrequency { DisplayFrequency(interval: 86400) }
        /// At most one tip per week.
        public static var weekly: DisplayFrequency { DisplayFrequency(interval: 604_800) }
        /// At most one tip per 30 days.
        public static var monthly: DisplayFrequency { DisplayFrequency(interval: 2_592_000) }
    }
}

// MARK: - Status

@available(iOS 17.0, *)
extension Tips {
    /// Where a tip stands in its life cycle.
    public enum Status: Hashable, Sendable {
        /// Rules are not yet satisfied, so the tip is not shown.
        case pending
        /// The tip may be shown.
        case available
        /// The tip will not be shown again, for the given reason.
        case invalidated(InvalidationReason)
    }

    /// Why a tip stopped being eligible.
    public enum InvalidationReason: Hashable, Sendable {
        /// The user took one of the tip's actions.
        case actionPerformed
        /// The tip was shown as many times as allowed.
        case displayCountExceeded
        /// The tip stayed visible as long as allowed.
        case displayDurationExceeded
        /// The user dismissed the tip.
        case tipClosed
    }
}

// MARK: - Events

@available(iOS 17.0, *)
extension Tips {
    /// Donation payload for events that carry no extra data.
    public struct EmptyDonation: Codable, Sendable {
        /// Writes nothing, as the payload is empty.
        public func encode(to encoder: any Encoder) throws {}
        /// Reads nothing, as the payload is empty.
        public init(from decoder: any Decoder) throws {}
        init() {}
    }

    /// A span of time, used to bound which donations count.
    public struct DonationTimeRange: Hashable, Codable, Sendable {
        let seconds: Int

        /// One minute.
        public static var minute: DonationTimeRange { DonationTimeRange(seconds: 60) }
        /// One hour.
        public static var hour: DonationTimeRange { DonationTimeRange(seconds: 3600) }
        /// One day.
        public static var day: DonationTimeRange { DonationTimeRange(seconds: 86400) }
        /// One week.
        public static var week: DonationTimeRange { DonationTimeRange(seconds: 604_800) }
        /// A span of the given number of minutes.
        public static func minutes(_ value: Int) -> DonationTimeRange { DonationTimeRange(seconds: value * 60) }
        /// A span of the given number of hours.
        public static func hours(_ value: Int) -> DonationTimeRange { DonationTimeRange(seconds: value * 3600) }
        /// A span of the given number of days.
        public static func days(_ value: Int) -> DonationTimeRange { DonationTimeRange(seconds: value * 86400) }
        /// A span of the given number of weeks.
        public static func weeks(_ value: Int) -> DonationTimeRange { DonationTimeRange(seconds: value * 604_800) }
    }

    /// Caps on how many donations an event keeps and for how long.
    public struct DonationLimit: Sendable {
        /// The most donations kept.
        public let maximumCount: Int
        /// How old a donation may get before it is dropped, if limited.
        public let maximumAge: DonationTimeRange?

        /// Creates a limit from a count and an optional age.
        public init(maximumCount: Int, maximumAge: DonationTimeRange? = nil) {
            self.maximumCount = maximumCount
            self.maximumAge = maximumAge
        }
    }

    /// Something the user did, which rules count: its donations aren't kept.
    public struct Event<DonationInfo>: Identifiable, Sendable where DonationInfo: Decodable, DonationInfo: Encodable, DonationInfo: Sendable {
        /// The event or parameter name, which identifies it.
        public var id: String { name }
        let name: String

        /// Recorded donations; always empty here.
        public var donations: [Donation] { [] }

        /// Creates an event with the given identifier and no payload.
        public init(id: String) where DonationInfo == EmptyDonation { name = id }
        /// Creates an event with the given identifier.
        public init(id: String) { name = id }
        /// Creates a payload-free event that keeps donations within the limit.
        public init(id: String, donationLimit: DonationLimit) where DonationInfo == EmptyDonation { name = id }
        /// Creates an event that keeps donations within the limit.
        public init(id: String, donationLimit: DonationLimit) { name = id }
        /// The identifier type.
        public typealias ID = String
    }
}

@available(iOS 17.0, *)
extension Tips.Event {
    /// One recorded occurrence of an event, with its payload.
    @dynamicMemberLookup public struct Donation: Codable, Sendable {
        /// When the donation was made.
        public let date: Date
        let info: DonationInfo

        /// Reads a property of the donation's payload.
        public subscript<Value>(dynamicMember keyPath: KeyPath<DonationInfo, Value>) -> Value { info[keyPath: keyPath] }

        /// Encodes the date followed by the payload.
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(date)
            try container.encode(info)
        }

        /// Decodes a date followed by a payload.
        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            date = try container.decode(Date.self)
            info = try container.decode(DonationInfo.self)
        }
    }
}

@available(iOS 17.0, *)
extension Tips.Event {
    /// Records an occurrence of the event; nothing is kept here.
    public func donate() async where DonationInfo == Tips.EmptyDonation {}
    /// Records an occurrence with a payload; nothing is kept here.
    public func donate(_ donation: DonationInfo) async {}
    /// Records an occurrence without waiting, then calls the completion.
    public func sendDonation(_ completion: (@Sendable () -> Void)? = nil) where DonationInfo == Tips.EmptyDonation { completion?() }
    /// Records an occurrence with a payload without waiting, then calls the completion.
    public func sendDonation(_ donation: DonationInfo, _ completion: (@Sendable () -> Void)? = nil) { completion?() }
    /// Removes every recorded donation of the event.
    public func deleteDonations() async throws {}
}

// MARK: - Predicates

@available(iOS 17.0, *)
/// A predicate expression that may be used to filter an event's donations.
public protocol EventPredicateExpression<Output>: PredicateExpression {}

@available(iOS 17.0, *)
extension PredicateExpressions.Equal: EventPredicateExpression where LHS: EventPredicateExpression, RHS: EventPredicateExpression {}
@available(iOS 17.0, *)
extension PredicateExpressions.NotEqual: EventPredicateExpression where LHS: EventPredicateExpression, RHS: EventPredicateExpression {}
@available(iOS 17.0, *)
extension PredicateExpressions.Comparison: EventPredicateExpression where LHS: EventPredicateExpression, RHS: EventPredicateExpression {}
@available(iOS 17.0, *)
extension PredicateExpressions.KeyPath: EventPredicateExpression where Root: EventPredicateExpression {}
@available(iOS 17.0, *)
extension PredicateExpressions.Value: EventPredicateExpression {}
@available(iOS 17.0, *)
extension PredicateExpressions.Variable: EventPredicateExpression {}

// MARK: - Parameters

@available(iOS 17.0, *)
extension Tips {
    /// A setting for a tip parameter.
    public struct ParameterOption: Sendable {
        init() {}
    }

    /// A value of the app's that rules read. It is kept in memory only.
    public struct Parameter<Value>: Identifiable, Sendable where Value: Decodable, Value: Encodable, Value: Sendable {
        /// The event or parameter name, which identifies it.
        public var id: String { name }
        let name: String
        let box: ParameterBox<Value>

        /// The current value.
        public var wrappedValue: Value {
            get { box.value }
            nonmutating set { box.value = newValue }
        }

        /// Creates a parameter named for its owning type, with an initial value.
        public init(_ enclosingInstance: (some Any).Type, _ name: String, _ initialValue: Value, _ options: ParameterOption...) {
            self.name = name
            box = ParameterBox(initialValue)
        }

        @_disfavoredOverload
        /// Creates a parameter named after a key path, with an initial value.
        public init<T>(_ keyPath: KeyPath<T, Value>, _ initialValue: Value, _ options: ParameterOption...) {
            name = "\(keyPath)"
            box = ParameterBox(initialValue)
        }

        /// The identifier type.
        public typealias ID = String
    }
}

@available(iOS 17.0, *)
extension Tips.ParameterOption {
    /// Marks a parameter whose value is not persisted.
    public static var transient: Tips.ParameterOption { Tips.ParameterOption() }
}

@available(iOS 17.0, *)
final class ParameterBox<Value: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: Value

    init(_ value: Value) { stored = value }

    var value: Value {
        get { lock.withLock { stored } }
        set { lock.withLock { stored = newValue } }
    }
}

// MARK: - Rules

@available(iOS 17.0, *)
extension Tips {
    /// A condition for showing a tip: kept, never evaluated.
    public struct Rule: Sendable {
        /// Combines rules with a logical operation.
        public init(_ operation: CompoundOperation, _ rules: [Rule]) {}

        /// Builds a rule from an event's donations.
        public init<Donation>(_ event: Tips.Event<Donation>,
                              _ eventBuilder: (PredicateExpressions.Variable<Tips.Event<Donation>>) -> any EventPredicateExpression<Bool>)
        where Donation: Decodable, Donation: Encodable, Donation: Sendable {}

        /// Builds a rule from a parameter's value.
        public init<Value>(_ parameter: Tips.Parameter<Value>,
                           _ parameterBuilder: (PredicateExpressions.Variable<Value>) -> any StandardPredicateExpression<Bool>)
        where Value: Decodable, Value: Encodable, Value: Sendable {}
    }

    /// A source of values a rule can be built from.
    public protocol RuleInput {
        /// The type of value the input provides.
        associatedtype Value
    }

    /// Result builder that gathers rules into an array.
    @resultBuilder public struct RuleBuilder {
        /// Builds an empty rule list.
        public static func buildBlock() -> [Rule] { [] }
        /// Wraps one rule.
        public static func buildExpression(_ child: Rule) -> [Rule] { [child] }
        /// Wraps an optional rule, dropping nil.
        @_disfavoredOverload public static func buildExpression(_ child: Rule?) -> [Rule] { child.map { [$0] } ?? [] }
        /// Passes an array of rules through.
        public static func buildExpression(_ child: [Rule]) -> [Rule] { child }
        /// Flattens an array of optional rules, dropping nils.
        @_disfavoredOverload public static func buildExpression(_ child: [Rule?]) -> [Rule] { child.compactMap { $0 } }
        /// Takes the first branch of a conditional.
        public static func buildEither(first: [Rule]) -> [Rule] { first }
        /// Takes the second branch of a conditional.
        public static func buildEither(second: [Rule]) -> [Rule] { second }
        /// Builds rules from an optional rule.
        public static func buildOptional(_ component: Rule?) -> [Rule] { component.map { [$0] } ?? [] }
        /// Builds rules from an array of optional rules.
        public static func buildOptional(_ component: [Rule?]) -> [Rule] { component.compactMap { $0 } }
        /// Starts the combined rule list.
        public static func buildPartialBlock(first: [Rule]) -> [Rule] { first }
        /// Appends the next rules to those so far.
        public static func buildPartialBlock(accumulated: [Rule], next: [Rule]) -> [Rule] { accumulated + next }
    }
}

@available(iOS 17.0, *)
extension Tips.Rule {
    /// How several rules combine.
    public enum CompoundOperation: Sendable {
        /// Satisfied when any rule holds.
        case disjunction
        /// Satisfied only when every rule holds.
        case conjunction
    }
}

@available(iOS 17.0, *)
extension Tips.RuleBuilder: Sendable {}

@available(iOS 17.0, *)
extension Tips.Parameter: Tips.RuleInput {
    /// The value type the parameter carries.
    public typealias Value = Value
}

@available(iOS 17.0, *)
extension Tips.Event: Tips.RuleInput {
    /// The event itself is the rule input.
    public typealias Value = Tips.Event<DonationInfo>
}

// MARK: - Actions

@available(iOS 17.0, *)
extension Tips {
    /// A button a tip offers the user.
    public struct Action: Identifiable {
        /// The action's identifier.
        public let id: String
        /// Position of the action among the tip's actions, if assigned.
        public let index: Int?
        /// Produces the text shown on the button.
        public let label: @Sendable () -> Text
        /// Code run when the user chooses the action.
        @preconcurrency public let handler: @MainActor @Sendable () -> Void

        /// Creates an action from a handler and a label builder.
        @preconcurrency public init(id: String? = nil, perform handler: @escaping @MainActor @Sendable () -> Void = {},
                                    _ label: @escaping @Sendable () -> Text) {
            self.id = id ?? UUID().uuidString
            index = nil
            self.label = label
            self.handler = handler
        }

        /// Creates an action from a plain title and a handler.
        @preconcurrency nonisolated public init(id: String? = nil, title: some StringProtocol,
                                                perform handler: @escaping @MainActor @Sendable () -> Void = {}) {
            let title = String(title)
            self.id = id ?? UUID().uuidString
            index = nil
            label = { Text(title) }
            self.handler = handler
        }

        init(id: String, index: Int?, label: @escaping @Sendable () -> Text, handler: @escaping @MainActor @Sendable () -> Void) {
            self.id = id
            self.index = index
            self.label = label
            self.handler = handler
        }

        @usableFromInline
        internal func with(index: Int) -> Action { Action(id: id, index: index, label: label, handler: handler) }

        /// The identifier type.
        public typealias ID = String
    }

    /// Result builder that gathers a tip's actions.
    @resultBuilder public struct ActionBuilder {
        /// Wraps one action.
        @inlinable public static func buildExpression(_ element: Action) -> [Action] { [element] }
        /// Passes an array of actions through.
        @inlinable public static func buildExpression(_ component: [Action]) -> [Action] { component }
        /// Starts the action list.
        @inlinable public static func buildPartialBlock(first: [Action]) -> [Action] { first }
        /// Appends the next actions to those so far.
        @inlinable public static func buildPartialBlock(accumulated: [Action], next: [Action]) -> [Action] { accumulated + next }
        /// Joins the actions from a loop.
        @inlinable public static func buildArray(_ components: [[Action]]) -> [Action] {
            components.reduce(into: []) { $0.append(contentsOf: $1) }
        }
        /// Takes the first branch of a conditional.
        @inlinable public static func buildEither(first component: [Action]) -> [Action] { component }
        /// Takes the second branch of a conditional.
        @inlinable public static func buildEither(second component: [Action]) -> [Action] { component }
        /// Passes through actions gated by availability.
        @inlinable public static func buildLimitedAvailability(_ component: [Action]) -> [Action] { component }
        /// Builds actions from an optional list.
        @inlinable public static func buildOptional(_ component: [Action]?) -> [Action] { component ?? [] }
        /// Numbers the finished actions in order.
        @inlinable public static func buildFinalResult(_ component: [Action]) -> [Action] {
            component.enumerated().map { idx, action in action.with(index: idx) }
        }
    }
}

@available(iOS 17.0, *)
extension Tips.Action: Sendable {}

@available(iOS 17.0, *)
extension Tips.ActionBuilder: Sendable {}

// MARK: - Options

@available(iOS 17.0, *)
/// A setting that changes how a tip is shown.
public protocol TipOption: Sendable {}

@available(iOS 17.0, *)
extension Tips {
    /// Option letting a tip appear regardless of the global display frequency.
    public struct IgnoresDisplayFrequency: TipOption {
        /// Creates the option from a flag.
        public init(_ ignoresDisplayFrequency: Bool) {}
    }

    /// Option limiting how many times a tip is shown.
    public struct MaxDisplayCount: TipOption {
        /// Creates the option from a count.
        public init(_ maxDisplayCount: Int) {}
    }

    /// Option limiting how long a tip may stay on screen.
    public struct MaxDisplayDuration: TipOption {
        /// Creates the option from a duration in seconds.
        public init(_ maxDisplayDuration: TimeInterval) {}
    }

    /// The options a tip's builder has gathered.
    struct OptionList: TipOption {
        var options: [any TipOption]

        init(_ options: [any TipOption?]) {
            self.options = options.compactMap { $0 }.flatMap { ($0 as? OptionList)?.options ?? [$0] }
        }
    }

    /// Result builder that gathers a tip's options.
    @resultBuilder public struct OptionsBuilder {
        /// Wraps one option.
        public static func buildExpression(_ child: some TipOption) -> some TipOption { OptionList([child]) }
        /// Wraps an optional option, dropping nil.
        @_disfavoredOverload public static func buildExpression(_ child: (any TipOption)?) -> some TipOption { OptionList([child]) }
        /// Wraps an array of options.
        public static func buildExpression(_ child: [some TipOption]) -> some TipOption { OptionList(child) }
        /// Wraps an array of optional options, dropping nils.
        @_disfavoredOverload public static func buildExpression(_ child: [(any TipOption)?]) -> some TipOption { OptionList(child) }
        /// Takes the first branch of a conditional.
        public static func buildEither(first: some TipOption) -> some TipOption { OptionList([first]) }
        /// Takes the second branch of a conditional.
        public static func buildEither(second: some TipOption) -> some TipOption { OptionList([second]) }
        /// Builds options from an optional option.
        public static func buildOptional(_ component: (any TipOption)?) -> some TipOption { OptionList([component]) }
        /// Builds options from an array of optional options.
        public static func buildOptional(_ component: [(any TipOption)?]) -> some TipOption { OptionList(component) }
        /// Builds an empty option list.
        public static func buildBlock() -> some TipOption { OptionList([]) }
        /// Starts the option list.
        public static func buildPartialBlock(first: some TipOption) -> some TipOption { OptionList([first]) }
        /// Appends the next option to those so far.
        public static func buildPartialBlock(accumulated: some TipOption, next: some TipOption) -> some TipOption {
            OptionList([accumulated, next])
        }
        /// Returns the gathered options as a flat array.
        public static func buildFinalResult(_ component: some TipOption) -> [any TipOption] { OptionList([component]).options }
    }
}

@available(iOS 17.0, *)
extension Tips.OptionsBuilder: Sendable {}

// MARK: - Tip

@available(iOS 17.0, *)
/// A hint the app shows to teach a feature, described by its content, rules, actions and options.
@_typeEraser(AnyTip) public protocol Tip: Identifiable, Sendable {
    /// Stable identifier of the tip.
    var id: String { get }
    /// Headline of the tip.
    var title: Text { get }
    /// Optional supporting text.
    var message: Text? { get }
    /// Optional image shown with the tip.
    var image: Image? { get }
    /// Buttons the tip offers.
    @Tips.ActionBuilder var actions: [Action] { get }
    /// Conditions that must hold for the tip to show.
    @Tips.RuleBuilder var rules: [Rule] { get }
    /// Settings that tune how the tip is shown.
    @Tips.OptionsBuilder var options: [any TipOption] { get }
}

@available(iOS 17.0, *)
extension Tip {
    /// Shorthand for `Tips.Status`.
    public typealias Status = Tips.Status
    /// Shorthand for `Tips.InvalidationReason`.
    public typealias InvalidationReason = Tips.InvalidationReason
    /// Shorthand for `Tips.Action`.
    public typealias Action = Tips.Action
    /// Shorthand for `Tips.Rule`.
    public typealias Rule = Tips.Rule
    /// Shorthand for `Tips.Event`.
    public typealias Event = Tips.Event
    /// Shorthand for `TipOption`.
    public typealias Option = TipOption
    /// Shorthand for `Tips.IgnoresDisplayFrequency`.
    public typealias IgnoresDisplayFrequency = Tips.IgnoresDisplayFrequency
    /// Shorthand for `Tips.MaxDisplayCount`.
    public typealias MaxDisplayCount = Tips.MaxDisplayCount
    /// Shorthand for `Tips.MaxDisplayDuration`.
    public typealias MaxDisplayDuration = Tips.MaxDisplayDuration
}

@available(iOS 17.0, *)
extension Tip {
    /// Current status; always pending, since no rule can be met.
    public var status: Status { .pending }
    /// Whether the tip should be shown; always false here.
    public var shouldDisplay: Bool { false }

    /// A stream of status changes; yields pending and nothing more.
    public var statusUpdates: AsyncStream<Status> {
        AsyncStream { continuation in continuation.yield(.pending) }
    }

    /// Whether the tip should be shown; always false here.
    /// A stream of display decisions derived from the status stream.
    public var shouldDisplayUpdates: AsyncMapSequence<AsyncStream<Status>, Bool> {
        statusUpdates.map { $0 == .available }
    }

    /// Retires the tip for the given reason; has no effect here.
    public func invalidate(reason: InvalidationReason) {}
    /// Makes the tip eligible again; has no effect here.
    public func resetEligibility() async {}
}

@available(iOS 17.0, *)
extension Tip {
    /// Defaults the identifier to the conforming type's name.
    public var id: String { String(reflecting: Self.self) }
    /// Defaults to no message.
    public var message: Text? { nil }
    /// Defaults to no image.
    public var image: Image? { nil }
    /// Defaults to no rules.
    public var rules: [Rule] { [] }
    /// Defaults to no actions.
    public var actions: [Action] { [] }
    /// Defaults to no options.
    public var options: [any TipOption] { [] }
}

@available(iOS 17.0, *)
/// A type-erased tip.
public struct AnyTip: Tip {
    let base: any Tip

    /// The wrapped tip's identifier.
    public var id: String { base.id }
    /// The wrapped tip's title.
    public var title: Text { base.title }
    /// The wrapped tip's message.
    public var message: Text? { base.message }
    /// The wrapped tip's image.
    public var image: Image? { base.image }
    /// The wrapped tip's actions.
    public var actions: [Action] { base.actions }
    /// The wrapped tip's rules.
    public var rules: [Rule] { base.rules }
    /// The wrapped tip's options.
    public var options: [any TipOption] { base.options }

    /// Wraps a tip.
    public init(_ tip: some Tip) { base = tip }
    /// Wraps a tip.
    public init(erasing tip: some Tip) { base = tip }
    /// The identifier type.
    public typealias ID = String
}

// MARK: - Groups

@available(iOS 18.0, *)
/// A set of tips of which one is current at a time; none is ever current here.
public final class TipGroup: Sendable {
    /// How a group picks its current tip.
    public enum Priority: Hashable, Sendable {
        /// The first tip in the group that is available.
        case firstAvailable
        /// Tips are taken strictly in order.
        case ordered
    }

    /// Creates a group from a builder of tips.
    public init(_ priority: Priority = .firstAvailable, @Tips.GroupBuilder _ builder: () -> [any Tip]) {
        _ = builder()
    }

    /// The tip to show now, if any.
    @MainActor public var currentTip: (any Tip)? { nil }

    /// A stream of current-tip changes; it ends at once here.
    public var currentTipUpdates: some AsyncSequence<any Tip, Never> {
        AsyncStream<any Tip> { $0.finish() }
    }
}

@available(iOS 18.0, *)
extension Tips {
    /// Result builder that gathers a group's tips.
    @resultBuilder public struct GroupBuilder {
        /// Starts the tip list.
        public static func buildPartialBlock(first: any Tip) -> [any Tip] { [first] }
        /// Appends the next tip to those so far.
        public static func buildPartialBlock(accumulated: [any Tip], next: any Tip) -> [any Tip] {
            accumulated + [next]
        }
    }
}

// MARK: - SwiftUI

@available(iOS 17.0, *)
/// A SwiftUI view for a tip; it draws nothing here.
@MainActor @preconcurrency public struct TipView<Content: Tip>: View {
    /// An empty view.
    public var body: some View { EmptyView() }

    @available(iOS 18.0, *)
    /// Creates a view for a tip.
    @preconcurrency public init(_ tip: (any Tip)?, isPresented: Binding<Bool>? = nil, arrowEdge: Edge? = nil,
                                action: @escaping @MainActor @Sendable (Tips.Action) -> Void = { _ in })
    where Content == AnyTip {}
}

@available(iOS 17.0, *)
extension View {
    /// Sets the background style of tips in this view.
    nonisolated public func tipBackground<S: ShapeStyle>(_ style: S) -> some View { self }
    /// Sets the style of the images in tips in this view.
    nonisolated public func tipImageStyle<S: ShapeStyle>(_ style: S) -> some View { self }
    /// Sets the corner radius of tips in this view.
    nonisolated public func tipCornerRadius(_ radius: CGFloat, antialiased: Bool = true) -> some View { self }
}

// MARK: - Errors

@available(iOS 17.0, *)
/// An error raised by the tips system.
public struct TipKitError: Error, LocalizedError, Hashable {
    let code: Int

    /// A readable description of the error.
    public var description: String {
        switch code {
        case 1: "Invalid predicate value type"
        case 2: "Missing group container entitlements"
        default: "Tips datastore already configured"
        }
    }

    /// The localized description, same as `description`.
    public var errorDescription: String? { description }
}

@available(iOS 17.0, *)
extension TipKitError {
    /// A predicate used a value of an unsupported type.
    public static let invalidPredicateValueType = TipKitError(code: 1)
    /// The app lacks the entitlement for the requested group container.
    public static let missingGroupContainerEntitlements = TipKitError(code: 2)
    /// The tips datastore was already configured.
    public static let tipsDatastoreAlreadyConfigured = TipKitError(code: 3)

    /// Lets an error be matched against a `TipKitError` in a `catch` pattern.
    public static func ~= (lhs: TipKitError, rhs: any Error) -> Bool { (rhs as? TipKitError) == lhs }
}

#if canImport(UIKit) && !os(macOS)
// MARK: - UIKit

/// A UIKit view for a tip: with no tip ever eligible, it draws nothing and
/// takes no room.
@available(iOS 17.0, *)
@objc @MainActor @preconcurrency final public class TipUIView: UIView {
    /// Fill style of the tip's background.
    public var backgroundStyle: any ShapeStyle = Color.clear
    /// Corner radius of the tip's background.
    public var cornerRadius: CGFloat = 0
    /// Size of the tip's image.
    public var imageSize: CGSize = .zero
    /// Style applied to the tip's image.
    public var imageStyle: (any ShapeStyle)?

    let tip: any Tip
    let actionHandler: @MainActor @Sendable (Tips.Action) -> Void

    /// Creates a view for a tip.
    @preconcurrency public init(_ tip: any Tip, arrowEdge: Edge? = nil,
                                actionHandler: @escaping @MainActor @Sendable (Tips.Action) -> Void = { _ in }) {
        self.tip = tip
        self.actionHandler = actionHandler
        super.init(frame: .zero)
    }

    @_disfavoredOverload
    /// Creates a view for a tip.
    @preconcurrency public init(_ tip: some Tip, arrowEdge: Edge? = nil,
                                actionHandler: @escaping @MainActor @Sendable (Tips.Action) -> Void = { _ in }) {
        self.tip = tip
        self.actionHandler = actionHandler
        super.init(frame: .zero)
    }

    /// Not supported: always returns nil.
    @objc required dynamic public init?(coder: NSCoder) { nil }

    /// Always zero.
    @objc override public var intrinsicContentSize: CGSize { .zero }
    /// Always zero.
    @objc override public func sizeThatFits(_ size: CGSize) -> CGSize { .zero }
}
#endif
