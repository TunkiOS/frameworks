#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCommissioningDelegate.h>
#import <Matter/MTRCommissioningParameters.h>
#import <Matter/MTRDeviceController.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.2), macos(26.2), watchos(26.2), tvos(26.2))
@interface MTRCommissioningOperation : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithParameters:(nonnull MTRCommissioningParameters *)parameters setupPayload:(nonnull NSString *)payload delegate:(nonnull id<MTRCommissioningDelegate>)delegate queue:(nonnull dispatch_queue_t)queue;
- (void)startWithController:(nonnull MTRDeviceController *)controller;
- (BOOL)stop;
@property (readonly, nonatomic, strong, nullable) MTRSetupPayload *matchedPayload;
@end

#ifdef __cplusplus
}
#endif
