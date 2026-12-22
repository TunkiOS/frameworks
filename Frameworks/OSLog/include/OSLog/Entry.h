#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class OSLogMessageComponent;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) OSLogEntryStoreCategory : NSInteger;
typedef enum OSLogEntryStoreCategory OSLogEntryStoreCategory;

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntry.StoreCategory"))) OSLogEntryStoreCategory : NSInteger {
    OSLogEntryStoreCategoryUndefined,
    OSLogEntryStoreCategoryMetadata,
    OSLogEntryStoreCategoryShortTerm,
    OSLogEntryStoreCategoryLongTermAuto,
    OSLogEntryStoreCategoryLongTerm1,
    OSLogEntryStoreCategoryLongTerm3,
    OSLogEntryStoreCategoryLongTerm7,
    OSLogEntryStoreCategoryLongTerm14,
    OSLogEntryStoreCategoryLongTerm30
};
#else
typedef NSInteger OSLogEntryStoreCategory;

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntry.StoreCategory"))) {
    OSLogEntryStoreCategoryUndefined,
    OSLogEntryStoreCategoryMetadata,
    OSLogEntryStoreCategoryShortTerm,
    OSLogEntryStoreCategoryLongTermAuto,
    OSLogEntryStoreCategoryLongTerm1,
    OSLogEntryStoreCategoryLongTerm3,
    OSLogEntryStoreCategoryLongTerm7,
    OSLogEntryStoreCategoryLongTerm14,
    OSLogEntryStoreCategoryLongTerm30
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntry : NSObject
@property (readonly, nonatomic) NSString * _Nonnull composedMessage API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSDate * _Nonnull date API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) OSLogEntryStoreCategory storeCategory API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0))
@protocol OSLogEntryFromProcess
@property (readonly, nonatomic) os_activity_id_t activityIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSString * _Nonnull process API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) pid_t processIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSString * _Nonnull sender API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) uint64_t threadIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0))
@protocol OSLogEntryWithPayload
@property (readonly, nonatomic) NSString * _Nonnull category API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSArray<OSLogMessageComponent *> * _Nonnull components API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSString * _Nonnull formatString API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSString * _Nonnull subsystem API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@interface OSLogEntry() <NSSecureCoding>
@end

#endif

#ifdef __cplusplus
}
#endif
