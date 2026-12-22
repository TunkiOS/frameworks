#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTL4CommitFeedback;
typedef void (^MTL4CommitFeedbackHandler)(id<MTL4CommitFeedback> _Nonnull) API_AVAILABLE(macos(26.0), ios(26.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommitFeedback <NSObject>
@property (readonly, nonatomic, nullable) NSError *error;
@property (readonly, nonatomic) CFTimeInterval GPUStartTime;
@property (readonly, nonatomic) CFTimeInterval GPUEndTime;
@end

#ifdef __cplusplus
}
#endif
