// The accessibility attribute scope for attributed strings: heading level,
// text context and speech settings, stored under UIKit's attribute names.
// Other attribute scopes include this one, and Markdown can set its
// attributes with inline syntax such as ^[text](accessibilityHeadingLevel: 2).

import Foundation

@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
extension AttributeScopes {
    /// The scope's metatype, for the `\.accessibility` key path.
    public var accessibility: AccessibilityAttributes.Type { AccessibilityAttributes.self }

    /// Attributes that describe how assistive technologies read a span of text.
    public struct AccessibilityAttributes: AttributeScope {
        /// The heading level of the text.
        public let accessibilityHeadingLevel: HeadingLevelAttribute
        /// Custom accessibility labels for the text.
        public let accessibilityTextCustom: TextCustomAttribute
        /// The kind of content the text holds.
        public let accessibilityTextualContext: TextualContextAttribute
        /// Whether speech reads punctuation aloud.
        public let accessibilitySpeechIncludesPunctuation: IncludesPunctuationAttribute
        /// Pitch adjustment for speech.
        public let accessibilitySpeechAdjustedPitch: AdjustedPitchAttribute
        /// Whether speech spells the text letter by letter.
        public let accessibilitySpeechSpellsOutCharacters: SpellOutAttribute
        /// Whether an announcement waits for speech in progress.
        public let accessibilitySpeechAnnouncementsQueued: QueueAnnouncementAttribute
        /// IPA phonetics to speak in place of the text.
        public let accessibilitySpeechPhoneticNotation: IPANotationAttribute
        /// How urgent an announcement is.
        public let accessibilitySpeechAnnouncementPriority: AnnouncementPriorityAttribute
        /// An SSML document to speak in place of the text.
        @available(macOS 27, iOS 27, tvOS 27, watchOS 27, visionOS 27, *)
        public var accessibilitySpeechSSML: SpeechSSMLAttribute { fatalError("attribute keys have no values") }

        /// Configuration used when decoding attributes of this scope.
        public typealias DecodingConfiguration = AttributeScopeCodableConfiguration
        /// Configuration used when encoding attributes of this scope.
        public typealias EncodingConfiguration = AttributeScopeCodableConfiguration
    }
}

@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
extension AttributeDynamicLookup {
    /// Reads an accessibility attribute by name through dynamic member lookup.
    public subscript<T: AttributedStringKey>(dynamicMember keyPath: KeyPath<AttributeScopes.AccessibilityAttributes, T>) -> T {
        self[T.self]
    }
}

@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
extension AttributeScopes.AccessibilityAttributes {
    /// Attribute key for the heading level.
    @frozen public enum HeadingLevelAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey,
        ObjectiveCConvertibleAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = HeadingLevel
        /// The Objective-C type the value converts to.
        public typealias ObjectiveCValue = NSNumber
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilityTextAttributeHeadingLevel" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilityHeadingLevel"

        /// Heading levels, from none through six.
        public enum HeadingLevel: Int, Codable, Sendable {
            /// No heading level is set.
            case unspecified
            /// A first-level heading.
            case h1
            /// A second-level heading.
            case h2
            /// A third-level heading.
            case h3
            /// A fourth-level heading.
            case h4
            /// A fifth-level heading.
            case h5
            /// A sixth-level heading.
            case h6
        }

        /// Reads the value from a Markdown attribute argument.
        public static func decodeMarkdown(from decoder: any Decoder) throws -> HeadingLevel {
            let level = try decoder.singleValueContainer().decode(Int.self)
            guard let value = HeadingLevel(rawValue: level) else {
                throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "No heading level \(level)"))
            }
            return value
        }

        /// Converts a value to its Objective-C form.
        public static func objectiveCValue(for value: HeadingLevel) throws -> NSNumber { NSNumber(value: value.rawValue) }

        /// Converts an Objective-C value back, failing if it is out of range.
        public static func value(for object: NSNumber) throws -> HeadingLevel {
            guard let value = HeadingLevel(rawValue: object.intValue) else { throw CocoaError(.coderInvalidValue) }
            return value
        }
    }

    /// Attribute key for custom accessibility text.
    @frozen public enum TextCustomAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = [String]
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilityTextAttributeCustom" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilityTextCustom"
    }

    /// Attribute key for the kind of content.
    @frozen public enum TextualContextAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey,
        ObjectiveCConvertibleAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = TextualContext
        /// The Objective-C type the value converts to.
        public typealias ObjectiveCValue = NSString
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilityTextAttributeContext" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilityTextualContext"

        /// Kinds of content text can hold.
        public enum TextualContext: String, Codable, Sendable {
            /// Ordinary text.
            case plain
            /// Terminal or console output.
            case console
            /// File system names and paths.
            case fileSystem
            /// Chat or message text.
            case messaging
            /// Prose such as an article or story.
            case narrative
            /// Program source.
            case sourceCode
            /// Spreadsheet cells.
            case spreadsheet
            /// Word-processor text.
            case wordProcessing
        }

        /// Reads the value from a Markdown attribute argument.
        public static func decodeMarkdown(from decoder: any Decoder) throws -> TextualContext {
            try decoder.singleValueContainer().decode(TextualContext.self)
        }

        /// Converts a context to UIKit's constant, such as "UIAccessibilityTextualContextSourceCode".
        public static func objectiveCValue(for value: TextualContext) throws -> NSString {
            ("UIAccessibilityTextualContext" + value.rawValue.prefix(1).uppercased() + value.rawValue.dropFirst()) as NSString
        }

        /// Converts UIKit's constant back, failing if it is not recognized.
        public static func value(for object: NSString) throws -> TextualContext {
            let string = object as String
            guard string.hasPrefix("UIAccessibilityTextualContext") else { throw CocoaError(.coderInvalidValue) }
            let name = string.dropFirst("UIAccessibilityTextualContext".count)
            guard let value = TextualContext(rawValue: name.prefix(1).lowercased() + name.dropFirst()) else {
                throw CocoaError(.coderInvalidValue)
            }
            return value
        }
    }

    /// Attribute key for speaking punctuation.
    @frozen public enum IncludesPunctuationAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = Bool
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilitySpeechAttributePunctuation" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechIncludesPunctuation"
    }

    /// Attribute key for the speech pitch, from 0 to 2; the stored value counts from 1.
    @frozen public enum AdjustedPitchAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey,
        ObjectiveCConvertibleAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = Double
        /// The Objective-C type the value converts to.
        public typealias ObjectiveCValue = NSNumber
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilitySpeechAttributePitch" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechAdjustedPitch"

        /// Converts a value to its Objective-C form.
        public static func objectiveCValue(for value: Double) throws -> NSNumber { NSNumber(value: value + 1) }
        /// Converts an Objective-C value back, failing if it is out of range.
        public static func value(for object: NSNumber) throws -> Double { object.doubleValue - 1 }
    }

    /// Attribute key for spelling text out.
    @frozen public enum SpellOutAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = Bool
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilitySpeechAttributeSpellOut" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechSpellsOutCharacters"
    }

    /// Attribute key for queueing announcements.
    @frozen public enum QueueAnnouncementAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = Bool
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilitySpeechAttributeQueueAnnouncement" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechAnnouncementsQueued"
    }

    /// Attribute key for IPA pronunciation.
    @frozen public enum IPANotationAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = String
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilitySpeechAttributeIPANotation" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechPhoneticNotation"
    }

    /// Attribute key for announcement priority.
    @frozen public enum AnnouncementPriorityAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey,
        ObjectiveCConvertibleAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = AnnouncementPriority
        /// The Objective-C type the value converts to.
        public typealias ObjectiveCValue = NSString
        /// The key the attribute is stored under.
        public static var name: String { "UIAccessibilitySpeechAttributeAnnouncementPriority" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechAnnouncementPriority"

        /// How urgent an announcement is.
        public enum AnnouncementPriority: String, Codable, Sendable {
            /// Spoken only when nothing else is pending.
            case low
            /// Normal priority.
            case `default`
            /// Interrupts other speech.
            case high
        }

        /// Converts a priority to UIKit's constant, such as "UIAccessibilityPriorityHigh".
        public static func objectiveCValue(for value: AnnouncementPriority) throws -> NSString {
            ("UIAccessibilityPriority" + value.rawValue.prefix(1).uppercased() + value.rawValue.dropFirst()) as NSString
        }

        /// Converts UIKit's constant back, failing if it is not recognized.
        public static func value(for object: NSString) throws -> AnnouncementPriority {
            let string = object as String
            guard string.hasPrefix("UIAccessibilityPriority"),
                  let value = AnnouncementPriority(rawValue: string.dropFirst("UIAccessibilityPriority".count).lowercased()) else {
                throw CocoaError(.coderInvalidValue)
            }
            return value
        }
    }

    @available(macOS 27, iOS 27, tvOS 27, watchOS 27, visionOS 27, *)
    /// Attribute key for SSML speech.
    @frozen public enum SpeechSSMLAttribute: CodableAttributedStringKey, MarkdownDecodableAttributedStringKey {
        /// The attribute's value type.
        public typealias Value = String
        /// The key the attribute is stored under.
        public static var name: String { "AXSpeechAttributeSSML" }
        /// The name Markdown attribute syntax uses.
        public static let markdownName = "accessibilitySpeechSSML"
    }
}

// Accessibility settings that other frameworks read, with the values of a
// device that has no assistive features on. They stand in for Objective-C
// declarations, so they are given here by symbol name.

/// Backs `AccessibilitySettings.animatedImagesEnabled`: animated images play.
@_silgen_name("$sSo21AccessibilitySettingsV0A0E21animatedImagesEnabledSbvgZ")
public func _accessibilitySettingsAnimatedImagesEnabled() -> Bool { true }

/// Backs `AXAssistiveAccessEnabled()`: Assistive Access is off.
@_cdecl("AXAssistiveAccessEnabled")
public func AXAssistiveAccessEnabled() -> Bool { false }

// MARK: - Notifications

/// The notifications apps post for assistive technologies (an announcement
/// to speak, a changed layout): none listens here, so posting does nothing.
@available(iOS 17.0, *)
public enum AccessibilityNotification {
    /// Asks assistive technologies to speak a message.
    public struct Announcement: _AccessibilityNotifications {
        /// Creates the notification.
        public init(_ announcement: AttributedString) {}
        /// Creates the notification.
        public init(_ announcement: String) {}
        /// Creates the notification.
        public init(_ announcement: NSAttributedString) {}
        /// The type of the payload the notification carries.
        public typealias _Info = NSAttributedString
    }

    /// Reports that part of the screen's layout changed.
    public struct LayoutChanged: _AccessibilityNotifications {
        /// Creates the notification.
        public init(_ element: Any? = nil) {}
        /// The type of the payload the notification carries.
        public typealias _Info = Any?
    }

    /// Reports that the whole screen changed.
    public struct ScreenChanged: _AccessibilityNotifications {
        /// Creates the notification.
        public init(_ element: Any? = nil) {}
        /// The type of the payload the notification carries.
        public typealias _Info = Any?
    }

    /// Reports that a scroll moved to a new page, with a description of it.
    public struct PageScrolled: _AccessibilityNotifications {
        /// Creates the notification.
        public init(_ announcement: AttributedString) {}
        /// Creates the notification.
        public init(_ announcement: String) {}
        /// Creates the notification.
        public init(_ announcement: NSAttributedString) {}
        /// The type of the payload the notification carries.
        public typealias _Info = NSAttributedString
    }
}

@available(iOS 17.0, *)
/// Common interface of the notification types.
public protocol _AccessibilityNotifications {
    /// The payload type.
    associatedtype _Info
    /// Posts the notification.
    func post()
}

@available(iOS 17.0, *)
extension _AccessibilityNotifications {
    /// Posts the notification; nothing receives it here, so it does nothing.
    public func post() {}
}
