#import <Foundation/Foundation.h>
#import <UIKit/UIImage.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection, UIImageConfiguration;

/// A set of images of one picture for different traits, such as scales and
/// appearances, from which the best one for a trait collection is picked.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos)
@interface UIImageAsset : NSObject <NSSecureCoding>
/// An empty asset.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// An asset read from an archive, with its images.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The image whose traits best fit the configuration's traits.
- (UIImage *)imageWithConfiguration:(UIImageConfiguration *)configuration API_AVAILABLE(ios(13.0));
/// Adds an image for the configuration's traits, in place of one for the same traits.
- (void)registerImage:(UIImage *)image withConfiguration:(UIImageConfiguration *)configuration API_AVAILABLE(ios(13.0));
/// Removes the image for the configuration's traits.
- (void)unregisterImageWithConfiguration:(UIImageConfiguration *)configuration API_AVAILABLE(ios(13.0));
/// The image whose traits best fit the trait collection: of those whose
/// traits it has, the most specific, at the nearest scale; an empty image
/// when none fits.
- (UIImage *)imageWithTraitCollection:(UITraitCollection *)traitCollection;
/// Adds an image for the traits, in place of one for the same traits.
- (void)registerImage:(UIImage *)image withTraitCollection:(UITraitCollection *)traitCollection;
/// Removes the image for the traits.
- (void)unregisterImageWithTraitCollection:(UITraitCollection *)traitCollection NS_SWIFT_NAME(unregister(imageWith:));
@end

NS_ASSUME_NONNULL_END
