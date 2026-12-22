#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class OSLogEnumerator;
@class OSLogPosition;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) OSLogStoreScope : NSInteger;
typedef enum OSLogStoreScope OSLogStoreScope;

/// Whose entries a store has.
enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogStore.Scope"))) OSLogStoreScope : NSInteger {
    /// Those of all programs.
    OSLogStoreSystem API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos) = 0,
    /// Those of this process.
    OSLogStoreCurrentProcessIdentifier = 1
};
#else
typedef NSInteger OSLogStoreScope;

enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogStore.Scope"))) {
    OSLogStoreSystem API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos) = 0,
    OSLogStoreCurrentProcessIdentifier = 1
};
#endif
#ifdef __OBJC__

/// Entries of the log that can be read.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogStore : NSObject
/// Not for programs: use one of the class's methods.
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", macos(10.15, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);
/// Goes through the entries from a position on that a predicate accepts.
- (nullable OSLogEnumerator *)entriesEnumeratorWithOptions:(OSLogEnumeratorOptions)options position:(nullable OSLogPosition *)position predicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_private));
/// The position of a date.
- (nonnull OSLogPosition *)positionWithDate:(nonnull NSDate *)date API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("position(date:)")));
/// The position some seconds from the end. Negative numbers are before it.
- (nonnull OSLogPosition *)positionWithTimeIntervalSinceEnd:(NSTimeInterval)seconds API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("position(timeIntervalSinceEnd:)")));
/// The position some seconds after the system was last started.
- (nonnull OSLogPosition *)positionWithTimeIntervalSinceLatestBoot:(NSTimeInterval)seconds API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("position(timeIntervalSinceLatestBoot:)")));
@end

/// Where stores come from.
@interface OSLogStore (Stores)
/// The store of this computer. Not every program may read it.
+ (nullable instancetype)localStoreAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((swift_name("local()")));
/// The store of all programs or of this process.
+ (nullable instancetype)storeWithScope:(OSLogStoreScope)scope error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// The store in a log archive.
+ (nullable instancetype)storeWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0));
/// Goes through all entries, from the oldest.
- (nullable OSLogEnumerator *)entriesEnumeratorAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
@end

#endif

#ifdef __cplusplus
}
#endif
