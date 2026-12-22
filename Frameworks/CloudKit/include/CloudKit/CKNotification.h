#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabase.h>
#import <CloudKit/CKRecord.h>

@class CKRecordID;
@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

/// What tells a notification from others.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKNotificationID : NSObject <NSCopying, NSSecureCoding>
@end

enum __attribute__((enum_extensibility(open))) CKNotificationType : NSInteger;
typedef enum CKNotificationType CKNotificationType;

/// What a notification is about.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKNotificationType : NSInteger {
    /// Records that match a query.
    CKNotificationTypeQuery = 1,
    /// A zone.
    CKNotificationTypeRecordZone = 2,
    /// One that was read. This is no longer used.
    CKNotificationTypeReadNotification = 3,
    /// A database.
    CKNotificationTypeDatabase API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 4
};

/// What the server sent because of a subscription.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKNotification : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Reads a notification from what the program was given, or returns nil if it isn't one.
+ (nullable instancetype)notificationFromRemoteNotificationDictionary:(nonnull NSDictionary *)notificationDictionary;
/// What it is about.
@property (readonly, assign, nonatomic) CKNotificationType notificationType;
/// What tells it from others.
@property (readonly, copy, nonatomic, nullable) CKNotificationID *notificationID;
/// The container that it is about.
@property (readonly, copy, nonatomic, nullable) NSString *containerIdentifier;
/// Whose subscription it was.
@property (readonly, copy, nonatomic, nullable) CKRecordID *subscriptionOwnerUserRecordID API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether something was left out so that it could be sent.
@property (readonly, assign, nonatomic) BOOL isPruned;
/// The subscription.
@property (readonly, copy, nonatomic, nullable) CKSubscriptionID subscriptionID API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0));
@end

/// What was shown to the user. UserNotifications has it too.
API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), tvos(9.0, 17.0), watchos(3.0, 10.0))
@interface CKNotification(DeprecatedAPSProperties)
/// The text.
@property (readonly, copy, nonatomic, nullable) NSString *alertBody API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
/// The key of the text in the program's strings.
@property (readonly, copy, nonatomic, nullable) NSString *alertLocalizationKey API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
/// The fields of the record that go into the text.
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *alertLocalizationArgs API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
/// The title.
@property (readonly, copy, nonatomic, nullable) NSString *title API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
/// The key of the title in the program's strings.
@property (readonly, copy, nonatomic, nullable) NSString *titleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
/// The fields of the record that go into the title.
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *titleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
/// A second title.
@property (readonly, copy, nonatomic, nullable) NSString *subtitle API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
/// The key of the second title in the program's strings.
@property (readonly, copy, nonatomic, nullable) NSString *subtitleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
/// The fields of the record that go into the second title.
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *subtitleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
/// The key of the button's text in the program's strings.
@property (readonly, copy, nonatomic, nullable) NSString *alertActionLocalizationKey API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
/// The image to show while the program opens.
@property (readonly, copy, nonatomic, nullable) NSString *alertLaunchImage API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
/// The number for the program's icon.
@property (readonly, copy, nonatomic, nullable) NSNumber *badge API_AVAILABLE(tvos(10.0)) API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0));
/// The sound file to play.
@property (readonly, copy, nonatomic, nullable) NSString *soundName API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
/// The kind of notification, which says what buttons it has.
@property (readonly, copy, nonatomic, nullable) NSString *category API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((enum_extensibility(open))) CKQueryNotificationReason : NSInteger;
typedef enum CKQueryNotificationReason CKQueryNotificationReason;

/// What happened to a record.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKQueryNotificationReason : NSInteger {
    /// It was made.
    CKQueryNotificationReasonRecordCreated = 1,
    /// It was changed.
    CKQueryNotificationReasonRecordUpdated,
    /// It was deleted.
    CKQueryNotificationReasonRecordDeleted
};

/// Something happened to a record that matches a query.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQueryNotification : CKNotification
/// What happened.
@property (readonly, assign, nonatomic) CKQueryNotificationReason queryNotificationReason;
/// Some of its fields.
@property (readonly, copy, nonatomic, nullable) NSDictionary<NSString *,id> *recordFields;
/// The record.
@property (readonly, copy, nonatomic, nullable) CKRecordID *recordID;
/// Which database it is about.
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

/// Something in a zone has changed.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordZoneNotification : CKNotification
/// The zone.
@property (readonly, copy, nonatomic, nullable) CKRecordZoneID *recordZoneID;
/// Which database it is about.
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

/// Something in a database has changed.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKDatabaseNotification : CKNotification
/// Which database it is about.
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope;
@end

#ifdef __cplusplus
}
#endif
