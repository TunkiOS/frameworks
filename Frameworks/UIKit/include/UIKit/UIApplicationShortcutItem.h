#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The system glyphs a quick action can show.
typedef NS_ENUM(NSInteger, UIApplicationShortcutIconType) {
    /// A pencil over paper, for writing something new.
    UIApplicationShortcutIconTypeCompose,
    /// Start playing.
    UIApplicationShortcutIconTypePlay,
    /// Pause.
    UIApplicationShortcutIconTypePause,
    /// A plus sign, for adding.
    UIApplicationShortcutIconTypeAdd,
    /// A location arrow.
    UIApplicationShortcutIconTypeLocation,
    /// A magnifying glass, for searching.
    UIApplicationShortcutIconTypeSearch,
    /// The share glyph.
    UIApplicationShortcutIconTypeShare,
    /// A crossed circle, for something not allowed.
    UIApplicationShortcutIconTypeProhibit API_AVAILABLE(ios(9.1)),
    /// A person.
    UIApplicationShortcutIconTypeContact API_AVAILABLE(ios(9.1)),
    /// A house.
    UIApplicationShortcutIconTypeHome API_AVAILABLE(ios(9.1)),
    /// A pin on a map.
    UIApplicationShortcutIconTypeMarkLocation API_AVAILABLE(ios(9.1)),
    /// A star.
    UIApplicationShortcutIconTypeFavorite API_AVAILABLE(ios(9.1)),
    /// A heart.
    UIApplicationShortcutIconTypeLove API_AVAILABLE(ios(9.1)),
    /// A cloud.
    UIApplicationShortcutIconTypeCloud API_AVAILABLE(ios(9.1)),
    /// An invitation.
    UIApplicationShortcutIconTypeInvitation API_AVAILABLE(ios(9.1)),
    /// A check mark, for confirming.
    UIApplicationShortcutIconTypeConfirmation API_AVAILABLE(ios(9.1)),
    /// An envelope.
    UIApplicationShortcutIconTypeMail API_AVAILABLE(ios(9.1)),
    /// A speech bubble.
    UIApplicationShortcutIconTypeMessage API_AVAILABLE(ios(9.1)),
    /// A calendar page.
    UIApplicationShortcutIconTypeDate API_AVAILABLE(ios(9.1)),
    /// A clock.
    UIApplicationShortcutIconTypeTime API_AVAILABLE(ios(9.1)),
    /// A camera, for taking a photo.
    UIApplicationShortcutIconTypeCapturePhoto API_AVAILABLE(ios(9.1)),
    /// A video camera, for recording.
    UIApplicationShortcutIconTypeCaptureVideo API_AVAILABLE(ios(9.1)),
    /// A task to do.
    UIApplicationShortcutIconTypeTask API_AVAILABLE(ios(9.1)),
    /// A task done.
    UIApplicationShortcutIconTypeTaskCompleted API_AVAILABLE(ios(9.1)),
    /// An alarm clock.
    UIApplicationShortcutIconTypeAlarm API_AVAILABLE(ios(9.1)),
    /// A bookmark.
    UIApplicationShortcutIconTypeBookmark API_AVAILABLE(ios(9.1)),
    /// Crossed arrows, for shuffling.
    UIApplicationShortcutIconTypeShuffle API_AVAILABLE(ios(9.1)),
    /// A speaker, for sound.
    UIApplicationShortcutIconTypeAudio API_AVAILABLE(ios(9.1)),
    /// Circling arrows, for refreshing.
    UIApplicationShortcutIconTypeUpdate API_AVAILABLE(ios(9.1))
} API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIApplicationShortcutIcon.IconType);

/// The picture beside a quick action: a system glyph, a symbol, or an
/// image of the app's bundle drawn as a template.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIApplicationShortcutIcon : NSObject <NSCopying>

/// An icon showing one of the system's glyphs.
+ (instancetype)iconWithType:(UIApplicationShortcutIconType)type NS_SWIFT_NAME(icon(type:));

/// An icon drawn from an image of the app's bundle, tinted as a template.
+ (instancetype)iconWithTemplateImageName:(NSString *)templateImageName NS_SWIFT_NAME(icon(templateImageName:));

/// An icon showing a symbol of the system's symbol set.
+ (instancetype)iconWithSystemImageName:(NSString *)systemImageName NS_SWIFT_NAME(icon(systemImageName:)) API_AVAILABLE(ios(13.0));

@end

/// A quick action the app offers outside itself (on the Home Screen
/// icon's menu): a type the app recognizes, a title, and optional details.
/// Shortcut items do not change; their mutable subclass does.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIApplicationShortcutItem : NSObject <NSCopying, NSMutableCopying>

- (instancetype)init NS_UNAVAILABLE;

/// An item with every value given; the user info must be property-list values.
- (instancetype)initWithType:(NSString *)type localizedTitle:(NSString *)localizedTitle localizedSubtitle:(nullable NSString *)localizedSubtitle icon:(nullable UIApplicationShortcutIcon *)icon userInfo:(nullable NSDictionary<NSString *, id <NSSecureCoding>> *)userInfo NS_DESIGNATED_INITIALIZER;

/// An item with only a type and a title.
- (instancetype)initWithType:(NSString *)type localizedTitle:(NSString *)localizedTitle;

/// The app's own name for the action, which it checks when the action is chosen.
@property (nonatomic, copy, readonly) NSString *type;
/// The title shown, already localized.
@property (nonatomic, copy, readonly) NSString *localizedTitle;
/// A line shown under the title, if any.
@property (nullable, nonatomic, copy, readonly) NSString *localizedSubtitle;
/// The icon shown beside the title, if any.
@property (nullable, nonatomic, copy, readonly) UIApplicationShortcutIcon *icon;
/// Values the app keeps with the item.
@property (nullable, nonatomic, copy, readonly) NSDictionary<NSString *, id <NSSecureCoding>> *userInfo;
/// The identifier that picks which scene opens for the action.
@property (nullable, nonatomic, copy, readonly) id targetContentIdentifier API_AVAILABLE(ios(13.0));

@end

/// A shortcut item whose values can be changed.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIMutableApplicationShortcutItem : UIApplicationShortcutItem

/// The app's own name for the action.
@property (nonatomic, copy) NSString *type;
/// The title shown.
@property (nonatomic, copy) NSString *localizedTitle;
/// The line under the title.
@property (nullable, nonatomic, copy) NSString *localizedSubtitle;
/// The icon beside the title.
@property (nullable, nonatomic, copy) UIApplicationShortcutIcon *icon;
/// Values kept with the item.
@property (nullable, nonatomic, copy) NSDictionary<NSString *, id <NSSecureCoding>> *userInfo;
/// The identifier that picks the scene.
@property (nullable, nonatomic, copy) id targetContentIdentifier API_AVAILABLE(ios(13.0));

@end

NS_ASSUME_NONNULL_END
