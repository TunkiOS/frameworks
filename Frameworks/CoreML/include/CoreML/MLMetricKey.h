#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLMetricKey : MLKey
@property (readonly, nonatomic, class) MLMetricKey * _Nonnull lossValue;
@property (readonly, nonatomic, class) MLMetricKey * _Nonnull epochIndex;
@property (readonly, nonatomic, class) MLMetricKey * _Nonnull miniBatchIndex;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
