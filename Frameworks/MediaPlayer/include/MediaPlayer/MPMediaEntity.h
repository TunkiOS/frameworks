#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPMediaLibrary;
/// A number that something in the library keeps.
typedef uint64_t MPMediaEntityPersistentID;
@class MPMediaEntity;

#ifdef __cplusplus
extern "C" {
#endif

/// Stands for that number in queries.
__attribute__((visibility("default"))) extern NSString *const MPMediaEntityPropertyPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), macos(10.12.2)) API_UNAVAILABLE(watchos);

/// Something in the library.
API_AVAILABLE(ios(4.2), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMediaEntity : NSObject <NSSecureCoding>
/// Whether a property can be used in a query.
+ (BOOL)canFilterByProperty:(nonnull NSString *)property;
/// Calls a block for several properties, which is faster than asking for each.
- (void)enumerateValuesForProperties:(nonnull NSSet<NSString *> *)properties usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, id _Nonnull __strong, BOOL * _Nonnull))block API_AVAILABLE(ios(4.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos);
/// The value of a property, for subscripts.
- (nullable id)objectForKeyedSubscript:(nonnull id)key API_AVAILABLE(ios(8.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos);
/// The value of a property.
- (nullable id)valueForProperty:(nonnull NSString *)property;
/// Its number, which it keeps.
@property (readonly, nonatomic) MPMediaEntityPersistentID persistentID API_AVAILABLE(ios(7.0), tvos(14.0)) API_UNAVAILABLE(macos, watchos);
@end

#ifdef __cplusplus
}
#endif
