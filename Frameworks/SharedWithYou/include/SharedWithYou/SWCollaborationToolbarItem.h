#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <SharedWithYouCore/SWDefines.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.3)) API_UNAVAILABLE(tvos, ios, visionos)
@interface SWCollaborationToolbarItem : NSToolbarItem
@property (assign, nonatomic) NSInteger activeParticipantCount;
@property (assign, nonatomic) BOOL showsParticipantCount;
@property (assign, nonatomic) NSInteger pendingAccessRequestsCount;
@property (assign, nonatomic) BOOL showManageButton;
@property (copy, nonatomic) NSString * _Nonnull manageButtonTitle;
@property (nonatomic, strong, nullable) NSView *detailViewListContent;
- (nonnull instancetype)initWithItemProvider:(nonnull NSItemProvider *)itemProvider;
- (void)dismissPopoverAnimated:(BOOL)animated completion:(void (^ _Nullable)(void))completion;
@end

#ifdef __cplusplus
}
#endif
