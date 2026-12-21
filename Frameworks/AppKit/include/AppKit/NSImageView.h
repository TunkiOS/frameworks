#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSImageCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage;
@class NSColor;
@class NSImageSymbolConfiguration;

NS_ASSUME_NONNULL_BEGIN

/// A control that shows a picture through an image cell. Its value is the
/// image; it does not take the keyboard focus unless it is editable.
NS_SWIFT_UI_ACTOR
@interface NSImageView : NSControl

/// Makes an image view with the frame and an image cell.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an image view with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Makes an image view showing the image, scaled proportionally down, with no frame.
+ (instancetype)imageViewWithImage:(NSImage *)image NS_SWIFT_NAME(imageView(image:));
/// The picture.
@property (nullable, strong) NSImage *image;
/// Whether the user can drop or paste a picture in.
@property (getter=isEditable) BOOL editable;
/// Where the picture sits when it is smaller than the view.
@property NSImageAlignment imageAlignment;
/// How the picture is fitted to the view.
@property NSImageScaling imageScaling;
/// The frame drawn around the picture.
@property NSImageFrameStyle imageFrameStyle;
/// The configuration of a symbol image, or nil.
@property (nullable, copy) NSImageSymbolConfiguration *symbolConfiguration;
/// The color template images are drawn in, or nil for the default.
@property (nullable, copy) NSColor *contentTintColor API_UNAVAILABLE(macCatalyst);
/// Whether an animated picture plays.
@property BOOL animates;
/// Whether the picture can be cut, copied and pasted.
@property BOOL allowsCutCopyPaste;
/// The dynamic range new image views prefer.
@property (class) NSImageDynamicRange defaultPreferredImageDynamicRange;
/// The dynamic range this view prefers.
@property NSImageDynamicRange preferredImageDynamicRange;
/// The dynamic range the picture is shown in.
@property (readonly) NSImageDynamicRange imageDynamicRange;

@end

NS_ASSUME_NONNULL_END
