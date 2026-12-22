// Placeholder bodies for what AutomaticAssessmentConfiguration declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AutomaticAssessmentConfiguration/AutomaticAssessmentConfiguration.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AutomaticAssessmentConfiguration: %s is not implemented\n", name);
    abort();
}


@implementation AEAssessmentApplication
- (NSString *)bundleIdentifier { Stop(__func__); }
- (NSString *)teamIdentifier { Stop(__func__); }
- (BOOL)requiresSignatureValidation { Stop(__func__); }
- (void)setRequiresSignatureValidation:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier teamIdentifier:(nullable NSString *)teamIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AEAssessmentBinaryExecutable
- (NSURL *)binaryExecutableURL { Stop(__func__); }
- (NSString *)teamIdentifier { Stop(__func__); }
- (BOOL)requiresSignatureValidation { Stop(__func__); }
- (void)setRequiresSignatureValidation:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithBinaryExecutableURL:(nonnull NSURL *)binaryExecutableURL { Stop(__func__); }
- (nonnull instancetype)initWithBinaryExecutableURL:(nonnull NSURL *)binaryExecutableURL teamIdentifier:(nullable NSString *)teamIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AEAssessmentBinaryExecutableConfiguration
- (BOOL)allowsNetworkAccess { Stop(__func__); }
- (void)setAllowsNetworkAccess:(BOOL)value { Stop(__func__); }
- (BOOL)isRequired { Stop(__func__); }
- (void)setRequired:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AEAssessmentConfiguration
- (AEAutocorrectMode)autocorrectMode { Stop(__func__); }
- (void)setAutocorrectMode:(AEAutocorrectMode)value { Stop(__func__); }
- (BOOL)allowsSpellCheck { Stop(__func__); }
- (void)setAllowsSpellCheck:(BOOL)value { Stop(__func__); }
- (BOOL)allowsPredictiveKeyboard { Stop(__func__); }
- (void)setAllowsPredictiveKeyboard:(BOOL)value { Stop(__func__); }
- (BOOL)allowsKeyboardShortcuts { Stop(__func__); }
- (void)setAllowsKeyboardShortcuts:(BOOL)value { Stop(__func__); }
- (BOOL)allowsDictation { Stop(__func__); }
- (void)setAllowsDictation:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityAlternativeInputMethods { Stop(__func__); }
- (void)setAllowsAccessibilityAlternativeInputMethods:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityBackgroundSounds { Stop(__func__); }
- (void)setAllowsAccessibilityBackgroundSounds:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityFullKeyboardAccess { Stop(__func__); }
- (void)setAllowsAccessibilityFullKeyboardAccess:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityHoverText { Stop(__func__); }
- (void)setAllowsAccessibilityHoverText:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityKeyboard { Stop(__func__); }
- (void)setAllowsAccessibilityKeyboard:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityLiveCaptions { Stop(__func__); }
- (void)setAllowsAccessibilityLiveCaptions:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityLiveSpeech { Stop(__func__); }
- (void)setAllowsAccessibilityLiveSpeech:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityReader { Stop(__func__); }
- (void)setAllowsAccessibilityReader:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilitySpokenContent { Stop(__func__); }
- (void)setAllowsAccessibilitySpokenContent:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilitySwitchControl { Stop(__func__); }
- (void)setAllowsAccessibilitySwitchControl:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityVoiceControl { Stop(__func__); }
- (void)setAllowsAccessibilityVoiceControl:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityVoiceOver { Stop(__func__); }
- (void)setAllowsAccessibilityVoiceOver:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAccessibilityZoom { Stop(__func__); }
- (void)setAllowsAccessibilityZoom:(BOOL)value { Stop(__func__); }
- (BOOL)allowsScreenshots { Stop(__func__); }
- (void)setAllowsScreenshots:(BOOL)value { Stop(__func__); }
- (BOOL)allowsEmojiKeyboard { Stop(__func__); }
- (void)setAllowsEmojiKeyboard:(BOOL)value { Stop(__func__); }
- (BOOL)allowsUserScriptExecution { Stop(__func__); }
- (void)setAllowsUserScriptExecution:(BOOL)value { Stop(__func__); }
- (BOOL)allowsAutoFill { Stop(__func__); }
- (void)setAllowsAutoFill:(BOOL)value { Stop(__func__); }
- (BOOL)allowsStructuralInput { Stop(__func__); }
- (void)setAllowsStructuralInput:(BOOL)value { Stop(__func__); }
- (BOOL)allowsForceQuitKeyboardShortcuts { Stop(__func__); }
- (void)setAllowsForceQuitKeyboardShortcuts:(BOOL)value { Stop(__func__); }
- (NSSet<NSURL *> *)allowedDirectoriesAndFiles { Stop(__func__); }
- (void)setAllowedDirectoriesAndFiles:(NSSet<NSURL *> *)value { Stop(__func__); }
- (BOOL)allowsDock { Stop(__func__); }
- (void)setAllowsDock:(BOOL)value { Stop(__func__); }
- (BOOL)allowsMenuBar { Stop(__func__); }
- (void)setAllowsMenuBar:(BOOL)value { Stop(__func__); }
- (NSSet<AEAppleMenuItem> *)allowedAppleMenuItems { Stop(__func__); }
- (void)setAllowedAppleMenuItems:(NSSet<AEAppleMenuItem> *)value { Stop(__func__); }
- (NSSet<AEMenuBarItem> *)allowedMenuBarItems { Stop(__func__); }
- (void)setAllowedMenuBarItems:(NSSet<AEMenuBarItem> *)value { Stop(__func__); }
- (BOOL)allowsOnlyParticipantsToRun { Stop(__func__); }
- (void)setAllowsOnlyParticipantsToRun:(BOOL)value { Stop(__func__); }
- (BOOL)allowsLockdownMode { Stop(__func__); }
- (void)setAllowsLockdownMode:(BOOL)value { Stop(__func__); }
- (BOOL)allowsPrivateRelay { Stop(__func__); }
- (void)setAllowsPrivateRelay:(BOOL)value { Stop(__func__); }
- (BOOL)allowsVirtualMachine { Stop(__func__); }
- (void)setAllowsVirtualMachine:(BOOL)value { Stop(__func__); }
- (BOOL)requiresManagedDevice { Stop(__func__); }
- (void)setRequiresManagedDevice:(BOOL)value { Stop(__func__); }
- (BOOL)requiresReleaseOS { Stop(__func__); }
- (void)setRequiresReleaseOS:(BOOL)value { Stop(__func__); }
- (BOOL)requiresSIP { Stop(__func__); }
- (void)setRequiresSIP:(BOOL)value { Stop(__func__); }
- (BOOL)requiresSingleUser { Stop(__func__); }
- (void)setRequiresSingleUser:(BOOL)value { Stop(__func__); }
- (AEUserAccountType)requiresUserAccountType { Stop(__func__); }
- (void)setRequiresUserAccountType:(AEUserAccountType)value { Stop(__func__); }
- (AEAssessmentParticipantConfiguration *)mainParticipantConfiguration { Stop(__func__); }
- (NSDictionary<AEAssessmentApplication *,AEAssessmentParticipantConfiguration *> *)configurationsByApplication { Stop(__func__); }
- (void)setConfiguration:(nonnull AEAssessmentParticipantConfiguration *)configuration forApplication:(nonnull AEAssessmentApplication *)application { Stop(__func__); }
- (void)removeApplication:(nonnull AEAssessmentApplication *)application { Stop(__func__); }
- (NSDictionary<AEAssessmentBinaryExecutable *,AEAssessmentBinaryExecutableConfiguration *> *)configurationsByBinaryExecutable { Stop(__func__); }
- (void)setConfiguration:(nonnull AEAssessmentBinaryExecutableConfiguration *)configuration forBinaryExecutable:(nonnull AEAssessmentBinaryExecutable *)binaryExecutable { Stop(__func__); }
- (void)removeBinaryExecutable:(nonnull AEAssessmentBinaryExecutable *)binaryExecutable { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AEAssessmentParticipantConfiguration
- (nullable NSSet<NSString *> *)allowedMenuItemsForLanguageIdentifier:(nonnull NSString *)languageIdentifier { Stop(__func__); }
- (void)setAllowedMenuItems:(nullable NSSet<NSString *> *)menuItems forLanguageIdentifier:(nonnull NSString *)languageIdentifier { Stop(__func__); }
- (NSSet<NSString *> *)allowedMenuItemLanguageIdentifiers { Stop(__func__); }
- (BOOL)allowsNetworkAccess { Stop(__func__); }
- (void)setAllowsNetworkAccess:(BOOL)value { Stop(__func__); }
- (BOOL)isRequired { Stop(__func__); }
- (void)setRequired:(BOOL)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)configurationInfo { Stop(__func__); }
- (void)setConfigurationInfo:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AEAssessmentSession
+ (BOOL)supportsMultipleParticipants { Stop(__func__); }
+ (BOOL)supportsConfigurationUpdates { Stop(__func__); }
- (id<AEAssessmentSessionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AEAssessmentSessionDelegate>)value { Stop(__func__); }
- (AEAssessmentConfiguration *)configuration { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull AEAssessmentConfiguration *)configuration { Stop(__func__); }
- (void)begin { Stop(__func__); }
- (void)end { Stop(__func__); }
- (void)updateToConfiguration:(nonnull AEAssessmentConfiguration *)configuration { Stop(__func__); }
@end
