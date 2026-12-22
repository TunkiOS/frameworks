#import <UIKit/UIControl.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage;

/// How a switch is drawn.
typedef NS_ENUM(NSInteger, UISwitchStyle) {
    /// The platform decides.
    UISwitchStyleAutomatic = 0,
    /// A check box with a title.
    UISwitchStyleCheckbox,
    /// A knob that slides along a track.
    UISwitchStyleSliding
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UISwitch.Style);

/// A control that is on or off; a tap flips it and sends value changed.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface UISwitch : UIControl

/// The track's color while on; nil for the default.
@property (nullable, nonatomic, strong) UIColor *onTintColor API_AVAILABLE(ios(5.0));
/// The knob's color; nil for the default.
@property (nullable, nonatomic, strong) UIColor *thumbTintColor API_AVAILABLE(ios(6.0));
/// Images that are kept but no longer drawn.
@property (nullable, nonatomic, strong) UIImage *onImage API_AVAILABLE(ios(6.0));
@property (nullable, nonatomic, strong) UIImage *offImage API_AVAILABLE(ios(6.0));
/// The text a check box style switch shows.
@property (nullable, nonatomic, copy) NSString *title API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// The style the switch is drawn in.
@property (nonatomic, readonly) UISwitchStyle style API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// The style asked for; automatic lets the platform decide.
@property (nonatomic) UISwitchStyle preferredStyle API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the switch is on.
@property (nonatomic, getter=isOn) BOOL on;

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a switch at the frame's origin; its size is always the switch's own.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a switch from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Turns the switch on or off without sending an action.
- (void)setOn:(BOOL)on animated:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
