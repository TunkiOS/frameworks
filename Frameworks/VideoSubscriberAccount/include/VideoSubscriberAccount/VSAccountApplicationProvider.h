#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.2), tvos(14.2)) API_UNAVAILABLE(macCatalyst)
@interface VSAccountApplicationProvider : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithLocalizedDisplayName:(nonnull NSString *)localizedDisplayName identifier:(nonnull NSString *)identifier;
@property (readonly, nonatomic) NSString * _Nonnull localizedDisplayName;
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
