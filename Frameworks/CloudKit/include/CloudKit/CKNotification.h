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

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKNotificationID : NSObject <NSCopying, NSSecureCoding>
@end

enum __attribute__((enum_extensibility(open))) CKNotificationType : NSInteger;
typedef enum CKNotificationType CKNotificationType;

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKNotificationType : NSInteger {
    CKNotificationTypeQuery = 1,
    CKNotificationTypeRecordZone = 2,
    CKNotificationTypeReadNotification = 3,
    CKNotificationTypeDatabase API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 4
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKNotification : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)notificationFromRemoteNotificationDictionary:(nonnull NSDictionary *)notificationDictionary;
@property (readonly, assign, nonatomic) CKNotificationType notificationType;
@property (readonly, copy, nonatomic, nullable) CKNotificationID *notificationID;
@property (readonly, copy, nonatomic, nullable) NSString *containerIdentifier;
@property (readonly, copy, nonatomic, nullable) CKRecordID *subscriptionOwnerUserRecordID API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, assign, nonatomic) BOOL isPruned;
@property (readonly, copy, nonatomic, nullable) CKSubscriptionID subscriptionID API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0));
@end

API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), tvos(9.0, 17.0), watchos(3.0, 10.0))
@interface CKNotification(DeprecatedAPSProperties)
@property (readonly, copy, nonatomic, nullable) NSString *alertBody API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *alertLocalizationKey API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *alertLocalizationArgs API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *title API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *titleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *titleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *subtitle API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *subtitleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *subtitleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *alertActionLocalizationKey API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *alertLaunchImage API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSNumber *badge API_AVAILABLE(tvos(10.0)) API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0));
@property (readonly, copy, nonatomic, nullable) NSString *soundName API_DEPRECATED("No longer supported.", ios(8.0, 17.0), macos(10.10, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonatomic, nullable) NSString *category API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((enum_extensibility(open))) CKQueryNotificationReason : NSInteger;
typedef enum CKQueryNotificationReason CKQueryNotificationReason;

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKQueryNotificationReason : NSInteger {
    CKQueryNotificationReasonRecordCreated = 1,
    CKQueryNotificationReasonRecordUpdated,
    CKQueryNotificationReasonRecordDeleted
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQueryNotification : CKNotification
@property (readonly, assign, nonatomic) CKQueryNotificationReason queryNotificationReason;
@property (readonly, copy, nonatomic, nullable) NSDictionary<NSString *,id> *recordFields;
@property (readonly, copy, nonatomic, nullable) CKRecordID *recordID;
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordZoneNotification : CKNotification
@property (readonly, copy, nonatomic, nullable) CKRecordZoneID *recordZoneID;
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKDatabaseNotification : CKNotification
@property (readonly, assign, nonatomic) CKDatabaseScope databaseScope;
@end

#ifdef __cplusplus
}
#endif
