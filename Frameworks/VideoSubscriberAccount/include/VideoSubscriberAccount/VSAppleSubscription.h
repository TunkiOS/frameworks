#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), tvos(17.4), macos(14.4), visionos(1.1)) API_UNAVAILABLE(watchos, macCatalyst) __attribute__((swift_private))
@interface VSAppleSubscription : NSObject
@property (nonatomic, strong) NSString * _Nonnull customerID;
@property (nonatomic, strong) NSArray<NSString *> * _Nonnull productCodes;
- (nonnull instancetype)initWithCustomerID:(nonnull NSString *)customerID productCodes:(nonnull NSArray<NSString *> *)productCodes;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
