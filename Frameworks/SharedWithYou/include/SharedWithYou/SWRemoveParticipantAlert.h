#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>
#import <SharedWithYouCore/SWDefines.h>

@class SWCollaborationHighlight;
@class SWPerson;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0)) __attribute__((visibility("default")))
@interface SWRemoveParticipantAlert : NSObject
+ (void)showAlertWithParticipant:(nonnull SWPerson *)participant highlight:(nonnull SWCollaborationHighlight *)highlight inWindow:(nullable NSWindow *)window;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
