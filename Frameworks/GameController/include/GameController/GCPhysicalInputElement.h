#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCPhysicalInputElement <NSObject>
@property (readonly, copy) NSSet<NSString *> * _Nonnull aliases;
@property (readonly, copy, nullable) NSString *localizedName;
@property (readonly, copy, nullable) NSString *sfSymbolsName;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_private))
@interface GCPhysicalInputElementCollection<Key : NSString *, __covariant Element : id<GCPhysicalInputElement>> : NSObject <NSFastEnumeration>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) NSUInteger count;
- (Element _Nullable)elementForAlias:(nonnull Key)alias;
- (Element _Nullable)objectForKeyedSubscript:(nonnull Key)key;
- (nonnull NSEnumerator<Element> *)elementEnumerator;
@end

#ifdef __cplusplus
}
#endif
