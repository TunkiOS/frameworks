// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@class IFColor;

NS_ASSUME_NONNULL_BEGIN

/// The icon of an app on the home screen.
__attribute__((visibility("default"))) extern NSString *const kISImageDescriptorHomeScreen;
/// The icon in a row of a table.
__attribute__((visibility("default"))) extern NSString *const kISImageDescriptorTableUIName;
/// The icon among the results of a search.
__attribute__((visibility("default"))) extern NSString *const kISImageDescriptorSpotlight;

/// Which picture of an icon is wanted: its size and its look.
__attribute__((visibility("default")))
@interface ISImageDescriptor : NSObject <NSCopying>

/// The picture for a place in the system.
+ (instancetype)imageDescriptorNamed:(NSString *)name;
/// A picture with a size in points and a number of pixels to a point.
- (instancetype)initWithSize:(CGSize)size scale:(double)scale;

/// The size in points.
@property CGSize size;
/// The pixels to a point.
@property double scale;
/// Light, 0, or dark, 1.
@property NSInteger appearance;
/// Whether the picture gets the shape of the platform's icons. It is only kept.
@property BOOL shouldApplyMask;
/// Whether the picture gets a border. It is only kept.
@property BOOL drawBorder;
/// Whether the picture gets the icon's badge. It is only kept.
@property BOOL drawBadge;
/// Whether the picture shows that the icon is selected. It is only kept.
@property BOOL selectedVariant;
/// Whether the picture is a template. It is only kept.
@property BOOL templateVariant;
/// Whether the picture is made anew each time, as it always is here.
@property BOOL ignoreCache;
/// The color of a tinted icon. It is only kept.
@property (strong, nullable) IFColor *tintColor;

@end

NS_ASSUME_NONNULL_END
