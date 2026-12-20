#import <Foundation/Foundation.h>
#import <AppKit/NSImageRep.h>

NS_ASSUME_NONNULL_BEGIN

/// The name an image is registered under.
typedef NSString * NSImageName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSImage.Name);

/// A picture made of representations, with a size in points. This holds the
/// size, the list of representations, the template flag and the registry of
/// named images. It reads no files and draws nothing; the pixels live in
/// the representations, such as NSBitmapImageRep.
NS_SWIFT_UI_ACTOR
@interface NSImage : NSObject

/// Makes an image with no size and no representations.
- (instancetype)init;
/// Makes an image of the size, with no representations.
- (instancetype)initWithSize:(NSSize)size NS_DESIGNATED_INITIALIZER;
/// The image registered under the name, or nil. There are no built-in images. (The system has Swift call this as an initializer, NSImage(named:); here it is a method.)
+ (nullable NSImage *)imageNamed:(NSImageName)name NS_SWIFT_NAME(imageNamed(_:));
/// Registers the image under the name, replacing its old name, and answers whether it did; another image holding the name makes it fail, and nil removes the name. The first call with a name gives the image that name.
- (BOOL)setName:(nullable NSImageName)string;
/// The name the image is registered under, or nil.
- (nullable NSImageName)name;

/// The size in points. A new image has none until one is set or a representation gives it one.
@property NSSize size;
/// Whether the image is a template: a shape that is drawn in whatever color fits.
@property (getter=isTemplate) BOOL template NS_SWIFT_NAME(isTemplate);
/// The rectangle of the image that is used to align it, in its own coordinates; the whole image unless set.
@property NSRect alignmentRect;
/// A description for people who cannot see the image, or nil.
@property (nullable, copy) NSString *accessibilityDescription;
/// The representations, in the order they were added.
@property (readonly, copy) NSArray<NSImageRep *> *representations;
/// Adds a representation. An image with no size takes the size of the first one. The same one may be added again.
- (void)addRepresentation:(NSImageRep *)imageRep;
/// Takes out one occurrence of the representation.
- (void)removeRepresentation:(NSImageRep *)imageRep;
/// Whether the image has something to show: representations, or a size.
@property (readonly, getter=isValid) BOOL valid NS_SWIFT_NAME(isValid);

@end

NS_ASSUME_NONNULL_END
