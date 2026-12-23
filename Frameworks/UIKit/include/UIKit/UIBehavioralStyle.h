#import <UIKit/UIButton.h>
#import <UIKit/UISlider.h>

NS_ASSUME_NONNULL_BEGIN

/// The look and behavior a control takes: an iPad's or a Mac's.
API_AVAILABLE(ios(15.0), macCatalyst(15.0))
typedef NS_ENUM(NSUInteger, UIBehavioralStyle) {
    /// The platform's own style.
    UIBehavioralStyleAutomatic = 0,
    /// The style of iPad controls.
    UIBehavioralStylePad,
    /// The style of Mac controls.
    UIBehavioralStyleMac,
} API_UNAVAILABLE(watchos, tvos);

@interface UIButton (UIBehavioralStyle)
/// The style the button has: always the iPad style here, whatever is preferred.
@property (nonatomic, readonly) UIBehavioralStyle behavioralStyle API_AVAILABLE(ios(15.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos, tvos);
/// The style asked for; automatic by default.
@property (nonatomic) UIBehavioralStyle preferredBehavioralStyle API_AVAILABLE(ios(15.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos, tvos);
@end

@interface UISlider (UIBehavioralStyle)
/// The style the slider has: always the iPad style here, whatever is preferred.
@property (nonatomic, readonly) UIBehavioralStyle behavioralStyle API_AVAILABLE(ios(15.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos, tvos);
/// The style asked for; automatic by default.
@property (nonatomic) UIBehavioralStyle preferredBehavioralStyle API_AVAILABLE(ios(15.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos, tvos);
@end

NS_ASSUME_NONNULL_END
