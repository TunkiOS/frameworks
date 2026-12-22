#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern double SharedWithYouCoreVersionNumber;
extern const unsigned char SharedWithYouCoreVersionString[];

#ifdef __cplusplus
}
#endif

#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYouCore/SWAction.h>
#import <SharedWithYouCore/SWCollaborationActionHandler.h>
#import <SharedWithYouCore/SWCollaborationCoordinator.h>
#import <SharedWithYouCore/SWCollaborationOption.h>
#import <SharedWithYouCore/SWCollaborationOptionsGroup.h>
#import <SharedWithYouCore/SWCollaborationOptionsPickerGroup.h>
#import <SharedWithYouCore/SWCollaborationShareOptions.h>
#import <SharedWithYouCore/SWCollaborationMetadata.h>
#import <SharedWithYouCore/SWPerson.h>
#import <SharedWithYouCore/SWPersonIdentity.h>
#import <SharedWithYouCore/SWPersonIdentityProof.h>
#import <SharedWithYouCore/SWStartCollaborationAction.h>
#import <SharedWithYouCore/SWUpdateCollaborationParticipantsAction.h>
