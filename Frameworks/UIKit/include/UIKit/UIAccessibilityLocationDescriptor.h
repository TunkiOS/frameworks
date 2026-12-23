#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView;

/// A named point in a view that an assistive technology can take a drag to
/// or drop at.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIAccessibilityLocationDescriptor : NSObject

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Makes a descriptor named for a view, at its origin.
- (instancetype)initWithName:(NSString *)name view:(UIView *)view;
/// Makes a descriptor named for a point in a view.
- (instancetype)initWithName:(NSString *)name point:(CGPoint)point inView:(UIView *)view;
/// Makes a descriptor with an attributed name for a point in a view.
- (instancetype)initWithAttributedName:(NSAttributedString *)attributedName point:(CGPoint)point inView:(UIView *)view NS_DESIGNATED_INITIALIZER;

/// The view the point is in; not retained.
@property (nonatomic, readonly, weak) UIView *view;
/// The point, in the view's coordinates.
@property (nonatomic, readonly) CGPoint point;
/// The descriptor's name.
@property (nonatomic, readonly, strong) NSString *name;
/// The descriptor's name with attributes.
@property (nonatomic, readonly, strong) NSAttributedString *attributedName;

@end

NS_ASSUME_NONNULL_END
