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

enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogStore.Scope"))) OSLogStoreScope : NSInteger {
    OSLogStoreSystem API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos) = 0,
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

API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogStore : NSObject
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", macos(10.15, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);
- (nullable OSLogEnumerator *)entriesEnumeratorWithOptions:(OSLogEnumeratorOptions)options position:(nullable OSLogPosition *)position predicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_private));
- (nonnull OSLogPosition *)positionWithDate:(nonnull NSDate *)date API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("position(date:)")));
- (nonnull OSLogPosition *)positionWithTimeIntervalSinceEnd:(NSTimeInterval)seconds API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("position(timeIntervalSinceEnd:)")));
- (nonnull OSLogPosition *)positionWithTimeIntervalSinceLatestBoot:(NSTimeInterval)seconds API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("position(timeIntervalSinceLatestBoot:)")));
@end

@interface OSLogStore (Stores)
+ (nullable instancetype)localStoreAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((swift_name("local()")));
+ (nullable instancetype)storeWithScope:(OSLogStoreScope)scope error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
+ (nullable instancetype)storeWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0));
- (nullable OSLogEnumerator *)entriesEnumeratorAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
@end

#else
int (nullable);
int (nullable);
int (id);
int (nullable);
int (nullable);
int (OSLogPosition);
int (OSLogPosition);
int (OSLogPosition);
#endif

#ifdef __cplusplus
}
#endif
