#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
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

API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVLegibleMediaOptionsMenuController")))
@interface AVLegibleMediaOptionsMenuController : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithPlayer:(nullable AVPlayer *)player __attribute__((objc_designated_initializer));
- (nullable NSMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents;
@property (readwrite, nonatomic) AVPlayer * _Nonnull player;
@property (nonatomic, weak) id<AVLegibleMediaOptionsMenuControllerDelegate> _Nullable delegate;
@property (readonly, nonatomic) AVLegibleMediaOptionsMenuState menuState;
@end

API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos)
@protocol AVLegibleMediaOptionsMenuControllerDelegate <NSObject>
@optional
- (void)legibleMenuController:(nonnull AVLegibleMediaOptionsMenuController *)menuController didChangeMenuState:(AVLegibleMediaOptionsMenuState)state;
- (void)legibleMenuController:(nonnull AVLegibleMediaOptionsMenuController *)menuController didRequestCaptionPreviewForProfileID:(nonnull NSString *)profileID;
- (void)legibleMenuControllerDidRequestStoppingSubtitleCaptionPreview:(nonnull AVLegibleMediaOptionsMenuController *)menuController;
@end

#ifdef __cplusplus
}
#endif
