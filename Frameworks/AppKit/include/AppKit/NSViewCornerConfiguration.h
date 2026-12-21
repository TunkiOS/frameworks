#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// How round one corner of a view is: a fixed radius, or one that follows the corner of the
/// container the view sits in.
API_AVAILABLE(macos(27.0))
@interface NSViewCornerRadius : NSObject <NSCopying>
/// A corner of the given radius.
+ (NSViewCornerRadius *)fixedRadius:(CGFloat)radius NS_SWIFT_NAME(fixed(_:));
/// A corner that follows the container's corner, never less round than the minimum.
+ (NSViewCornerRadius *)containerConcentricRadiusWithMinimum:(CGFloat)minimumRadius NS_SWIFT_NAME(containerConcentric(_:));
/// A corner that follows the container's corner, square when it is far from one.
@property (class, copy, readonly) NSViewCornerRadius *containerConcentricRadius NS_SWIFT_NAME(containerConcentric);
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The radii of a view's four corners, as its configuration resolves them.
__attribute__((objc_subclassing_restricted)) API_AVAILABLE(macos(27.0))
@interface NSViewCornerRadii : NSObject <NSCopying>
/// The radius of the upper left corner.
@property (readonly) CGFloat topLeft;
/// The radius of the upper right corner.
@property (readonly) CGFloat topRight;
/// The radius of the lower left corner.
@property (readonly) CGFloat bottomLeft;
/// The radius of the lower right corner.
@property (readonly) CGFloat bottomRight;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The radius of each corner of a view. A corner left nil is square, except in the uniform
/// configurations, where it takes the uniform radius.
API_AVAILABLE(macos(27.0))
@interface NSViewCornerConfiguration : NSObject
/// Every corner with the radius.
+ (NSViewCornerConfiguration *)configurationWithRadius:(NSViewCornerRadius *)radius NS_SWIFT_NAME(corners(radius:));
/// Each corner with its own radius; nil is square.
+ (NSViewCornerConfiguration *)configurationWithTopLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius
                                               topRightRadius:(nullable NSViewCornerRadius *)topRightRadius
                                             bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius
                                            bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius
NS_SWIFT_NAME(corners(topLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:));
/// Ends as round as the view's shorter side allows.
@property (class, copy, readonly) NSViewCornerConfiguration *capsuleCornerConfiguration NS_SWIFT_NAME(capsule);
/// Ends as round as the shorter side allows, up to the maximum radius.
+ (NSViewCornerConfiguration *)capsuleCornerConfigurationWithMaximumRadius:(CGFloat)maximumRadius NS_SWIFT_NAME(capsule(maximumRadius:));
/// Every corner with the radius, kept uniform.
+ (NSViewCornerConfiguration *)configurationWithUniformRadius:(NSViewCornerRadius *)radius NS_SWIFT_NAME(uniformCorners(radius:));
/// Every corner with the radius, except those given their own.
+ (NSViewCornerConfiguration *)configurationWithUniformRadius:(NSViewCornerRadius *)radius
                                                topLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius
                                               topRightRadius:(nullable NSViewCornerRadius *)topRightRadius
                                             bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius
                                            bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius
NS_SWIFT_NAME(uniformCorners(radius:topLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:));
/// The upper corners with one radius and the lower ones with another.
+ (NSViewCornerConfiguration *)configurationWithUniformTopRadius:(NSViewCornerRadius *)topRadius
                                                    bottomRadius:(NSViewCornerRadius *)bottomRadius
NS_SWIFT_NAME(uniformEdges(topRadius:bottomRadius:));
/// The left corners with one radius and the right ones with another.
+ (NSViewCornerConfiguration *)configurationWithUniformLeftRadius:(NSViewCornerRadius *)leftRadius
                                                      rightRadius:(NSViewCornerRadius *)rightRadius
NS_SWIFT_NAME(uniformEdges(leftRadius:rightRadius:));
/// The upper corners with one radius, and the lower ones with their own or that one.
+ (NSViewCornerConfiguration *)configurationWithUniformTopRadius:(NSViewCornerRadius *)topRadius
                                                bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius
                                               bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius
NS_SWIFT_NAME(uniformTopRadius(_:bottomLeftRadius:bottomRightRadius:));
/// The lower corners with one radius, and the upper ones with their own or that one.
+ (NSViewCornerConfiguration *)configurationWithUniformBottomRadius:(NSViewCornerRadius *)bottomRadius
                                                      topLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius
                                                     topRightRadius:(nullable NSViewCornerRadius *)topRightRadius
NS_SWIFT_NAME(uniformBottomRadius(_:topLeftRadius:topRightRadius:));
/// The left corners with one radius, and the right ones with their own or that one.
+ (NSViewCornerConfiguration *)configurationWithUniformLeftRadius:(NSViewCornerRadius *)leftRadius
                                                   topRightRadius:(nullable NSViewCornerRadius *)topRightRadius
                                                bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius
NS_SWIFT_NAME(uniformLeftRadius(_:topRightRadius:bottomRightRadius:));
/// The right corners with one radius, and the left ones with their own or that one.
+ (NSViewCornerConfiguration *)configurationWithUniformRightRadius:(NSViewCornerRadius *)rightRadius
                                                     topLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius
                                                  bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius
NS_SWIFT_NAME(uniformRightRadius(_:topLeftRadius:bottomLeftRadius:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
