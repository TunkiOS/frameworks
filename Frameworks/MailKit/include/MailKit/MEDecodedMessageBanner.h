#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEDecodedMessageBanner : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic, strong) NSString * _Nonnull title;
@property (readonly, nonatomic, strong) NSString * _Nonnull primaryActionTitle;
@property (readonly, getter=isDismissable, nonatomic) BOOL dismissable;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title primaryActionTitle:(nonnull NSString *)primaryActionTitle dismissable:(BOOL)dismissable;
@end

#ifdef __cplusplus
}
#endif
