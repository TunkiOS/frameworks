#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYouCore/SWAction.h>

@class SWCollaborationCoordinator;
@class SWStartCollaborationAction;
@class SWUpdateCollaborationParticipantsAction;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol SWCollaborationActionHandler <NSObject>
- (void)collaborationCoordinator:(nonnull SWCollaborationCoordinator *)coordinator handleStartCollaborationAction:(nonnull SWStartCollaborationAction *)action;
- (void)collaborationCoordinator:(nonnull SWCollaborationCoordinator *)coordinator handleUpdateCollaborationParticipantsAction:(nonnull SWUpdateCollaborationParticipantsAction *)action;
@end

#ifdef __cplusplus
}
#endif
