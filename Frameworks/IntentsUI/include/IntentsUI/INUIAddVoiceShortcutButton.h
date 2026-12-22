#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUIAddVoiceShortcutButtonStyle : NSUInteger;
typedef enum INUIAddVoiceShortcutButtonStyle INUIAddVoiceShortcutButtonStyle;

enum API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos) INUIAddVoiceShortcutButtonStyle : NSUInteger {
    INUIAddVoiceShortcutButtonStyleWhite = 0,
    INUIAddVoiceShortcutButtonStyleWhiteOutline,
    INUIAddVoiceShortcutButtonStyleBlack,
    INUIAddVoiceShortcutButtonStyleBlackOutline,
    INUIAddVoiceShortcutButtonStyleAutomatic,
    INUIAddVoiceShortcutButtonStyleAutomaticOutline
};
@class INShortcut;
@class INUIAddVoiceShortcutButton;
@class INUIAddVoiceShortcutViewController;
@class INUIEditVoiceShortcutViewController;

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos)
@protocol INUIAddVoiceShortcutButtonDelegate <NSObject>
- (void)presentAddVoiceShortcutViewController:(nonnull INUIAddVoiceShortcutViewController *)addVoiceShortcutViewController forAddVoiceShortcutButton:(nonnull INUIAddVoiceShortcutButton *)addVoiceShortcutButton;
- (void)presentEditVoiceShortcutViewController:(nonnull INUIEditVoiceShortcutViewController *)editVoiceShortcutViewController forAddVoiceShortcutButton:(nonnull INUIAddVoiceShortcutButton *)addVoiceShortcutButton;
@end

API_AVAILABLE(macos(12.0))
@interface INUIAddVoiceShortcutButton : NSButton
- (nonnull instancetype)initWithStyle:(INUIAddVoiceShortcutButtonStyle)style __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithFrame:(CGRect)frame __attribute__((unavailable));
@property (nonatomic) INUIAddVoiceShortcutButtonStyle style;
@property (nonatomic, weak) id<INUIAddVoiceShortcutButtonDelegate> _Nullable delegate;
@property (nonatomic, strong, nullable) INShortcut *shortcut;
@property (assign, nonatomic) CGFloat cornerRadius;
@end

#ifdef __cplusplus
}
#endif
