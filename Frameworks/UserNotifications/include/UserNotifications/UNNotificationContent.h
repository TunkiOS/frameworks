#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationAttachment;
@class UNNotificationSound;

#ifdef __cplusplus
extern "C" {
#endif

/// An object that can change what a notification shows.
API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol UNNotificationContentProviding <NSObject>
@end

enum __attribute__((enum_extensibility(open))) UNNotificationInterruptionLevel : NSUInteger;
typedef enum UNNotificationInterruptionLevel UNNotificationInterruptionLevel;

/// How much a notification may disturb.
enum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) UNNotificationInterruptionLevel : NSUInteger {
    /// It is only added to the list.
    UNNotificationInterruptionLevelPassive,
    /// It is shown at once, with its sound.
    UNNotificationInterruptionLevelActive,
    /// It is shown even if the user wants only what matters now.
    UNNotificationInterruptionLevelTimeSensitive,
    /// It is shown and heard no matter what is set.
    UNNotificationInterruptionLevelCritical
};

/// What a notification shows.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationContent : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
/// Images, sounds and movies.
@property (readonly, copy, atomic) NSArray<UNNotificationAttachment *> *attachments API_UNAVAILABLE(tvos);
/// The number for the program's icon. 0 removes it, and nil leaves it as it is.
@property (readonly, copy, atomic, nullable) NSNumber *badge;
/// The text.
@property (readonly, copy, atomic) NSString *body API_UNAVAILABLE(tvos);
/// The kind of notification, which says what buttons it has.
@property (readonly, copy, atomic) NSString *categoryIdentifier API_UNAVAILABLE(tvos);
/// The image to show while the program opens.
@property (readonly, copy, atomic) NSString * _Nonnull launchImageName API_UNAVAILABLE(macos, tvos);
/// What to play.
@property (readonly, copy, atomic, nullable) UNNotificationSound *sound API_UNAVAILABLE(tvos);
/// A second title.
@property (readonly, copy, atomic) NSString *subtitle API_UNAVAILABLE(tvos);
/// What notifications that belong together have in common.
@property (readonly, copy, atomic) NSString *threadIdentifier API_UNAVAILABLE(tvos);
/// The title.
@property (readonly, copy, atomic) NSString *title API_UNAVAILABLE(tvos);
/// What the program added for itself.
@property (readonly, copy, atomic) NSDictionary *userInfo API_UNAVAILABLE(tvos);
/// What to call this one when several are summed up.
@property (readonly, copy, atomic) NSString * _Nonnull summaryArgument API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
/// How many things this one counts as when several are summed up.
@property (readonly, assign, atomic) NSUInteger summaryArgumentCount API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
/// What says which scene of the program should show it.
@property (readonly, copy, atomic, nullable) NSString *targetContentIdentifier API_AVAILABLE(ios(13.0));
/// How much it may disturb.
@property (readonly, assign, atomic) UNNotificationInterruptionLevel interruptionLevel API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// How much it matters among the program's others, from 0 to 1.
@property (readonly, assign, atomic) double relevanceScore API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// What decides if it is shown while the user has set a focus.
@property (readonly, copy, atomic, nullable) NSString *filterCriteria API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0)) API_UNAVAILABLE(tvos);
/// The same content, as an object changes it.
- (nullable UNNotificationContent *)contentByUpdatingWithProvider:(nonnull id<UNNotificationContentProviding>)provider error:(out NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) __attribute__((swift_name("updating(from:)")));
@end

/// What a notification shows, for a program to fill in.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNMutableNotificationContent : UNNotificationContent
/// Images, sounds and movies.
@property (readwrite, copy, atomic) NSArray<UNNotificationAttachment *> *attachments API_UNAVAILABLE(tvos);
/// The number for the program's icon. 0 removes it, and nil leaves it as it is.
@property (readwrite, copy, atomic, nullable) NSNumber *badge;
/// The text.
@property (readwrite, copy, atomic) NSString *body API_UNAVAILABLE(tvos);
/// The kind of notification, which says what buttons it has.
@property (readwrite, copy, atomic) NSString *categoryIdentifier API_UNAVAILABLE(tvos);
/// The image to show while the program opens.
@property (readwrite, copy, atomic) NSString * _Nonnull launchImageName API_UNAVAILABLE(macos, tvos);
/// What to play.
@property (readwrite, copy, atomic, nullable) UNNotificationSound *sound API_UNAVAILABLE(tvos);
/// A second title.
@property (readwrite, copy, atomic) NSString *subtitle API_UNAVAILABLE(tvos);
/// What notifications that belong together have in common.
@property (readwrite, copy, atomic) NSString *threadIdentifier API_UNAVAILABLE(tvos);
/// The title.
@property (readwrite, copy, atomic) NSString *title API_UNAVAILABLE(tvos);
/// What the program adds for itself.
@property (readwrite, copy, atomic) NSDictionary *userInfo API_UNAVAILABLE(tvos);
/// What to call this one when several are summed up.
@property (readwrite, copy, atomic) NSString * _Nonnull summaryArgument API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
/// How many things this one counts as when several are summed up.
@property (assign, readwrite, atomic) NSUInteger summaryArgumentCount API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
/// What says which scene of the program should show it.
@property (readwrite, copy, atomic, nullable) NSString *targetContentIdentifier API_AVAILABLE(ios(13.0));
/// How much it may disturb.
@property (assign, readwrite, atomic) UNNotificationInterruptionLevel interruptionLevel API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// How much it matters among the program's others, from 0 to 1.
@property (assign, readwrite, atomic) double relevanceScore API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// What decides if it is shown while the user has set a focus.
@property (readwrite, copy, atomic, nullable) NSString *filterCriteria API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
