#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKSubscriptionType : NSInteger;
typedef enum CKSubscriptionType CKSubscriptionType;

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0)) CKSubscriptionType : NSInteger {
    CKSubscriptionTypeQuery = 1,
    CKSubscriptionTypeRecordZone = 2,
    CKSubscriptionTypeDatabase API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 3
};
@class CKNotificationInfo;
@class CKRecordZoneID;
typedef NSString *CKSubscriptionID;

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKSubscription : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy) CKSubscriptionID _Nonnull subscriptionID API_AVAILABLE(watchos(6.0));
@property (readonly, assign) CKSubscriptionType subscriptionType API_AVAILABLE(watchos(6.0));
@property (copy, nullable) CKNotificationInfo *notificationInfo API_AVAILABLE(watchos(6.0));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKQuerySubscriptionOptions : NSUInteger;
typedef enum CKQuerySubscriptionOptions CKQuerySubscriptionOptions;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0)) CKQuerySubscriptionOptions : NSUInteger {
    CKQuerySubscriptionOptionsFiresOnRecordCreation = 1 << 0,
    CKQuerySubscriptionOptionsFiresOnRecordUpdate = 1 << 1,
    CKQuerySubscriptionOptionsFiresOnRecordDeletion = 1 << 2,
    CKQuerySubscriptionOptionsFiresOnce = 1 << 3
};

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0))
@interface CKQuerySubscription : CKSubscription <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate options:(CKQuerySubscriptionOptions)querySubscriptionOptions API_DEPRECATED("No longer supported.", macos(10.12, 10.12), ios(10.0, 10.0), tvos(10.0, 10.0), watchos(6.0, 6.0));
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate subscriptionID:(nonnull CKSubscriptionID)subscriptionID options:(CKQuerySubscriptionOptions)querySubscriptionOptions __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (readonly, copy) CKRecordType _Nonnull recordType;
@property (readonly, copy) NSPredicate * _Nonnull predicate;
@property (copy, nullable) CKRecordZoneID *zoneID;
@property (readonly, assign) CKQuerySubscriptionOptions querySubscriptionOptions;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0))
@interface CKRecordZoneSubscription : CKSubscription <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID API_DEPRECATED("No longer supported.", macos(10.12, 10.12), ios(10.0, 10.0), tvos(10.0, 10.0), watchos(6.0, 6.0));
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID subscriptionID:(nonnull CKSubscriptionID)subscriptionID __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@property (copy, nullable) CKRecordType recordType;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0))
@interface CKDatabaseSubscription : CKSubscription <NSSecureCoding, NSCopying>
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", macos(10.12, 10.12), ios(10.0, 10.0), tvos(10.0, 10.0), watchos(6.0, 6.0));
+ (nonnull instancetype)new NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithSubscriptionID:(nonnull CKSubscriptionID)subscriptionID __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (copy, nullable) CKRecordType recordType;
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0))
@interface CKNotificationInfo : NSObject <NSSecureCoding, NSCopying>
@property (copy, nullable) NSString *alertBody API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *alertLocalizationKey API_UNAVAILABLE(tvos);
@property (copy, nullable) NSArray<CKRecordFieldKey> *alertLocalizationArgs API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *title API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *titleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSArray<CKRecordFieldKey> *titleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *subtitle API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *subtitleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSArray<CKRecordFieldKey> *subtitleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *alertActionLocalizationKey API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *alertLaunchImage API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *soundName API_UNAVAILABLE(tvos);
@property (copy, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@property (assign) BOOL shouldBadge API_AVAILABLE(tvos(10.0));
@property (assign) BOOL shouldSendContentAvailable;
@property (assign) BOOL shouldSendMutableContent API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@property (copy, nullable) NSString *category API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *collapseIDKey API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@end

#ifdef __cplusplus
}
#endif
