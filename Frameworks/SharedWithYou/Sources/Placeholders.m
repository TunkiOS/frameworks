// Placeholder bodies for what SharedWithYou declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SharedWithYou/SharedWithYou.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"SharedWithYouCore\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SharedWithYou: %s is not implemented\n", name);
    abort();
}


@implementation SWAttributionView
- (SWHighlight *)highlight { Stop(__func__); }
- (void)setHighlight:(SWHighlight *)value { Stop(__func__); }
- (SWAttributionViewDisplayContext)displayContext { Stop(__func__); }
- (void)setDisplayContext:(SWAttributionViewDisplayContext)value { Stop(__func__); }
- (SWAttributionViewHorizontalAlignment)horizontalAlignment { Stop(__func__); }
- (void)setHorizontalAlignment:(SWAttributionViewHorizontalAlignment)value { Stop(__func__); }
- (SWAttributionViewBackgroundStyle)backgroundStyle { Stop(__func__); }
- (void)setBackgroundStyle:(SWAttributionViewBackgroundStyle)value { Stop(__func__); }
- (CGFloat)preferredMaxLayoutWidth { Stop(__func__); }
- (void)setPreferredMaxLayoutWidth:(CGFloat)value { Stop(__func__); }
- (NSMenu *)highlightMenu { Stop(__func__); }
- (NSString *)menuTitleForHideAction { Stop(__func__); }
- (void)setMenuTitleForHideAction:(NSString *)value { Stop(__func__); }
- (NSMenuItem *)supplementalMenu { Stop(__func__); }
- (void)setSupplementalMenu:(NSMenuItem *)value { Stop(__func__); }
@end

@implementation SWCollaborationHighlight
- (NSString *)collaborationIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
@end

@implementation SWCollaborationToolbarItem
- (NSInteger)activeParticipantCount { Stop(__func__); }
- (void)setActiveParticipantCount:(NSInteger)value { Stop(__func__); }
- (BOOL)showsParticipantCount { Stop(__func__); }
- (void)setShowsParticipantCount:(BOOL)value { Stop(__func__); }
- (NSInteger)pendingAccessRequestsCount { Stop(__func__); }
- (void)setPendingAccessRequestsCount:(NSInteger)value { Stop(__func__); }
- (BOOL)showManageButton { Stop(__func__); }
- (void)setShowManageButton:(BOOL)value { Stop(__func__); }
- (NSString *)manageButtonTitle { Stop(__func__); }
- (void)setManageButtonTitle:(NSString *)value { Stop(__func__); }
- (NSView *)detailViewListContent { Stop(__func__); }
- (void)setDetailViewListContent:(NSView *)value { Stop(__func__); }
- (nonnull instancetype)initWithItemProvider:(nonnull NSItemProvider *)itemProvider { Stop(__func__); }
- (void)dismissPopoverAnimated:(BOOL)animated completion:(void (^ _Nullable)(void))completion { Stop(__func__); }
@end

@implementation SWCollaborationView
- (id<NSCloudSharingServiceDelegate>)cloudSharingDelegate { Stop(__func__); }
- (void)setCloudSharingDelegate:(id<NSCloudSharingServiceDelegate>)value { Stop(__func__); }
- (void)setContentView:(nonnull NSView *)detailViewListContentView { Stop(__func__); }
- (nonnull instancetype)initWithItemProvider:(nonnull NSItemProvider *)itemProvider { Stop(__func__); }
- (NSUInteger)activeParticipantCount { Stop(__func__); }
- (void)setActiveParticipantCount:(NSUInteger)value { Stop(__func__); }
- (BOOL)showsParticipantCount { Stop(__func__); }
- (void)setShowsParticipantCount:(BOOL)value { Stop(__func__); }
- (NSUInteger)pendingAccessRequestsCount { Stop(__func__); }
- (void)setPendingAccessRequestsCount:(NSUInteger)value { Stop(__func__); }
- (id<SWCollaborationViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SWCollaborationViewDelegate>)value { Stop(__func__); }
- (NSString *)headerTitle { Stop(__func__); }
- (void)setHeaderTitle:(NSString *)value { Stop(__func__); }
- (NSString *)headerSubtitle { Stop(__func__); }
- (void)setHeaderSubtitle:(NSString *)value { Stop(__func__); }
- (NSImage *)headerImage { Stop(__func__); }
- (void)setHeaderImage:(NSImage *)value { Stop(__func__); }
- (NSMenuItem *)menuFormRepresentation { Stop(__func__); }
- (id<NSCloudSharingServiceDelegate>)cloudSharingServiceDelegate { Stop(__func__); }
- (void)setCloudSharingServiceDelegate:(id<NSCloudSharingServiceDelegate>)value { Stop(__func__); }
- (void)dismissPopover:(nullable void (^)(void))completion { Stop(__func__); }
- (NSString *)manageButtonTitle { Stop(__func__); }
- (void)setManageButtonTitle:(NSString *)value { Stop(__func__); }
- (void)setShowManageButton:(BOOL)showManageButton { Stop(__func__); }
@end

@implementation SWHighlight
- (id<NSSecureCoding,NSCopying>)identifier { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SWHighlightCenter
- (id<SWHighlightCenterDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SWHighlightCenterDelegate>)value { Stop(__func__); }
- (NSArray<SWHighlight *> *)highlights { Stop(__func__); }
+ (NSString *)highlightCollectionTitle { Stop(__func__); }
+ (BOOL)isSystemCollaborationSupportAvailable { Stop(__func__); }
- (void)getHighlightForURL:(nonnull NSURL *)URL completionHandler:(nonnull void (^)(SWHighlight * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (SWCollaborationHighlight * _Nullable)collaborationHighlightForIdentifier:(nonnull SWCollaborationIdentifier)collaborationIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)getCollaborationHighlightForURL:(nonnull NSURL *)URL completionHandler:(nonnull void (^)(SWCollaborationHighlight * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)postNoticeForHighlightEvent:(nonnull id<SWHighlightEvent>)event { Stop(__func__); }
- (void)clearNoticesForHighlight:(nonnull SWCollaborationHighlight *)highlight { Stop(__func__); }
- (void)getSignedIdentityProofForCollaborationHighlight:(nonnull SWCollaborationHighlight *)collaborationHighlight usingData:(nonnull NSData *)data completionHandler:(nonnull void (^)(SWSignedPersonIdentityProof * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SWHighlightChangeEvent
- (SWHighlightChangeEventTrigger)changeEventTrigger { Stop(__func__); }
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight trigger:(SWHighlightChangeEventTrigger)trigger { Stop(__func__); }
- (NSURL *)highlightURL { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SWHighlightMembershipEvent
- (SWHighlightMembershipEventTrigger)membershipEventTrigger { Stop(__func__); }
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight trigger:(SWHighlightMembershipEventTrigger)trigger { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSURL *)highlightURL { Stop(__func__); }
@end

@implementation SWHighlightMentionEvent
- (NSString *)mentionedPersonHandle { Stop(__func__); }
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight mentionedPersonCloudKitShareHandle:(nonnull NSString *)handle { Stop(__func__); }
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight mentionedPersonIdentity:(nonnull SWPersonIdentity *)identity { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSURL *)highlightURL { Stop(__func__); }
@end

@implementation SWHighlightPersistenceEvent
- (SWHighlightPersistenceEventTrigger)persistenceEventTrigger { Stop(__func__); }
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight trigger:(SWHighlightPersistenceEventTrigger)trigger { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSURL *)highlightURL { Stop(__func__); }
@end

@implementation SWRemoveParticipantAlert
+ (void)showAlertWithParticipant:(nonnull SWPerson *)participant highlight:(nonnull SWCollaborationHighlight *)highlight inWindow:(nullable NSWindow *)window { Stop(__func__); }
@end

@implementation NSPasteboardItem (SharedWithYouPlaceholders)
- (SWCollaborationMetadata *)collaborationMetadata { Stop(__func__); }
- (void)setCollaborationMetadata:(SWCollaborationMetadata *)value { Stop(__func__); }
@end
