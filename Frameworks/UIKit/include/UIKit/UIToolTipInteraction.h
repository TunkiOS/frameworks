#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIToolTipInteractionDelegate;
@class UIToolTipConfiguration;

/// Gives a view a tool tip, shown while the pointer rests over it. No
/// tool tip window is drawn here; a platform layer asks the interaction for
/// the tip at a point and shows it.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIToolTipInteraction : NSObject <UIInteraction>
/// The object that gives tips by point; not retained.
@property (nonatomic, weak, nullable) id<UIToolTipInteractionDelegate> delegate;
/// Whether tips are shown; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The tip when the delegate gives none.
@property (nonatomic, copy, nullable) NSString *defaultToolTip;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
/// An interaction with no default tip.
- (instancetype)init;
/// An interaction with the default tip.
- (instancetype)initWithDefaultToolTip:(NSString *)defaultToolTip;

/// The tip at the point, in the view's coordinates: the delegate's, else
/// the default one in the view's bounds; nil while turned off.
- (nullable UIToolTipConfiguration *)_compatConfigurationAtPoint:(CGPoint)point;
@end

/// A tool tip's text and the area it belongs to.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIToolTipConfiguration : NSObject
/// The text.
@property (nonatomic, copy, readonly) NSString *toolTip;
/// The area, in the view's coordinates; the null rectangle for the whole view.
@property (nonatomic, readonly) CGRect sourceRect NS_REFINED_FOR_SWIFT;
/// A tip for the whole view.
+ (instancetype)configurationWithToolTip:(NSString *)toolTip NS_SWIFT_NAME(configuration(toolTip:));
/// A tip for the area.
+ (instancetype)configurationWithToolTip:(NSString *)toolTip inRect:(CGRect)sourceRect NS_SWIFT_NAME(configuration(toolTip:in:));
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// Makes the configuration the factories return.
- (instancetype)initWithCompatToolTip:(NSString *)toolTip sourceRect:(CGRect)sourceRect NS_DESIGNATED_INITIALIZER;
@end

/// Gives a tool tip interaction its tips by point.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIToolTipInteractionDelegate <NSObject>
@optional
/// The tip at the point, in the view's coordinates; nil for the default.
- (nullable UIToolTipConfiguration *)toolTipInteraction:(UIToolTipInteraction *)interaction configurationAtPoint:(CGPoint)point API_UNAVAILABLE(visionos);
@end

NS_ASSUME_NONNULL_END
