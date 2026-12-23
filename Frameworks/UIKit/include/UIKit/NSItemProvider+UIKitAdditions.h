#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// How a receiver should show an item it is given.
typedef NS_ENUM(NSInteger, UIPreferredPresentationStyle) {
    /// No preference.
    UIPreferredPresentationStyleUnspecified = 0,
    /// Shown in place, as content.
    UIPreferredPresentationStyleInline,
    /// Shown as an attached file.
    UIPreferredPresentationStyleAttachment,
} API_AVAILABLE(watchos(4.0));

/// What UIKit adds to an item provider: values a receiver can read before
/// loading the item.
@interface NSItemProvider (UIKitAdditions)
/// Data that only apps of the same team should read; nil at first.
@property (nonatomic, copy, nullable) NSData *teamData API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// The size the item would like to be shown at; zero for no preference.
@property (nonatomic) CGSize preferredPresentationSize API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// How the item would like to be shown; unspecified at first.
@property (nonatomic) UIPreferredPresentationStyle preferredPresentationStyle API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

/// An object that tells an item provider the size it would like to be shown at.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIItemProviderPresentationSizeProviding <NSObject>
/// The size the object would like to be shown at.
@property (nonatomic, readonly) CGSize preferredPresentationSizeForItemProvider;
@end

NS_ASSUME_NONNULL_END
