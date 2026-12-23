#import <Foundation/Foundation.h>
#import <UIKit/UITraitCollection.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView;

/// A view a tab bar controller shows over its tab bar, such as a player's
/// controls.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, tvos, watchos)
@interface UITabAccessory : NSObject
/// The view shown.
@property (nonatomic, strong, nonnull, readonly) UIView *contentView;
/// An accessory that shows a view.
- (instancetype)initWithContentView:(UIView *)contentView NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// Where a tab accessory is shown, as its views' traits say.
typedef NS_ENUM(NSInteger, UITabAccessoryEnvironment) {
    /// Not known.
    UITabAccessoryEnvironmentUnspecified,
    /// Not in an accessory.
    UITabAccessoryEnvironmentNone,
    /// Above the tab bar, at full width.
    UITabAccessoryEnvironmentRegular,
    /// Next to a shrunken tab bar.
    UITabAccessoryEnvironmentInline,
} API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, tvos, watchos) NS_SWIFT_NAME(UITabAccessory.Environment);

NS_ASSUME_NONNULL_END
