#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYou/SWHighlight.h>
#import <SharedWithYou/SWHighlightEvent.h>
#import <SharedWithYouCore/SWCollaborationMetadata.h>

@class SWCollaborationHighlight;
@class SWHighlight;
@class SWHighlightCenter;
@class SWSignedPersonIdentityProof;

@protocol SWHighlightCenterDelegate <NSObject>
- (void)highlightCenterHighlightsDidChange:(nonnull SWHighlightCenter *)highlightCenter;
@end

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) __attribute__((visibility("default")))
@interface SWHighlightCenter : NSObject
@property (readwrite, nonatomic, weak, nullable) id<SWHighlightCenterDelegate> delegate;
@property (readonly, copy, nonatomic) NSArray<SWHighlight *> * _Nonnull highlights;
@property (readonly, nonatomic, class) NSString * _Nonnull highlightCollectionTitle;
@property (readonly, getter=isSystemCollaborationSupportAvailable, nonatomic, class) BOOL systemCollaborationSupportAvailable;
- (void)getHighlightForURL:(nonnull NSURL *)URL completionHandler:(nonnull void (^)(SWHighlight * _Nullable __strong, NSError * _Nullable))completionHandler;
- (SWCollaborationHighlight * _Nullable)collaborationHighlightForIdentifier:(nonnull SWCollaborationIdentifier)collaborationIdentifier error:(NSError * _Nullable * _Nullable)error;
- (void)getCollaborationHighlightForURL:(nonnull NSURL *)URL completionHandler:(nonnull void (^)(SWCollaborationHighlight * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(16.0), macos(13.0));
- (void)postNoticeForHighlightEvent:(nonnull id<SWHighlightEvent>)event API_AVAILABLE(ios(16.0), macos(13.0));
- (void)clearNoticesForHighlight:(nonnull SWCollaborationHighlight *)highlight API_AVAILABLE(ios(16.1), macos(13.0));
- (void)getSignedIdentityProofForCollaborationHighlight:(nonnull SWCollaborationHighlight *)collaborationHighlight usingData:(nonnull NSData *)data completionHandler:(nonnull void (^)(SWSignedPersonIdentityProof * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("signedIdentityProof(for:using:)"))) API_AVAILABLE(ios(16.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
