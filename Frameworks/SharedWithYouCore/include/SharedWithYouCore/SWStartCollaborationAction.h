#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <SharedWithYouCore/SWAction.h>
#import <SharedWithYouCore/SWCollaborationMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWStartCollaborationAction : SWAction <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) SWCollaborationMetadata * _Nonnull collaborationMetadata;
- (void)fulfillUsingURL:(nonnull NSURL *)url collaborationIdentifier:(nonnull SWCollaborationIdentifier)collaborationIdentifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
