// Placeholder bodies for what SharedWithYouCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SharedWithYouCore/SharedWithYouCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SharedWithYouCore: %s is not implemented\n", name);
    abort();
}


@implementation SWAction
- (NSUUID *)uuid { Stop(__func__); }
- (BOOL)isComplete { Stop(__func__); }
- (void)fulfill { Stop(__func__); }
- (void)fail { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SWCollaborationCoordinator
+ (SWCollaborationCoordinator *)sharedCoordinator { Stop(__func__); }
- (id<SWCollaborationActionHandler>)actionHandler { Stop(__func__); }
- (void)setActionHandler:(id<SWCollaborationActionHandler>)value { Stop(__func__); }
@end

@implementation SWCollaborationMetadata
- (SWCollaborationIdentifier)collaborationIdentifier { Stop(__func__); }
- (SWLocalCollaborationIdentifier)localIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (SWCollaborationShareOptions *)defaultShareOptions { Stop(__func__); }
- (void)setDefaultShareOptions:(SWCollaborationShareOptions *)value { Stop(__func__); }
- (SWCollaborationShareOptions *)userSelectedShareOptions { Stop(__func__); }
- (void)setUserSelectedShareOptions:(SWCollaborationShareOptions *)value { Stop(__func__); }
- (NSString *)initiatorHandle { Stop(__func__); }
- (void)setInitiatorHandle:(NSString *)value { Stop(__func__); }
- (NSPersonNameComponents *)initiatorNameComponents { Stop(__func__); }
- (void)setInitiatorNameComponents:(NSPersonNameComponents *)value { Stop(__func__); }
- (nonnull instancetype)initWithLocalIdentifier:(nonnull SWLocalCollaborationIdentifier)localIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithCollaborationIdentifier:(nonnull SWCollaborationIdentifier)collaborationIdentifier { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SWCollaborationOption
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (BOOL)isSelected { Stop(__func__); }
- (void)setSelected:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)requiredOptionsIdentifiers { Stop(__func__); }
- (void)setRequiredOptionsIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title identifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (nonnull SWCollaborationOption *)optionWithTitle:(nonnull NSString *)title identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SWCollaborationOptionsGroup
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)footer { Stop(__func__); }
- (void)setFooter:(NSString *)value { Stop(__func__); }
- (NSArray<SWCollaborationOption *> *)options { Stop(__func__); }
- (void)setOptions:(NSArray<SWCollaborationOption *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier options:(nonnull NSArray<SWCollaborationOption *> *)options { Stop(__func__); }
+ (nonnull SWCollaborationOptionsGroup *)optionsGroupWithIdentifier:(nonnull NSString *)identifier options:(nonnull NSArray<SWCollaborationOption *> *)options { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SWCollaborationOptionsPickerGroup
- (NSString *)selectedOptionIdentifier { Stop(__func__); }
- (void)setSelectedOptionIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation SWCollaborationShareOptions
- (NSArray<SWCollaborationOptionsGroup *> *)optionsGroups { Stop(__func__); }
- (void)setOptionsGroups:(NSArray<SWCollaborationOptionsGroup *> *)value { Stop(__func__); }
- (NSString *)summary { Stop(__func__); }
- (void)setSummary:(NSString *)value { Stop(__func__); }
- (nonnull instancetype)initWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups summary:(nonnull NSString *)summary { Stop(__func__); }
- (nonnull instancetype)initWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups { Stop(__func__); }
+ (nonnull SWCollaborationShareOptions *)shareOptionsWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups summary:(nonnull NSString *)summary { Stop(__func__); }
+ (nonnull SWCollaborationShareOptions *)shareOptionsWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SWPerson
- (nonnull instancetype)initWithHandle:(nullable NSString *)handle identity:(nullable SWPersonIdentity *)identity displayName:(nonnull NSString *)displayName thumbnailImageData:(nullable NSData *)thumbnailImageData { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SWPersonIdentity
- (NSData *)rootHash { Stop(__func__); }
- (nonnull instancetype)initWithRootHash:(nonnull NSData *)rootHash { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SWPersonIdentityProof
- (NSArray<NSData *> *)inclusionHashes { Stop(__func__); }
- (NSData *)publicKey { Stop(__func__); }
- (NSUInteger)publicKeyIndex { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SWSignedPersonIdentityProof
- (nonnull instancetype)initWithPersonIdentityProof:(nonnull SWPersonIdentityProof *)personIdentityProof signatureData:(nonnull NSData *)data { Stop(__func__); }
- (NSData *)signatureData { Stop(__func__); }
@end

@implementation SWStartCollaborationAction
- (SWCollaborationMetadata *)collaborationMetadata { Stop(__func__); }
- (void)fulfillUsingURL:(nonnull NSURL *)url collaborationIdentifier:(nonnull SWCollaborationIdentifier)collaborationIdentifier { Stop(__func__); }
@end

@implementation SWUpdateCollaborationParticipantsAction
- (SWCollaborationMetadata *)collaborationMetadata { Stop(__func__); }
- (NSArray<SWPersonIdentity *> *)addedIdentities { Stop(__func__); }
- (NSArray<SWPersonIdentity *> *)removedIdentities { Stop(__func__); }
@end
