#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

@class UIViewReservedRegionIdentifier;
@class UIViewReservedRegionKind;

/// A part of a view that hardware takes up, such as a camera housing or a
/// fold. A Mac has none, so no region is ever made here.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
__attribute__((objc_subclassing_restricted))
@interface UIViewReservedRegion : NSObject <NSCopying>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// What tells this region apart from others of its kind.
@property (nonatomic, readonly) UIViewReservedRegionIdentifier *identifier;
/// The kind of region.
@property (nonatomic, readonly) UIViewReservedRegionKind *kind;
/// The region in the view's coordinates.
@property (nonatomic, readonly) CGRect frame;
/// The space to keep around the region.
@property (nonatomic, readonly) UIEdgeInsets margins;
/// Whether the region takes up space now.
@property (nonatomic, readonly, getter=isActive) BOOL active;
@end

/// The identity of a reserved region.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
__attribute__((objc_subclassing_restricted))
@interface UIViewReservedRegionIdentifier : NSObject <NSCopying>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// A kind of reserved region.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
__attribute__((objc_subclassing_restricted))
@interface UIViewReservedRegionKind : NSObject <NSCopying>
/// Hardware that covers part of the screen; the same object each time.
+ (instancetype)occlusionRegionKind;
/// A fold or gap that divides the screen; the same object each time.
+ (instancetype)divisionRegionKind;
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// Which regions a query returns.
typedef NS_OPTIONS(NSUInteger, UIViewReservedRegionQueryOptions) {
    /// Only the regions that take up space now.
    UIViewReservedRegionQueryOptionsNone = 0,
    /// Inactive regions too.
    UIViewReservedRegionQueryOptionsIncludeInactive = 1 << 0
} API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A view's reserved regions.
@interface UIView (ReservedRegion)
/// The active regions of a kind; none on a Mac.
- (NSArray<UIViewReservedRegion *> *)reservedRegionsOfKind:(UIViewReservedRegionKind *)kind API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The regions of a kind that the options ask for; none on a Mac.
- (NSArray<UIViewReservedRegion *> *)reservedRegionsOfKind:(UIViewReservedRegionKind *)kind options:(UIViewReservedRegionQueryOptions)options API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END
