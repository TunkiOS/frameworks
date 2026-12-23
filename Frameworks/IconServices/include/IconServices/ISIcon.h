// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@class IFImage, ISIconLayerGroup, ISImageDescriptor;

NS_ASSUME_NONNULL_BEGIN

/// An icon, of which there are pictures in any size.
__attribute__((visibility("default")))
@interface ISIcon : NSObject

/// The icon of an app or another bundle.
- (instancetype)initWithBundleIdentifier:(nullable NSString *)identifier;
/// An icon that a program puts together from layers.
- (instancetype)initWithTypeIdentifier:(nullable NSString *)identifier layerGroups:(nullable NSArray<ISIconLayerGroup *> *)groups;

/// The picture, now.
- (nullable IFImage *)imageForDescriptor:(ISImageDescriptor *)descriptor;
/// The picture, once it is made.
- (nullable IFImage *)prepareImageForDescriptor:(ISImageDescriptor *)descriptor;
/// The picture in a size in points, with a number of pixels to a point.
- (nullable IFImage *)imageForSize:(CGSize)size scale:(double)scale;
/// The picture for Core Graphics.
- (nullable CGImageRef)CGImageForDescriptor:(ISImageDescriptor *)descriptor CF_RETURNS_NOT_RETAINED;
/// The picture for Core Graphics.
- (nullable CGImageRef)CGImageForImageDescriptor:(ISImageDescriptor *)descriptor CF_RETURNS_NOT_RETAINED NS_SWIFT_NAME(cgImage(forImageDescriptor:));
/// Gives a block the picture.
- (void)getCGImageForImageDescriptor:(ISImageDescriptor *)descriptor completion:(void (^)(CGImageRef _Nullable image))completion;

@end

NS_ASSUME_NONNULL_END
