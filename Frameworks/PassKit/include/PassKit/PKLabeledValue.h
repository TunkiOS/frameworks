#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.1))
@interface PKLabeledValue : NSObject
- (nonnull instancetype)initWithLabel:(nonnull NSString *)label value:(nonnull NSString *)value __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
@property (readonly, copy, nonatomic) NSString * _Nonnull value;
@end

#ifdef __cplusplus
}
#endif
