#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class CLRegion;

/// A notification the app schedules for itself, from before the
/// UserNotifications framework: when it fires, what it says and plays, and
/// what it carries. The application keeps scheduled ones; nothing here
/// shows them.
API_DEPRECATED("", ios(4.0, 10.0), watchos(2.0, 3.0)) API_UNAVAILABLE(visionos, tvos) NS_SWIFT_UI_ACTOR
@interface UILocalNotification : NSObject <NSCopying, NSCoding>

/// A notification with nothing set: it has an action and a region fires it only once.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a notification from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// When it fires.
@property (nullable, nonatomic, copy) NSDate *fireDate;
/// The time zone the fire date is read in; nil for an absolute moment.
@property (nullable, nonatomic, copy) NSTimeZone *timeZone;
/// The calendar unit it repeats by; 0 for no repeating.
@property (nonatomic) NSCalendarUnit repeatInterval;
/// The calendar the repeat interval is counted in.
@property (nullable, nonatomic, copy) NSCalendar *repeatCalendar;
/// Whether a region fires it only the first time; true at first.
@property (nonatomic, assign) BOOL regionTriggersOnce API_AVAILABLE(ios(8.0), watchos(2.0));
/// The alert's text.
@property (nullable, nonatomic, copy) NSString *alertBody;
/// Whether the alert offers to open the app; true at first.
@property (nonatomic) BOOL hasAction;
/// The title of the alert's action.
@property (nullable, nonatomic, copy) NSString *alertAction;
/// The launch image shown when the app opens from the alert.
@property (nullable, nonatomic, copy) NSString *alertLaunchImage;
/// A short title above the alert's text.
@property (nullable, nonatomic, copy) NSString *alertTitle API_AVAILABLE(ios(8.2), watchos(2.0));
/// The sound played, a file of the bundle or `UILocalNotificationDefaultSoundName`.
@property (nullable, nonatomic, copy) NSString *soundName;
/// The badge it sets on the icon; 0 leaves the badge alone.
@property (nonatomic) NSInteger applicationIconBadgeNumber;
/// Property-list values kept with it; other values raise an exception.
@property (nullable, nonatomic, copy) NSDictionary *userInfo;
/// The identifier of the action category it uses.
@property (nullable, nonatomic, copy) NSString *category API_AVAILABLE(ios(8.0), watchos(2.0));

@end

/// The region of a notification, apart because its class is CoreLocation's.
@interface UILocalNotification (UILocalNotificationRegion)
/// A region whose crossing fires it.
@property (nullable, nonatomic, copy) CLRegion *region API_DEPRECATED("", ios(8.0, 10.0)) API_AVAILABLE(watchos(2.0));
@end

/// The name that stands for the system's default notification sound.
extern NSString *const UILocalNotificationDefaultSoundName API_DEPRECATED("", ios(4.0, 10.0), watchos(2.0, 3.0)) API_UNAVAILABLE(visionos, tvos);

NS_ASSUME_NONNULL_END
