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

/// What a subscription watches.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0)) CKSubscriptionType : NSInteger {
    /// Records that match a query.
    CKSubscriptionTypeQuery = 1,
    /// A zone.
    CKSubscriptionTypeRecordZone = 2,
    /// A database.
    CKSubscriptionTypeDatabase API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 3
};
@class CKNotificationInfo;
@class CKRecordZoneID;
/// What tells a subscription from others.
typedef NSString *CKSubscriptionID;

/// Makes the server tell the program of changes. The subclasses say which.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKSubscription : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// What tells it from others.
@property (readonly, copy) CKSubscriptionID _Nonnull subscriptionID API_AVAILABLE(watchos(6.0));
/// What it watches.
@property (readonly, assign) CKSubscriptionType subscriptionType API_AVAILABLE(watchos(6.0));
/// What the notification says.
@property (copy, nullable) CKNotificationInfo *notificationInfo API_AVAILABLE(watchos(6.0));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKQuerySubscriptionOptions : NSUInteger;
typedef enum CKQuerySubscriptionOptions CKQuerySubscriptionOptions;

/// What to be told of.
enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0)) CKQuerySubscriptionOptions : NSUInteger {
    /// New records.
    CKQuerySubscriptionOptionsFiresOnRecordCreation = 1 << 0,
    /// Records that have changed.
    CKQuerySubscriptionOptionsFiresOnRecordUpdate = 1 << 1,
    /// Records that were deleted.
    CKQuerySubscriptionOptionsFiresOnRecordDeletion = 1 << 2,
    /// Only the first of these.
    CKQuerySubscriptionOptionsFiresOnce = 1 << 3
};

/// Watches records that match a query.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0))
@interface CKQuerySubscription : CKSubscription <NSSecureCoding, NSCopying>
/// Makes a subscription for records of a type.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate options:(CKQuerySubscriptionOptions)querySubscriptionOptions API_DEPRECATED("No longer supported.", macos(10.12, 10.12), ios(10.0, 10.0), tvos(10.0, 10.0), watchos(6.0, 6.0));
/// Makes a subscription for records of a type, with an identifier.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate subscriptionID:(nonnull CKSubscriptionID)subscriptionID options:(CKQuerySubscriptionOptions)querySubscriptionOptions __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// The type of the records.
@property (readonly, copy) CKRecordType _Nonnull recordType;
/// What must be true of them.
@property (readonly, copy) NSPredicate * _Nonnull predicate;
/// The zone to watch, or nil for all.
@property (copy, nullable) CKRecordZoneID *zoneID;
/// What to be told of.
@property (readonly, assign) CKQuerySubscriptionOptions querySubscriptionOptions;
@end

/// Watches a zone.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0))
@interface CKRecordZoneSubscription : CKSubscription <NSSecureCoding, NSCopying>
/// Makes a subscription for a zone.
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID API_DEPRECATED("No longer supported.", macos(10.12, 10.12), ios(10.0, 10.0), tvos(10.0, 10.0), watchos(6.0, 6.0));
/// Makes a subscription for a zone, with an identifier.
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID subscriptionID:(nonnull CKSubscriptionID)subscriptionID __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// The zone.
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
/// The type of the records to watch, or nil for all.
@property (copy, nullable) CKRecordType recordType;
@end

/// Watches a database.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0))
@interface CKDatabaseSubscription : CKSubscription <NSSecureCoding, NSCopying>
/// Makes a subscription with a new identifier.
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", macos(10.12, 10.12), ios(10.0, 10.0), tvos(10.0, 10.0), watchos(6.0, 6.0));
/// Makes a subscription with a new identifier.
+ (nonnull instancetype)new NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Makes a subscription with an identifier.
- (nonnull instancetype)initWithSubscriptionID:(nonnull CKSubscriptionID)subscriptionID __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// The type of the records to watch, or nil for all.
@property (copy, nullable) CKRecordType recordType;
@end

/// What the notification of a subscription says.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(6.0))
@interface CKNotificationInfo : NSObject <NSSecureCoding, NSCopying>
/// The text.
@property (copy, nullable) NSString *alertBody API_UNAVAILABLE(tvos);
/// The key of the text in the program's strings.
@property (copy, nullable) NSString *alertLocalizationKey API_UNAVAILABLE(tvos);
/// The fields of the record that go into the text.
@property (copy, nullable) NSArray<CKRecordFieldKey> *alertLocalizationArgs API_UNAVAILABLE(tvos);
/// The title.
@property (copy, nullable) NSString *title API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
/// The key of the title in the program's strings.
@property (copy, nullable) NSString *titleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
/// The fields of the record that go into the title.
@property (copy, nullable) NSArray<CKRecordFieldKey> *titleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
/// A second title.
@property (copy, nullable) NSString *subtitle API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
/// The key of the second title in the program's strings.
@property (copy, nullable) NSString *subtitleLocalizationKey API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
/// The fields of the record that go into the second title.
@property (copy, nullable) NSArray<CKRecordFieldKey> *subtitleLocalizationArgs API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos);
/// The key of the button's text in the program's strings.
@property (copy, nullable) NSString *alertActionLocalizationKey API_UNAVAILABLE(tvos);
/// The image to show while the program opens.
@property (copy, nullable) NSString *alertLaunchImage API_UNAVAILABLE(tvos);
/// The sound file to play.
@property (copy, nullable) NSString *soundName API_UNAVAILABLE(tvos);
/// Fields of the record to send with it, three at most.
@property (copy, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
/// Whether the number on the program's icon goes up.
@property (assign) BOOL shouldBadge API_AVAILABLE(tvos(10.0));
/// Whether the program is started to fetch what is new.
@property (assign) BOOL shouldSendContentAvailable;
/// Whether an extension can change it before it is shown.
@property (assign) BOOL shouldSendMutableContent API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
/// The kind of notification, which says what buttons it has.
@property (copy, nullable) NSString *category API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos);
/// What makes a new one take the place of an old one.
@property (copy, nullable) NSString *collapseIDKey API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@end

#ifdef __cplusplus
}
#endif
