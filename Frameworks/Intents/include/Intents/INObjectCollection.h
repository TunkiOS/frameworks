#pragma once
#include <os/availability.h>
#import <Intents/INObjectSection.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Values to choose from.
API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INObjectCollection<ObjectType> : NSObject <NSCopying, NSSecureCoding>
/// The sections.
@property (readonly, copy, nonatomic) NSArray<INObjectSection<ObjectType> *> * _Nonnull sections;
/// The all items.
@property (readonly, copy, nonatomic) NSArray<ObjectType> * _Nonnull allItems;
/// Whether to sort them under letters.
@property (nonatomic) BOOL usesIndexedCollation;
/// Makes one with its sections.
- (nonnull instancetype)initWithSections:(nonnull NSArray<INObjectSection<ObjectType> *> *)sections __attribute__((objc_designated_initializer));
/// Makes one with its items.
- (nonnull instancetype)initWithItems:(nonnull NSArray<ObjectType> *)items;
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
