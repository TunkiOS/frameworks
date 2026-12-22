#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INObjectSection<ObjectType> : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic) NSArray<ObjectType> * _Nonnull items;
- (nonnull instancetype)initWithTitle:(nullable NSString *)title items:(nonnull NSArray<ObjectType> *)items __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
