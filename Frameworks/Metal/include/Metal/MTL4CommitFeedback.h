#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTL4CommitFeedback;
/// A block to call: commit feedback.
typedef void (NS_SWIFT_SENDABLE ^MTL4CommitFeedbackHandler)(id<MTL4CommitFeedback> _Nonnull) API_AVAILABLE(macos(26.0), ios(26.0));

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: commit feedback.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommitFeedback <NSObject>
/// What went wrong, or nil.
@property (readonly, nonatomic, nullable) NSError *error;
/// When the GPU started, in seconds.
@property (readonly, nonatomic) CFTimeInterval GPUStartTime;
/// When the GPU was done, in seconds.
@property (readonly, nonatomic) CFTimeInterval GPUEndTime;
@end

#ifdef __cplusplus
}
#endif
