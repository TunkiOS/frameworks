#pragma once
#include <os/availability.h>
#import <AutomaticAssessmentConfiguration/AEVisibility.h>
#import <AutomaticAssessmentConfiguration/AEAppleMenuItem.h>
#import <AutomaticAssessmentConfiguration/AEMenuBarItem.h>
#import <AutomaticAssessmentConfiguration/AEUserAccountType.h>
#import <Foundation/Foundation.h>

@class AEAssessmentApplication;
@class AEAssessmentBinaryExecutable;
@class AEAssessmentBinaryExecutableConfiguration;
@class AEAssessmentParticipantConfiguration;
@class AEAssessmentConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AEAutocorrectMode : NSUInteger;
typedef enum AEAutocorrectMode AEAutocorrectMode API_AVAILABLE(ios(14.0), macCatalyst(18.0), macos(15.0)) API_UNAVAILABLE(visionos);

enum __attribute__((swift_name("AEAssessmentConfiguration.AutocorrectMode"))) AEAutocorrectMode : NSUInteger {
    AEAutocorrectModeNone = 0,
    AEAutocorrectModeSpelling = 1 << 0,
    AEAutocorrectModePunctuation = 1 << 1
};

API_AVAILABLE(ios(13.4), macos(10.15.4), macCatalyst(14.0)) API_UNAVAILABLE(visionos)
@interface AEAssessmentConfiguration : NSObject <NSCopying>
@property (assign, nonatomic) AEAutocorrectMode autocorrectMode API_AVAILABLE(ios(14.0), macCatalyst(18.0), macos(15.0));
@property (assign, nonatomic) BOOL allowsSpellCheck API_AVAILABLE(ios(14.0), macCatalyst(18.0), macos(15.0));
@property (assign, nonatomic) BOOL allowsPredictiveKeyboard API_AVAILABLE(ios(14.0), macCatalyst(18.0), macos(15.0));
@property (assign, nonatomic) BOOL allowsKeyboardShortcuts API_AVAILABLE(ios(14.0), macCatalyst(18.0), macos(15.0));
@property (assign, nonatomic) BOOL allowsActivityContinuation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macCatalyst, macos);
@property (assign, nonatomic) BOOL allowsDictation API_AVAILABLE(ios(14.0), macCatalyst(27.0), macos(27.0));
@property (assign, nonatomic) BOOL allowsAccessibilityAlternativeInputMethods API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityBackgroundSounds API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityFullKeyboardAccess API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityHoverText API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityKeyboard API_AVAILABLE(macCatalyst(26.1), macos(26.1)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityLiveCaptions API_AVAILABLE(ios(26.1), macCatalyst(26.1), macos(26.1));
@property (assign, nonatomic) BOOL allowsAccessibilityLiveSpeech API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityReader API_AVAILABLE(ios(26.1), macCatalyst(26.1), macos(26.1));
@property (assign, nonatomic) BOOL allowsAccessibilitySpeech API_DEPRECATED("No longer supported.", ios(14.0, 27.0)) API_UNAVAILABLE(macCatalyst, macos);
@property (assign, nonatomic) BOOL allowsAccessibilitySpokenContent API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0));
@property (assign, nonatomic) BOOL allowsAccessibilitySwitchControl API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityTypingFeedback API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos);
@property (assign, nonatomic) BOOL allowsAccessibilityVoiceControl API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAccessibilityVoiceOver API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0));
@property (assign, nonatomic) BOOL allowsAccessibilityZoom API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsPasswordAutoFill API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macCatalyst, macos);
@property (assign, nonatomic) BOOL allowsContinuousPathKeyboard API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macCatalyst, macos);
@property (assign, nonatomic) BOOL allowsScreenshots API_AVAILABLE(macCatalyst(26.1), macos(26.1)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsEmojiKeyboard API_AVAILABLE(ios(26.4), macCatalyst(27.0), macos(27.0));
@property (assign, nonatomic) BOOL allowsUserScriptExecution API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsAutoFill API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsStructuralInput API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsForceQuitKeyboardShortcuts API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (copy, nonatomic, nullable) NSSet<NSURL *> *allowedDirectoriesAndFiles API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsDock API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsMenuBar API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (copy, nonatomic, nullable) NSSet<AEAppleMenuItem> *allowedAppleMenuItems API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (copy, nonatomic, nullable) NSSet<AEMenuBarItem> *allowedMenuBarItems API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsOnlyParticipantsToRun API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsLockdownMode API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsPrivateRelay API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsVirtualMachine API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL requiresManagedDevice API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL requiresReleaseOS API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL requiresSIP API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL requiresSingleUser API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) AEUserAccountType requiresUserAccountType API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic, strong) AEAssessmentParticipantConfiguration * _Nonnull mainParticipantConfiguration API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@property (readonly, copy, nonatomic) NSDictionary<AEAssessmentApplication *,AEAssessmentParticipantConfiguration *> * _Nonnull configurationsByApplication API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
- (void)setConfiguration:(nonnull AEAssessmentParticipantConfiguration *)configuration forApplication:(nonnull AEAssessmentApplication *)application API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
- (void)removeApplication:(nonnull AEAssessmentApplication *)application API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@property (readonly, copy, nonatomic) NSDictionary<AEAssessmentBinaryExecutable *,AEAssessmentBinaryExecutableConfiguration *> *configurationsByBinaryExecutable API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
- (void)setConfiguration:(nonnull AEAssessmentBinaryExecutableConfiguration *)configuration forBinaryExecutable:(nonnull AEAssessmentBinaryExecutable *)binaryExecutable API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
- (void)removeBinaryExecutable:(nonnull AEAssessmentBinaryExecutable *)binaryExecutable API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
