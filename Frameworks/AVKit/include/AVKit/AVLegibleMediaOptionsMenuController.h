#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif
#import <AVKit/AVKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVLegibleMediaOptionsMenuStateChangeReason : NSInteger;
typedef enum AVLegibleMediaOptionsMenuStateChangeReason AVLegibleMediaOptionsMenuStateChangeReason;

enum API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVLegibleMediaOptionsMenuController.StateChangeReason"))) AVLegibleMediaOptionsMenuStateChangeReason : NSInteger {
    AVLegibleMediaOptionsMenuStateChangeReasonNone,
    AVLegibleMediaOptionsMenuStateChangeReasonLanguageMismatch
};

/// Whether the menu is of use, and why it changed.
struct AVLegibleMediaOptionsMenuState {
    BOOL enabled;
    AVLegibleMediaOptionsMenuStateChangeReason reason;
};
typedef struct AVLegibleMediaOptionsMenuState AVLegibleMediaOptionsMenuState __attribute__((swift_name("AVLegibleMediaOptionsMenuController.MenuState"))) API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVLegibleMediaOptionsMenuContents : NSInteger;
typedef enum AVLegibleMediaOptionsMenuContents AVLegibleMediaOptionsMenuContents;

enum API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVLegibleMediaOptionsMenuController.MenuContents"))) AVLegibleMediaOptionsMenuContents : NSInteger {
    AVLegibleMediaOptionsMenuContentsLegible = 1 << 0,
    AVLegibleMediaOptionsMenuContentsCaptionAppearance = 1 << 1,
    AVLegibleMediaOptionsMenuContentsAll = (AVLegibleMediaOptionsMenuContentsLegible | AVLegibleMediaOptionsMenuContentsCaptionAppearance)
};
@protocol AVMediaOptionsControllerDelegate;
@protocol AVLegibleMediaOptionsMenuControllerDelegate;

/// Makes menus to choose subtitles from.
API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVLegibleMediaOptionsMenuController")))
@interface AVLegibleMediaOptionsMenuController : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one for a player.
- (nonnull instancetype)initWithPlayer:(nullable AVPlayer *)player __attribute__((objc_designated_initializer));
/// Makes a menu of the subtitles of what plays. There are no styles here: a menu of only those is nil.
#if TARGET_OS_OSX
- (nullable NSMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents;
#else
- (nullable UIMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents;
#endif
/// The player whose subtitles are chosen.
@property (readwrite, nonatomic) AVPlayer * _Nonnull player;
/// What hears when there is something to choose.
@property (nonatomic, weak) id<AVLegibleMediaOptionsMenuControllerDelegate> _Nullable delegate;
/// Whether there is something to choose.
@property (readonly, nonatomic) AVLegibleMediaOptionsMenuState menuState;
@end

/// What hears about subtitles.
API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVLegibleMediaOptionsMenuController.Delegate")))
@protocol AVLegibleMediaOptionsMenuControllerDelegate <NSObject>
@optional
/// There is or is no longer something to choose.
- (void)legibleMenuController:(nonnull AVLegibleMediaOptionsMenuController *)menuController didChangeMenuState:(AVLegibleMediaOptionsMenuState)state;
/// A style is to be shown for a moment.
- (void)legibleMenuController:(nonnull AVLegibleMediaOptionsMenuController *)menuController didRequestCaptionPreviewForProfileID:(nonnull NSString *)profileID;
/// The style is no longer to be shown.
- (void)legibleMenuControllerDidRequestStoppingSubtitleCaptionPreview:(nonnull AVLegibleMediaOptionsMenuController *)menuController;
@end

#ifdef __cplusplus
}
#endif
