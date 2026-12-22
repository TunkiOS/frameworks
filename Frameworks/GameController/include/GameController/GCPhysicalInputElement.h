#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A part of a device.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCPhysicalInputElement <NSObject>
/// All names that it can be found by.
@property (readonly, copy) NSSet<NSString *> * _Nonnull aliases;
/// Its name for people.
@property (readonly, copy, nullable) NSString *localizedName;
/// The symbol for it.
@property (readonly, copy, nullable) NSString *sfSymbolsName;
@end

/// Parts of a device, by their names.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_private))
@interface GCPhysicalInputElementCollection<Key : NSString *, __covariant Element : id<GCPhysicalInputElement>> : NSObject <NSFastEnumeration>
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// How many there are.
@property (readonly) NSUInteger count;
/// The part with a name, or nil.
- (Element _Nullable)elementForAlias:(nonnull Key)alias;
/// The part with a name, or nil.
- (Element _Nullable)objectForKeyedSubscript:(nonnull Key)key;
/// Goes through all parts.
- (nonnull NSEnumerator<Element> *)elementEnumerator;
@end

#ifdef __cplusplus
}
#endif
