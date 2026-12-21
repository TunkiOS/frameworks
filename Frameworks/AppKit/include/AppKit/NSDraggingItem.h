#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSPasteboard.h>

NS_ASSUME_NONNULL_BEGIN

/// One part of the image a dragged item is drawn with, such as its icon or its label.
API_AVAILABLE(macos(10.7))
@interface NSDraggingImageComponent : NSObject
/// Makes a component of the given kind, with no contents and an empty frame.
- (instancetype)initWithKey:(NSDraggingImageComponentKey)key NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The kind of the component.
@property (copy) NSDraggingImageComponentKey key;
/// What is drawn: an image, or an object that answers with one.
@property (nullable, strong) id contents;
/// Where it is drawn, in the item's coordinates.
@property NSRect frame;
@end

/// The factory, which Swift sees as an initializer; written in Objective-C.
@interface NSDraggingImageComponent (NSDraggingImageComponentFactory)
/// A component of the given kind, with no contents.
+ (NSDraggingImageComponent *)draggingImageComponentWithKey:(NSDraggingImageComponentKey)key;
@end

/// An object being dragged, with the frame and image it is drawn with.
API_AVAILABLE(macos(10.7))
@interface NSDraggingItem : NSObject
/// Makes an item for an object that can write itself to a pasteboard.
- (instancetype)initWithPasteboardWriter:(id <NSPasteboardWriting>)pasteboardWriter NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The object being dragged.
@property (readonly, strong) id item;
/// The item's frame, in the coordinates of the view the drag started in or is over.
@property NSRect draggingFrame;
/// Makes the components of the item's image when they are needed.
@property (nullable, copy) NSArray<NSDraggingImageComponent *> * _Nonnull (^imageComponentsProvider)(void);
/// Sets the frame and the image the item is drawn with, dropping the provider.
- (void)setDraggingFrame:(NSRect)frame contents:(nullable id)contents;
/// What the provider makes; nil when there is no provider.
@property (nullable, readonly, copy) NSArray<NSDraggingImageComponent *> *imageComponents;
@end

NS_ASSUME_NONNULL_END
