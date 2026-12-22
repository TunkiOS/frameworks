#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWAction.h>
#import <SharedWithYouCore/SWCollaborationMetadata.h>
#import <SharedWithYouCore/SWPersonIdentity.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWUpdateCollaborationParticipantsAction : SWAction <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) SWCollaborationMetadata * _Nonnull collaborationMetadata;
@property (readonly, nonatomic) NSArray<SWPersonIdentity *> * _Nonnull addedIdentities;
@property (readonly, nonatomic) NSArray<SWPersonIdentity *> * _Nonnull removedIdentities;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
