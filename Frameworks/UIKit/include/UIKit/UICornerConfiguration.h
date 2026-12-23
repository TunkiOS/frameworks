#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UICornerRadius.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// The radii of a view's four corners, and which of them are kept the same.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
__attribute__((objc_subclassing_restricted))
@interface UICornerConfiguration : NSObject <NSCopying>
/// Every corner with the radius.
+ (instancetype)configurationWithRadius:(UICornerRadius *)radius NS_SWIFT_NAME(corners(radius:));
/// Each corner with its own radius; nil leaves a corner unspecified.
+ (instancetype)configurationWithTopLeftRadius:(nullable UICornerRadius *)topLeftRadius
                                topRightRadius:(nullable UICornerRadius *)topRightRadius
                              bottomLeftRadius:(nullable UICornerRadius *)bottomLeftRadius
                             bottomRightRadius:(nullable UICornerRadius *)bottomRightRadius NS_SWIFT_NAME(corners(topLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:));
/// Half the shorter side at every corner.
+ (instancetype)capsuleConfiguration NS_SWIFT_NAME(capsule());
/// Every corner at the radius given.
+ (instancetype)capsuleConfigurationWithMaximumRadius:(CGFloat)maximumRadius NS_SWIFT_NAME(capsule(maximumRadius:));
/// Every corner with the radius, kept the same.
+ (instancetype)configurationWithUniformRadius:(UICornerRadius *)radius NS_SWIFT_NAME(uniformCorners(radius:));
/// The top corners kept the same, and the bottom ones.
+ (instancetype)configurationWithUniformTopRadius:(UICornerRadius *)topRadius
                              uniformBottomRadius:(UICornerRadius *)bottomRadius NS_SWIFT_NAME(uniformEdges(topRadius:bottomRadius:));
/// The left corners kept the same, and the right ones.
+ (instancetype)configurationWithUniformLeftRadius:(UICornerRadius *)leftRadius
                                uniformRightRadius:(UICornerRadius *)rightRadius NS_SWIFT_NAME(uniformEdges(leftRadius:rightRadius:));
/// The top corners kept the same; the bottom ones as given.
+ (instancetype)configurationWithUniformTopRadius:(UICornerRadius *)topRadius
                                 bottomLeftRadius:(nullable UICornerRadius *)bottomLeftRadius
                                bottomRightRadius:(nullable UICornerRadius *)bottomRightRadius NS_SWIFT_NAME(uniformTopRadius(_:bottomLeftRadius:bottomRightRadius:));
/// The bottom corners kept the same; the top ones as given.
+ (instancetype)configurationWithUniformBottomRadius:(UICornerRadius *)bottomRadius
                                       topLeftRadius:(nullable UICornerRadius *)topLeftRadius
                                      topRightRadius:(nullable UICornerRadius *)topRightRadius NS_SWIFT_NAME(uniformBottomRadius(_:topLeftRadius:topRightRadius:));
/// The left corners kept the same; the right ones as given.
+ (instancetype)configurationWithUniformLeftRadius:(UICornerRadius *)leftRadius
                                    topRightRadius:(nullable UICornerRadius *)topRightRadius
                                 bottomRightRadius:(nullable UICornerRadius *)bottomRightRadius NS_SWIFT_NAME(uniformLeftRadius(_:topRightRadius:bottomRightRadius:));
/// The right corners kept the same; the left ones as given.
+ (instancetype)configurationWithUniformRightRadius:(UICornerRadius *)rightRadius
                                      topLeftRadius:(nullable UICornerRadius *)topLeftRadius
                                   bottomLeftRadius:(nullable UICornerRadius *)bottomLeftRadius NS_SWIFT_NAME(uniformRightRadius(_:topLeftRadius:bottomLeftRadius:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

@interface UIView (UICornerConfiguration)
/// The view's corners; every corner unspecified until set. Setting one makes
/// the layer's corners continuous.
@property (nonatomic, copy, nonnull) UICornerConfiguration *cornerConfiguration API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END
