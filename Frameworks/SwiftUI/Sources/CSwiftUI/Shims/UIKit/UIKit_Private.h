//
//  UIKit_Private.h
//  SwiftUI_SPI
//
//  Status: WIP

#if !defined(UIKit_Private_h)
#define UIKit_Private_h

#include "SwiftUIBase.h"

#if __has_include(<UIKit/UIKit.h>)

#import <UIKit/UIKit.h>


SWIFTUI_ASSUME_NONNULL_BEGIN

@interface NSObject (SwiftUIAccessibility)
- (nullable UITextRange *)_textRangeFromNSRange:(NSRange)range SWIFTUI_SWIFT_NAME(_textRange(from:));
- (NSRange)_nsrangeForTextRange:(UITextRange *)range SWIFTUI_SWIFT_NAME(_nsrange(for:));
- (nullable id)_textInputForReveal;
- (NSComparisonResult)accessibilityCompareGeometry:(NSObject *)element;
@end

@interface NSObject (SwiftUIFocus)
- (void)_requestFocusEffectUpdateToEnvironment:(id<UIFocusEnvironment>)environment SWIFTUI_SWIFT_NAME(_requestFocusEffectUpdate(to:));
@end

@interface UIView (SwiftUIFocus)
- (void)_didChangeToFirstResponder:(nullable UIResponder *)responder SWIFTUI_SWIFT_NAME(_didChange(toFirstResponder:));
@end

@interface UIFocusSystem (SwiftUI_SPI)
- (void)_focusEnvironmentWillDisappear_openswiftui_safe_wrapper:(id<UIFocusEnvironment>)environment SWIFTUI_SWIFT_NAME(_focusEnvironmentWillDisappear(_:));
- (void)_focusEnvironmentDidAppear_openswiftui_safe_wrapper:(id<UIFocusEnvironment>)environment SWIFTUI_SWIFT_NAME(_focusEnvironmentDidAppear(_:));
@end

@interface UIApplication (SwiftUI_SPI)
- (nullable NSString *)_extendLaunchTest;
- (BOOL)_supportsPrintCommand;

// Test API
- (void)startedTest_openswiftui_safe_wrapper:(nullable NSString *)name SWIFTUI_SWIFT_NAME(startedTest(_:));
- (void)finishedTest_openswiftui_safe_wrapper:(nullable NSString *)name SWIFTUI_SWIFT_NAME(finishedTest(_:));
- (void)failedTest_openswiftui_safe_wrapper:(nullable NSString *)name withFailure:(nullable NSError*)failure SWIFTUI_SWIFT_NAME(failedTest(_:withFailure:));
- (nullable NSString *)_launchTestName_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_launchTestName());

- (void)_performBlockAfterCATransactionCommits_openswiftui_safe_wrapper:(void (^)(void))block SWIFTUI_SWIFT_NAME(_performBlockAfterCATransactionCommits(_:));

- (void)_saveRestorationUserActivityStateForScene_openswiftui_safe_wrapper:(UIScene *)scene SWIFTUI_SWIFT_NAME(_saveRestorationUserActivityState(forScene:));
@end

@interface UIView (SwiftUI_SPI)
- (UITraitCollection *)_traitCollectionForChildEnvironment:(id<UITraitEnvironment>)childEnvironment SWIFTUI_SWIFT_NAME(_traitCollection(forChildEnvironment:));
- (void)_noteTraitsDidChangeRecursively_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_noteTraitsDidChangeRecursively());
@property(nonatomic, readonly, nullable) UIResponder *firstResponder_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(firstResponder);
- (nullable id<UILargeContentViewerItem>)_largeContentViewerItemAtPoint:(CGPoint)point SWIFTUI_SWIFT_NAME(_largeContentViewerItem(at:));
- (instancetype)_initWithLayer:(CALayer *)layer;
- (void)_geometryChanged:(const void *)geometry forAncestor:(nullable UIView *)ancestor;
- (void)_registerForGeometryChanges;
- (void)_unregisterForGeometryChanges;
- (BOOL)_shouldAnimatePropertyWithKey_openswiftui_safe_wrapper:(NSString *)key SWIFTUI_SWIFT_NAME(_shouldAnimateProperty(withKey:));
- (void)_setFocusInteractionEnabled_openswiftui_safe_wrapper:(BOOL)enabled SWIFTUI_SWIFT_NAME(_setFocusInteractionEnabled(_:));
@property(nonatomic, readonly, nullable) UIViewController *_viewControllerForAncestor_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_viewControllerForAncestor);

@property(class, nonatomic, readonly) BOOL _isInAnimationBlockWithAnimationsEnabled_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_isInAnimationBlockWithAnimationsEnabled);
@property(class, nonatomic, readonly) NSTimeInterval _currentAnimationDuration_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_currentAnimationDuration);
@property(class, nonatomic, readonly) NSInteger _currentAnimationCurve_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_currentAnimationCurve);
@end

@interface UIActivityIndicatorView (SwiftUI_SPI)
- (void)_setCustomWidth:(CGFloat)width;
@end

@interface UISegmentedControl (SwiftUI_SPI)
- (nullable id)_accessibilitySegmentItemAtIndex:(NSUInteger)index SWIFTUI_SWIFT_NAME(_accessibilitySegmentItem(at:));
@end

@interface UIResponder (SwiftUI_SPI)
- (void)_performMainMenuShortcutKeyCommand:(UIKeyCommand *)keyCommand; // FIXME
@end


@interface UIViewController (SwiftUI_SPI)
- (void)_noWarn_setOverrideTraitCollection_openswiftui_safe_wrapper:(UITraitCollection *)traits forChild:(UIViewController *)child SWIFTUI_SWIFT_NAME(_noWarn_setOverrideTraitCollection(_:forChild:));
+ (nullable UIViewController *)viewControllerForView_openswiftui_safe_wrapper:(UIView *)view SWIFTUI_SWIFT_NAME(viewController(for:));
@property (nonatomic, readonly) BOOL _shouldIgnoreChildFocusRegions_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_shouldIgnoreChildFocusRegions);
@property (nonatomic, readonly) BOOL _canShowWhileLocked_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_canShowWhileLocked);
@end

@interface UITabBarController (SwiftUI_SPI)
- (void)showBarWithTransition_openswiftui_safe_wrapper:(int)transition duration:(NSTimeInterval)duration SWIFTUI_SWIFT_NAME(showBar(withTransition:duration:));
- (void)hideBarWithTransition_openswiftui_safe_wrapper:(int)transition duration:(NSTimeInterval)duration SWIFTUI_SWIFT_NAME(hideBar(withTransition:duration:));
@end

#if SWIFTUI_TARGET_OS_VISION
@interface UINavigationItem (SwiftUI_SPI)
- (void)_resetBackgroundOpacity_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_resetBackgroundOpacity());
- (void)_setBackgroundOpacity_openswiftui_safe_wrapper:(double)opacity SWIFTUI_SWIFT_NAME(_setBackgroundOpacity(_:));
- (void)_setBackgroundOpacity_openswiftui_safe_wrapper:(double)opacity animationDuration:(NSTimeInterval)duration SWIFTUI_SWIFT_NAME(_setBackgroundOpacity(_:animationDuration:));
- (void)_setNavigationBarBackgroundVisibility_openswiftui_safe_wrapper:(NSInteger)visibility SWIFTUI_SWIFT_NAME(_setNavigationBarBackgroundVisibility(_:));
- (void)_setNavigationBarBackgroundVisibilityOnScrollDistance_openswiftui_safe_wrapper:(double)distance SWIFTUI_SWIFT_NAME(_setNavigationBarBackgroundVisibilityOnScrollDistance(_:));
@end
#endif

@interface UIScreen (SwiftUI_SPI)
@property (nonatomic, readonly) CGRect _referenceBounds_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_referenceBounds);
@property (nonatomic, readonly) CGFloat _pointsPerInch_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_pointsPerInch);
@end

@interface UIWindow (SwiftUI_SPI)
@property (nonatomic, readonly, nullable) UIWindowScene *_windowHostingScene_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_windowHostingScene);
@end

@interface UIWindowScene (SwiftUI_SPI)
@property (nonatomic, readonly, nullable) NSObject *_focusSystemSceneComponent_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_focusSystemSceneComponent);
@property (nonatomic, readonly) UIUserInterfaceStyle _systemUserInterfaceStyle_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_systemUserInterfaceStyle);
@end

@interface UIImage (SwiftUI_SPI)
@property (nonatomic, readonly) BOOL _hasImageAsset;
@property (nonatomic, readonly, nullable) IOSurfaceRef ioSurface;
@property (nonatomic, readonly) NSDirectionalEdgeInsets contentInsets;
+ (nullable UIImage *)imageNamed:(NSString *)name inBundle:(nullable NSBundle *)bundle SWIFTUI_SWIFT_NAME(init(named:in:));
+ (nullable UIImage *)_systemImageNamed:(NSString *)name SWIFTUI_SWIFT_NAME(init(_systemName:));
+ (nullable UIImage *)_systemImageNamed:(NSString *)name variableValue:(double)value withConfiguration:(nullable UIImageConfiguration *)configuration SWIFTUI_SWIFT_NAME(init(_systemName:variableValue:configuration:));
@end

@interface UIBezierPath (SwiftUI_SPI)
+ (instancetype)_bezierPathWithArcRoundedRect_openswiftui_safe_wrapper:(CGRect)rect cornerRadius:(CGFloat)cornerRadius SWIFTUI_SWIFT_NAME(init(_arcRoundedRect:cornerRadius:));
@end

@interface UITraitCollection (SwiftUI_SPI)
@property (nonatomic, readonly, nullable) NSObject *_environmentWrapper_openswiftui_safe_wrapper SWIFTUI_SWIFT_NAME(_environmentWrapper);
@end


@interface UISceneConfiguration (SwiftUI_SPI)
@property (nonatomic, readonly, nullable) id<UISceneDelegate> sceneDelegate;
@end

SWIFTUI_EXPORT
bool UIViewIgnoresTouchEvents(UIView *view);

SWIFTUI_EXPORT
float UIAnimationDragCoefficient(void);

// MARK: - UIUpdate related private API from UIKitCore

SWIFTUI_EXPORT
bool _UIUpdateAdaptiveRateNeeded(void);

SWIFTUI_EXPORT
bool _UIUpdateCycleEnabled(void);

typedef struct _UIUpdateTiming {
    uint64_t unknown1;
    uint64_t unknown2;
    uint64_t unknown3;
} _UIUpdateTiming;

typedef void (^_UIUpdateSequenceCallback)(void * _Nullable context, CGFloat time, const _UIUpdateTiming * _Nonnull timing);

typedef struct _UIUpdateSequenceItem _UIUpdateSequenceItem;

typedef struct _UIUpdateSequence {
    _UIUpdateSequenceItem * _Nullable first;
} _UIUpdateSequence;

typedef struct _UIUpdateSequenceItem {
    const _UIUpdateSequenceItem * _Nullable next;
    const _UIUpdateSequence * _Nullable sequence;
    const char * name;
    uint32_t flags;
    void * _Nullable context;
    void * _Nullable callback; // Actual type should be _UIUpdateSequenceCallback*
} _UIUpdateSequenceItem;

// MARK: - UIUpdateSequence Items
//
// UIUpdateActionPhase defines specific phases of the UI update process.
// See: https://developer.apple.com/documentation/uikit/uiupdateactionphase
//
// Each UI update consists of several phases that run in a consistent order.
// There are two phase groups: standard and low-latency.
//
// Standard phase group (runs for each UI update):
//   1. beforeEventDispatch / afterEventDispatch       -> HIDEventsItem
//   2. beforeCADisplayLinkDispatch / afterCADisplayLinkDispatch -> CADisplayLinksItem
//   3. beforeCATransactionCommit / afterCATransactionCommit -> CATransactionCommitItem
//
// Low-latency phase group (optional, runs after standard phases):
//   1. beforeLowLatencyEventDispatch / afterLowLatencyEventDispatch -> LowLatencyHIDEventsItem
//   2. beforeLowLatencyCATransactionCommit / afterLowLatencyCATransactionCommit -> LowLatencyCATransactionCommitItem

SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceScheduledItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceHIDEventsItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceCADisplayLinksItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceAnimationsItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceCATransactionCommitItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceLowLatencyHIDEventsItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceLowLatencyCATransactionCommitItem;
SWIFTUI_EXPORT const _UIUpdateSequenceItem * _Nonnull _UIUpdateSequenceDoneItem;

SWIFTUI_EXPORT
void * _Nonnull _UIUpdateSequenceInsertItem(const _UIUpdateSequenceItem * _Nullable next,
                                           const _UIUpdateSequence * _Nullable sequence,
                                           const char * name,
                                           uint32_t flags,
                                           void * _Nullable context,
                                           _UIUpdateSequenceCallback _Nullable callback);

SWIFTUI_EXPORT
void _UIUpdateSequenceRemoveItem(_UIUpdateSequenceItem *item);

SWIFTUI_ASSUME_NONNULL_END

#endif /* __has_include(<UIKit/UIKit.h>) */

#endif /* UIKit_Private_h */
