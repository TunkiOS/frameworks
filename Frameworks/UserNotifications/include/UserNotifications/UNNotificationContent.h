#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationAttachment;
@class UNNotificationSound;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol UNNotificationContentProviding <NSObject>
@end

enum __attribute__((enum_extensibility(open))) UNNotificationInterruptionLevel : NSUInteger;
typedef enum UNNotificationInterruptionLevel UNNotificationInterruptionLevel;

enum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) UNNotificationInterruptionLevel : NSUInteger {
    UNNotificationInterruptionLevelPassive,
    UNNotificationInterruptionLevelActive,
    UNNotificationInterruptionLevelTimeSensitive,
    UNNotificationInterruptionLevelCritical
};

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationContent : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSArray<UNNotificationAttachment *> *attachments API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic, nullable) NSNumber *badge;
@property (readonly, copy, atomic) NSString *body API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSString *categoryIdentifier API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSString * _Nonnull launchImageName API_UNAVAILABLE(macos, tvos);
@property (readonly, copy, atomic, nullable) UNNotificationSound *sound API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSString *subtitle API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSString *threadIdentifier API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSString *title API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSDictionary *userInfo API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic) NSString * _Nonnull summaryArgument API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
@property (readonly, assign, atomic) NSUInteger summaryArgumentCount API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
@property (readonly, copy, atomic, nullable) NSString *targetContentIdentifier API_AVAILABLE(ios(13.0));
@property (readonly, assign, atomic) UNNotificationInterruptionLevel interruptionLevel API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (readonly, assign, atomic) double relevanceScore API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (readonly, copy, atomic, nullable) NSString *filterCriteria API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0)) API_UNAVAILABLE(tvos);
- (nullable UNNotificationContent *)contentByUpdatingWithProvider:(nonnull id<UNNotificationContentProviding>)provider error:(out NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) __attribute__((swift_name("updating(from:)")));
@end

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNMutableNotificationContent : UNNotificationContent
@property (readwrite, copy, atomic) NSArray<UNNotificationAttachment *> *attachments API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic, nullable) NSNumber *badge;
@property (readwrite, copy, atomic) NSString *body API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSString *categoryIdentifier API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSString * _Nonnull launchImageName API_UNAVAILABLE(macos, tvos);
@property (readwrite, copy, atomic, nullable) UNNotificationSound *sound API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSString *subtitle API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSString *threadIdentifier API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSString *title API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSDictionary *userInfo API_UNAVAILABLE(tvos);
@property (readwrite, copy, atomic) NSString * _Nonnull summaryArgument API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
@property (assign, readwrite, atomic) NSUInteger summaryArgumentCount API_DEPRECATED("No longer supported.", ios(12.0, 15.0), tvos(12.0, 15.0), watchos(5.0, 8.0));
@property (readwrite, copy, atomic, nullable) NSString *targetContentIdentifier API_AVAILABLE(ios(13.0));
@property (assign, readwrite, atomic) UNNotificationInterruptionLevel interruptionLevel API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (assign, readwrite, atomic) double relevanceScore API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (readwrite, copy, atomic, nullable) NSString *filterCriteria API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
