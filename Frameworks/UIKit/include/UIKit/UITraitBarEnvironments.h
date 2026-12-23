#import <Foundation/Foundation.h>
#import <UIKit/UITraitCollection.h>
#import <UIKit/UITabAccessory.h>
#import <UIKit/UINavigationItem.h>
#import <UIKit/UISystemPickers.h>

NS_ASSUME_NONNULL_BEGIN

/// The edge a vertical bar is shown at.
typedef NS_ENUM(NSInteger, UIVerticalBarEdge) {
    /// No vertical bar is shown, or the edge is not known.
    UIVerticalBarEdgeUnspecified = 0,
    /// The leading edge.
    UIVerticalBarEdgeLeading API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
    /// The trailing edge.
    UIVerticalBarEdgeTrailing API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
} API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);

/// The trait for the kind of list content is in.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface UITraitListEnvironment : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait for where a tab accessory is shown.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, tvos, watchos)
@interface UITraitTabAccessoryEnvironment : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait for the alignment a navigation bar gave its title.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(27.2), tvos(27.2), visionos(27.2)) API_UNAVAILABLE(watchos)
@interface UITraitNavigationTitleAlignment : NSObject <UINSIntegerTraitDefinition>
@end

/// The bar and container traits of a collection, and archiving.
@interface UITraitCollection (UIBarTraits)
/// Where a tab accessory around the content is shown.
@property (nonatomic, readonly) UITabAccessoryEnvironment tabAccessoryEnvironment API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, tvos, watchos);
/// The split view controller layout around the content.
@property (nonatomic, readonly) UISplitViewControllerLayoutEnvironment splitViewControllerLayoutEnvironment API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The alignment a navigation bar gave its title; automatic when none did.
@property (nonatomic, assign, readonly) UINavigationItemTitleAlignment navigationTitleAlignment API_AVAILABLE(ios(27.2), tvos(27.2), visionos(27.2)) API_UNAVAILABLE(watchos);
/// The edge a vertical bar is shown at; unspecified when none is.
@property (nonatomic, readonly) UIVerticalBarEdge verticalBarEdge API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// The system traits the vertical bar edge depends on.
@property (nonatomic, readonly, class) NSArray<UITrait> *systemTraitsAffectingVerticalBarEdge NS_SWIFT_NAME(__systemTraitsAffectingVerticalBarEdge) API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// Collections can be read from secure archives.
@property (class, readonly) BOOL supportsSecureCoding;
/// Writes the collection's values to an archive.
- (void)encodeWithCoder:(NSCoder *)coder;
/// Sets the values read from an archive; `initWithCoder:` calls it.
- (void)_compatReadFromCoder:(NSCoder *)coder NS_SWIFT_NAME(_compatRead(from:));
@end

/// The tab accessory factory, and reading a collection from an archive.
@interface UITraitCollection (UIBarTraitsCoding) <NSSecureCoding>
/// A collection with only the tab accessory environment.
+ (UITraitCollection *)traitCollectionWithTabAccessoryEnvironment:(UITabAccessoryEnvironment)tabAccessoryEnvironment API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, tvos, watchos);
/// Reads a collection from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
