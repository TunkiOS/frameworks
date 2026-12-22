#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILClassificationActions.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILClassificationResponse : NSObject <NSSecureCoding>
@property (readonly, assign, nonatomic) ILClassificationAction action;
@property (readwrite, copy, nonatomic, nullable) NSString *userString API_AVAILABLE(ios(12.1));
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,id> *userInfo;
- (nonnull instancetype)initWithClassificationAction:(ILClassificationAction)action __attribute__((swift_name("init(action:)"))) __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
