#pragma once
#include <os/availability.h>
#import <Intents/INObjectSection.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INObjectCollection<ObjectType> : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSArray<INObjectSection<ObjectType> *> * _Nonnull sections;
@property (readonly, copy, nonatomic) NSArray<ObjectType> * _Nonnull allItems;
@property (nonatomic) BOOL usesIndexedCollation;
- (nonnull instancetype)initWithSections:(nonnull NSArray<INObjectSection<ObjectType> *> *)sections __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithItems:(nonnull NSArray<ObjectType> *)items;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
