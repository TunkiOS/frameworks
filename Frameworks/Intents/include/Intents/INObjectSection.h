#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Values that belong together.
API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INObjectSection<ObjectType> : NSObject <NSCopying, NSSecureCoding>
/// Its title.
@property (readonly, copy, nonatomic, nullable) NSString *title;
/// The items.
@property (readonly, copy, nonatomic) NSArray<ObjectType> * _Nonnull items;
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nullable NSString *)title items:(nonnull NSArray<ObjectType> *)items __attribute__((objc_designated_initializer));
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
