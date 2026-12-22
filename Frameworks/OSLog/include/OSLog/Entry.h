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

/// How long the system keeps an entry.
enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntry.StoreCategory"))) OSLogEntryStoreCategory : NSInteger {
    /// It isn't known.
    OSLogEntryStoreCategoryUndefined,
    /// The entry belongs to the store itself.
    OSLogEntryStoreCategoryMetadata,
    /// For a short time, as long as there is room.
    OSLogEntryStoreCategoryShortTerm,
    /// For as long as the system finds right.
    OSLogEntryStoreCategoryLongTermAuto,
    /// For a day.
    OSLogEntryStoreCategoryLongTerm1,
    /// For three days.
    OSLogEntryStoreCategoryLongTerm3,
    /// For a week.
    OSLogEntryStoreCategoryLongTerm7,
    /// For two weeks.
    OSLogEntryStoreCategoryLongTerm14,
    /// For thirty days.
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

/// Something that was written to the log. The subclasses are the kinds of entries.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntry : NSObject
/// The text, with the arguments filled in.
@property (readonly, nonatomic) NSString * _Nonnull composedMessage API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// When it was written.
@property (readonly, nonatomic) NSDate * _Nonnull date API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// How long the system keeps it.
@property (readonly, nonatomic) OSLogEntryStoreCategory storeCategory API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

/// What an entry knows of the program that wrote it.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0))
@protocol OSLogEntryFromProcess
/// The activity that was going on, or 0.
@property (readonly, nonatomic) os_activity_id_t activityIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The name of the program.
@property (readonly, nonatomic) NSString * _Nonnull process API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The number of the process.
@property (readonly, nonatomic) pid_t processIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The library, framework or program that the call was in.
@property (readonly, nonatomic) NSString * _Nonnull sender API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The number of the thread.
@property (readonly, nonatomic) uint64_t threadIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

/// What an entry has if it was made with a format.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0))
@protocol OSLogEntryWithPayload
/// The category of the log.
@property (readonly, nonatomic) NSString * _Nonnull category API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The parts of the format, each with its argument.
@property (readonly, nonatomic) NSArray<OSLogMessageComponent *> * _Nonnull components API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The format, before the arguments were filled in.
@property (readonly, nonatomic) NSString * _Nonnull formatString API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The subsystem of the log.
@property (readonly, nonatomic) NSString * _Nonnull subsystem API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

/// What is only for the framework.
API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@interface OSLogEntry() <NSSecureCoding>
@end

#endif

#ifdef __cplusplus
}
#endif
