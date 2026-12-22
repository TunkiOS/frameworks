#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <SharedWithYouCore/SWDefines.h>
#import <AppKit/AppKit.h>

@class SWCollaborationView;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol SWCollaborationViewDelegate <NSObject>
@optional
- (BOOL)collaborationViewShouldPresentPopover:(nonnull SWCollaborationView *)collaborationView;
- (void)collaborationViewWillPresentPopover:(nonnull SWCollaborationView *)collaborationView;
- (void)collaborationViewDidDismissPopover:(nonnull SWCollaborationView *)collaborationView;
@end

API_AVAILABLE(macos(13.0))
@interface SWCollaborationView : NSView
@property (weak, nullable) id<NSCloudSharingServiceDelegate> cloudSharingDelegate;
- (void)setContentView:(nonnull NSView *)detailViewListContentView;
- (nonnull instancetype)initWithItemProvider:(nonnull NSItemProvider *)itemProvider;
@property (assign, nonatomic) NSUInteger activeParticipantCount;
@property (assign, nonatomic) BOOL showsParticipantCount API_AVAILABLE(ios(27.2), macos(27.2), visionos(27.2));
@property (assign, nonatomic) NSUInteger pendingAccessRequestsCount API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (nonatomic, weak) id<SWCollaborationViewDelegate> _Nullable delegate;
@property (copy, nonatomic) NSString * _Nonnull headerTitle;
@property (copy, nonatomic) NSString * _Nonnull headerSubtitle;
@property (nonatomic, strong) NSImage * _Nonnull headerImage;
@property (readonly) NSMenuItem *menuFormRepresentation API_AVAILABLE(macos(13.1));
@property (nonatomic, weak) id<NSCloudSharingServiceDelegate> _Nullable cloudSharingServiceDelegate;
- (void)dismissPopover:(nullable void (^)(void))completion;
@property (copy, nonatomic) NSString * _Nonnull manageButtonTitle;
- (void)setShowManageButton:(BOOL)showManageButton;
@end

#ifdef __cplusplus
}
#endif
