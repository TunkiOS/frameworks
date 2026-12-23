#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A set of bits describing what an accessibility element is and how it
/// behaves (a button, a header, selected, and so on).
typedef uint64_t UIAccessibilityTraits NS_TYPED_ENUM API_AVAILABLE(watchos(2.0));

/// The kinds of accessibility notification a program can post for an
/// assistive technology to hear.
typedef uint32_t UIAccessibilityNotifications NS_TYPED_ENUM API_AVAILABLE(watchos(2.0)) NS_SWIFT_NAME(UIAccessibility.Notification);

/// Names an assistive technology, such as VoiceOver or Switch Control.
typedef NSString *UIAccessibilityAssistiveTechnologyIdentifier NS_TYPED_ENUM API_AVAILABLE(watchos(5.0)) NS_SWIFT_NAME(UIAccessibility.AssistiveTechnologyIdentifier);


// The trait and notification constants, with the values the system uses.

/// Can be turned up or down.
extern const UIAccessibilityTraits UIAccessibilityTraitAdjustable NS_SWIFT_NAME(UIAccessibilityTraits.adjustable) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Takes touches directly.
extern const UIAccessibilityTraits UIAccessibilityTraitAllowsDirectInteraction NS_SWIFT_NAME(UIAccessibilityTraits.allowsDirectInteraction) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Acts as a button.
extern const UIAccessibilityTraits UIAccessibilityTraitButton NS_SWIFT_NAME(UIAccessibilityTraits.button);
/// Turns the page when reading reaches its end.
extern const UIAccessibilityTraits UIAccessibilityTraitCausesPageTurn NS_SWIFT_NAME(UIAccessibilityTraits.causesPageTurn) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Heads a section of content.
extern const UIAccessibilityTraits UIAccessibilityTraitHeader NS_SWIFT_NAME(UIAccessibilityTraits.header) API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Shows an image.
extern const UIAccessibilityTraits UIAccessibilityTraitImage NS_SWIFT_NAME(UIAccessibilityTraits.image);
/// Acts as a keyboard key.
extern const UIAccessibilityTraits UIAccessibilityTraitKeyboardKey NS_SWIFT_NAME(UIAccessibilityTraits.keyboardKey);
/// Opens a link.
extern const UIAccessibilityTraits UIAccessibilityTraitLink NS_SWIFT_NAME(UIAccessibilityTraits.link);
/// No trait.
extern const UIAccessibilityTraits UIAccessibilityTraitNone NS_SWIFT_NAME(UIAccessibilityTraits.none);
/// Is turned off and does not respond.
extern const UIAccessibilityTraits UIAccessibilityTraitNotEnabled NS_SWIFT_NAME(UIAccessibilityTraits.notEnabled);
/// Plays its own sound when activated.
extern const UIAccessibilityTraits UIAccessibilityTraitPlaysSound NS_SWIFT_NAME(UIAccessibilityTraits.playsSound);
/// A search field.
extern const UIAccessibilityTraits UIAccessibilityTraitSearchField NS_SWIFT_NAME(UIAccessibilityTraits.searchField);
/// Is selected now.
extern const UIAccessibilityTraits UIAccessibilityTraitSelected NS_SWIFT_NAME(UIAccessibilityTraits.selected);
/// Starts media when activated, so speech should stop.
extern const UIAccessibilityTraits UIAccessibilityTraitStartsMediaSession NS_SWIFT_NAME(UIAccessibilityTraits.startsMediaSession) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Text that does not change.
extern const UIAccessibilityTraits UIAccessibilityTraitStaticText NS_SWIFT_NAME(UIAccessibilityTraits.staticText);
/// Sums up the state of the app when it starts.
extern const UIAccessibilityTraits UIAccessibilityTraitSummaryElement NS_SWIFT_NAME(UIAccessibilityTraits.summaryElement);
/// Can be zoomed.
extern const UIAccessibilityTraits UIAccessibilityTraitSupportsZoom NS_SWIFT_NAME(UIAccessibilityTraits.supportsZoom) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A tab bar.
extern const UIAccessibilityTraits UIAccessibilityTraitTabBar NS_SWIFT_NAME(UIAccessibilityTraits.tabBar) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// A button that switches on and off.
extern const UIAccessibilityTraits UIAccessibilityTraitToggleButton NS_SWIFT_NAME(UIAccessibilityTraits.toggleButton) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Changes its label or value often.
extern const UIAccessibilityTraits UIAccessibilityTraitUpdatesFrequently NS_SWIFT_NAME(UIAccessibilityTraits.updatesFrequently);

/// Asks for a string to be spoken.
extern const UIAccessibilityNotifications UIAccessibilityAnnouncementNotification NS_SWIFT_NAME(UIAccessibility.Notification.announcement) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Tells that part of the screen changed.
extern const UIAccessibilityNotifications UIAccessibilityLayoutChangedNotification NS_SWIFT_NAME(UIAccessibility.Notification.layoutChanged);
/// Tells that content scrolled, with a description.
extern const UIAccessibilityNotifications UIAccessibilityPageScrolledNotification NS_SWIFT_NAME(UIAccessibility.Notification.pageScrolled) API_AVAILABLE(ios(4.2), macCatalyst(13.1));
/// Asks an assistive technology to pause.
extern const UIAccessibilityNotifications UIAccessibilityPauseAssistiveTechnologyNotification NS_SWIFT_NAME(UIAccessibility.Notification.pauseAssistiveTechnology) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Asks an assistive technology to resume.
extern const UIAccessibilityNotifications UIAccessibilityResumeAssistiveTechnologyNotification NS_SWIFT_NAME(UIAccessibility.Notification.resumeAssistiveTechnology) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Tells that most of the screen changed.
extern const UIAccessibilityNotifications UIAccessibilityScreenChangedNotification NS_SWIFT_NAME(UIAccessibility.Notification.screenChanged);

/// The kind of text an element holds, which changes how it is read aloud.
typedef NSString * UIAccessibilityTextualContext NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0), watchos(6.0));
/// How urgent an announcement is.
typedef NSString * UIAccessibilityPriority NS_TYPED_ENUM API_AVAILABLE(ios(17.0), watchos(10.0));

/// How an assistive technology moves through a container's elements.
typedef NS_ENUM(NSInteger, UIAccessibilityNavigationStyle) {
    /// The technology decides.
    UIAccessibilityNavigationStyleAutomatic = 0,
    /// Each element is visited on its own.
    UIAccessibilityNavigationStyleSeparate = 1,
    /// The elements are visited as one.
    UIAccessibilityNavigationStyleCombined = 2,
} API_AVAILABLE(ios(8.0), watchos(2.0));

/// What kind of container an element is, for assistive technologies.
typedef NS_ENUM(NSInteger, UIAccessibilityContainerType) {
    /// No particular kind.
    UIAccessibilityContainerTypeNone = 0,
    /// A table of data, which also adopts the data table protocol.
    UIAccessibilityContainerTypeDataTable,
    /// A list.
    UIAccessibilityContainerTypeList,
    /// A landmark of the page or screen.
    UIAccessibilityContainerTypeLandmark,
    /// A group of related elements, described by the container's own properties.
    UIAccessibilityContainerTypeSemanticGroup API_AVAILABLE(ios(13.0), tvos(13.0), watchos(6.0))
} API_AVAILABLE(ios(11.0), watchos(4.0));

NS_ASSUME_NONNULL_END
