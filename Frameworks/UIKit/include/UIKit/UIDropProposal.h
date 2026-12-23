#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIDropInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@class UICollectionViewCell, UITableViewCell, UIDragPreviewParameters;

/// What a drop target says it would do with a drop at the current place.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDropProposal : NSObject <NSCopying>
/// A proposal of an operation.
- (instancetype)initWithDropOperation:(UIDropOperation)operation NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(operation:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The operation.
@property (nonatomic, readonly) UIDropOperation operation;
/// Whether the drop needs a precise point, such as a place in text; NO by default.
@property (nonatomic, getter=isPrecise) BOOL precise;
/// Whether the preview keeps its full size over the target; YES by default, as observed.
@property (nonatomic) BOOL prefersFullSizePreview;
@end

/// Where in a collection view a drop goes.
typedef NS_ENUM(NSInteger, UICollectionViewDropIntent) {
    /// Not said yet.
    UICollectionViewDropIntentUnspecified,
    /// Into a new item at the destination index path.
    UICollectionViewDropIntentInsertAtDestinationIndexPath,
    /// Into the item at the destination index path.
    UICollectionViewDropIntentInsertIntoDestinationIndexPath,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UICollectionViewDropProposal.Intent);

/// A drop proposal of a collection view, with where the drop goes.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewDropProposal : UIDropProposal
/// A proposal of an operation and an intent.
- (instancetype)initWithDropOperation:(UIDropOperation)operation intent:(UICollectionViewDropIntent)intent NS_SWIFT_NAME(init(operation:intent:));
/// Where the drop goes; unspecified by default.
@property (nonatomic, readonly) UICollectionViewDropIntent intent;
@end

/// Where in a table view a drop goes.
typedef NS_ENUM(NSInteger, UITableViewDropIntent) {
    /// Not said yet.
    UITableViewDropIntentUnspecified,
    /// Into a new row at the destination index path.
    UITableViewDropIntentInsertAtDestinationIndexPath,
    /// Into the row at the destination index path.
    UITableViewDropIntentInsertIntoDestinationIndexPath,
    /// Either, by where the drop is over the row.
    UITableViewDropIntentAutomatic
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UITableViewDropProposal.Intent);

/// A drop proposal of a table view, with where the drop goes.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewDropProposal : UIDropProposal
/// A proposal of an operation and an intent.
- (instancetype)initWithDropOperation:(UIDropOperation)operation intent:(UITableViewDropIntent)intent NS_SWIFT_NAME(init(operation:intent:));
/// Where the drop goes; unspecified by default.
@property (nonatomic, readonly) UITableViewDropIntent intent;
@end

/// A cell a collection view shows in the place of an item that is not there yet.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewPlaceholder : NSObject
/// A placeholder at an index path, made from cells of a reuse identifier.
- (instancetype)initWithInsertionIndexPath:(NSIndexPath *)insertionIndexPath reuseIdentifier:(NSString *)reuseIdentifier NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A block that sets the cell up; nil by default.
@property (nonatomic, nullable, copy) void (^cellUpdateHandler)(__kindof UICollectionViewCell *);
@end

/// A placeholder for items being dropped.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewDropPlaceholder : UICollectionViewPlaceholder
/// A block that gives the drop preview's parameters for the cell; nil by default.
@property (nonatomic, nullable, copy) UIDragPreviewParameters * _Nullable (^previewParametersProvider)(__kindof UICollectionViewCell *);
@end

/// A row a table view shows in the place of one that is not there yet.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewPlaceholder : NSObject
/// A placeholder at an index path, made from cells of a reuse identifier, of a height.
- (instancetype)initWithInsertionIndexPath:(NSIndexPath *)insertionIndexPath reuseIdentifier:(NSString *)reuseIdentifier rowHeight:(CGFloat)rowHeight NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A block that sets the cell up; nil by default.
@property (nonatomic, nullable, copy) void (^cellUpdateHandler)(__kindof UITableViewCell *);
@end

/// A placeholder for rows being dropped.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewDropPlaceholder : UITableViewPlaceholder
/// A block that gives the drop preview's parameters for the cell; nil by default.
@property (nonatomic, nullable, copy) UIDragPreviewParameters * _Nullable (^previewParametersProvider)(__kindof UITableViewCell *);
@end

NS_ASSUME_NONNULL_END
