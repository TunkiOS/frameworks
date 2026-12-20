// WidgetKit: the entry points apps use to talk to the widget system: the
// WidgetCenter that asks for timeline reloads and lists configured widgets,
// the family and info types describing a widget, and the accentable view
// modifier. This overlay has no widget host, so no widget is ever
// configured and a reload request has nothing to act on. Library evolution
// is on and the types are resilient, as in the SDK.
import Foundation
import SwiftUI

@available(iOS 14.0, macOS 11.0, watchOS 9.0, visionOS 26.0, *)
@available(tvOS, unavailable)
/// The size and placement class a widget is laid out for.
public enum WidgetFamily: Int, RawRepresentable, CustomDebugStringConvertible, CustomStringConvertible, Sendable {
    /// A small square tile on the home screen.
    case systemSmall = 0
    /// A wide tile, as wide as the screen and one row of small tiles tall.
    case systemMedium = 1
    /// A large tile, as wide as the screen and two rows tall.
    case systemLarge = 2
    @available(watchOS 9.0, *)
    @available(iOS, unavailable)
    @available(macOS, unavailable)
    /// A curved widget in a corner of a watch face.
    case accessoryCorner = 3
    @available(iOS 16.0, watchOS 9.0, *)
    @available(macOS, unavailable)
    /// A small round widget for the lock screen or a watch face.
    case accessoryCircular = 4
    @available(iOS 16.0, watchOS 9.0, *)
    @available(macOS, unavailable)
    /// A small rectangular widget for the lock screen or a watch face.
    case accessoryRectangular = 5
    @available(iOS 16.0, watchOS 9.0, *)
    @available(macOS, unavailable)
    /// A single line of text above the clock or on a watch face.
    case accessoryInline = 6
    @available(iOS 15.0, macOS 14.0, *)
    @available(watchOS, unavailable)
    /// An extra large tile for wide screens.
    case systemExtraLarge = 7
    @available(iOS 27.0, macOS 27.0, *)
    @available(watchOS, unavailable)
    /// An extra large tile in a portrait layout.
    case systemExtraLargePortrait = 8

    /// The case name.
    public var description: String { "\(self)" }
    /// The case name, for debugging output.
    public var debugDescription: String { "\(self)" }
}

@available(iOS 14.0, macOS 11.0, watchOS 9.0, visionOS 26.0, *)
@available(tvOS, unavailable)
/// A widget a person has placed, identified by its kind and family.
public struct WidgetInfo: Sendable {
    /// The size class the widget is shown in.
    public let family: WidgetFamily
    /// The developer-chosen identifier of the widget.
    public let kind: String
}

@available(iOS 14.0, macOS 11.0, watchOS 9.0, visionOS 26.0, *)
@available(tvOS, unavailable)
extension WidgetInfo: Identifiable, Hashable, Equatable {
    /// The widget itself, since kind and family together identify it.
    public var id: WidgetInfo { self }
    /// Two infos are equal when kind and family both match.
    public static func == (a: WidgetInfo, b: WidgetInfo) -> Bool { a.kind == b.kind && a.family == b.family }
    /// Hashes the kind and the family.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(kind)
        hasher.combine(family)
    }
    /// The identifier type.
    public typealias ID = WidgetInfo
}

@available(iOS 14.0, macOS 11.0, watchOS 9.0, visionOS 26.0, *)
@available(tvOS, unavailable)
/// The app's handle on the widget system.
public class WidgetCenter {
    /// The one instance.
    public static let shared = WidgetCenter()

    private init() {}

    /// Keys of the dictionary that accompanies a widget-related launch.
    public struct UserInfoKey {
        /// The widget kind.
        public static let kind = "kind"
        /// The widget family.
        public static let family = "family"
        /// The identifier of the activity that started the launch.
        public static let activityID = "activityID"
    }

    @available(iOS 16.0, macOS 13.0, watchOS 9.0, visionOS 26.0, *)
    @available(tvOS, unavailable)
    /// Marks the suggested configurations as out of date. Does nothing here.
    public func invalidateConfigurationRecommendations() {}

    /// Reports the configured widgets to a completion handler; always an empty list here.
    @preconcurrency
    public func getCurrentConfigurations(_ completion: @escaping @Sendable (Result<[WidgetInfo], any Error>) -> Void) {
        completion(.success([]))
    }

    @available(iOS 18.0, macOS 15.0, watchOS 11.0, visionOS 26.0, *)
    @available(tvOS, unavailable)
    /// The configured widgets, as an async call; always empty here.
    public func currentConfigurations() async throws -> [WidgetInfo] { [] }

    /// Asks for new timelines for widgets of one kind. Does nothing here.
    public func reloadTimelines(ofKind kind: String) {}
    /// Asks for new timelines for every widget. Does nothing here.
    public func reloadAllTimelines() {}
}

@available(iOS 18.0, macOS 15.0, watchOS 11.0, visionOS 26.0, *)
@available(tvOS, unavailable)
extension WidgetCenter {
    /// Marks the relevance data of one kind as stale. Does nothing here.
    public func invalidateRelevance(ofKind kind: String) {}
}

@available(iOS 16.0, watchOS 9.0, macOS 13.0, visionOS 26.0, *)
@available(tvOS, unavailable)
extension View {
    /// Marks the view as tinted by the accent color in accented widget rendering. The view is returned unchanged here.
    @MainActor @preconcurrency public func widgetAccentable(_ accentable: Bool = true) -> some View { self }
}
