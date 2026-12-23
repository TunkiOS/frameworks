#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIDragItem, UIView;

/// What a drag and the drop it may become have in common: the items, where
/// they are, and what may be done with them.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIDragDropSession <NSObject>
/// The items being dragged.
@property (nonatomic, readonly) NSArray<UIDragItem *> *items;
/// Where the drag is, in the view's coordinates.
- (CGPoint)locationInView:(UIView *)view;
/// Whether the items may be moved, not only copied.
@property (nonatomic, readonly) BOOL allowsMoveOperation;
/// Whether only the dragging application may take the items.
@property (nonatomic, readonly, getter=isRestrictedToDraggingApplication) BOOL restrictedToDraggingApplication;
/// Whether an item's provider has data of one of the types.
- (BOOL)hasItemsConformingToTypeIdentifiers:(NSArray<NSString *> *)typeIdentifiers;
/// Whether an item's provider can make an object of the class.
- (BOOL)canLoadObjectsOfClass:(Class<NSItemProviderReading>)aClass;
@end

/// The source's side of a drag.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIDragSession <UIDragDropSession>
/// An object for the source's own use during the drag; nil at first.
@property (nonatomic, strong, nullable) id localContext;
@end

/// Whether a drop shows its progress while the items load.
typedef NS_ENUM(NSUInteger, UIDropSessionProgressIndicatorStyle) {
    /// No progress is shown.
    UIDropSessionProgressIndicatorStyleNone,
    /// The system's progress is shown.
    UIDropSessionProgressIndicatorStyleDefault,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);

/// The destination's side of a drag.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIDropSession <UIDragDropSession, NSProgressReporting>
/// The drag session, when the drag began in this application; nil otherwise.
@property (nonatomic, readonly, nullable) id<UIDragSession> localDragSession;
/// Whether progress is shown while the items load.
@property (nonatomic) UIDropSessionProgressIndicatorStyle progressIndicatorStyle;
/// Loads an object of the class from each item that can make one, and calls
/// the block on the main queue with them, in the items' order.
- (NSProgress *)loadObjectsOfClass:(Class<NSItemProviderReading>)aClass completion:(void(^)(NSArray<__kindof id<NSItemProviderReading>> *objects))completion;
@end

NS_ASSUME_NONNULL_END
