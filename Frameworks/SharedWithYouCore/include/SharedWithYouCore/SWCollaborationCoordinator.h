#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWCollaborationActionHandler.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYouCore/SWAction.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationCoordinator : NSObject
@property (readonly, nonatomic, strong, class) SWCollaborationCoordinator * _Nonnull sharedCoordinator;
@property (readwrite, nonatomic, weak) id<SWCollaborationActionHandler> _Nullable actionHandler;
@end

#ifdef __cplusplus
}
#endif
