#import <Foundation/Foundation.h>
#import <UIKit/NSLayoutAnchor.h>
#import <UIKit/UIWindow.h>

NS_ASSUME_NONNULL_BEGIN

/// A layout guide that keeps a ratio of its width to its height.
@protocol UILayoutGuideAspectFitting <NSObject>
/// The width divided by the height; 1 to start with. Zero or less raises an exception.
@property (nonatomic, readwrite) CGFloat aspectRatio;
@end

@interface UIWindow (UILayoutGuideAspectFitting)
/// A guide over the largest rectangle of its ratio around the window's middle that stays in the safe area.
@property (nonatomic, readonly, strong) UILayoutGuide<UILayoutGuideAspectFitting> *safeAreaAspectFitLayoutGuide API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

NS_ASSUME_NONNULL_END
