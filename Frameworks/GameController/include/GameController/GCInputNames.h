#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The name of any part.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCPhysicalInputElementName
@end

/// The name of a button.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCButtonElementName <GCPhysicalInputElementName>
@end

/// The name of an axis.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCAxisElementName <GCPhysicalInputElementName>
@end

/// The name of a switch.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCSwitchElementName <GCPhysicalInputElementName>
@end

/// The name of a direction pad.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCDirectionPadElementName <GCPhysicalInputElementName>
@end

/// The name of any part.
typedef NSString<GCPhysicalInputElementName> *const GCInputElementName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
/// The name of a button.
typedef NSString<GCButtonElementName> *const GCInputButtonName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
/// The name of an axis.
typedef NSString<GCAxisElementName> *const GCInputAxisName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
/// The name of a switch.
typedef NSString<GCSwitchElementName> *const GCInputSwitchName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
/// The name of a direction pad.
typedef NSString<GCDirectionPadElementName> *const GCInputDirectionPadName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
/// The button A.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonA API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("a")));
/// The button B.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonB API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("b")));
/// The button X.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonX API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("x")));
/// The button Y.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonY API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("y")));
/// The direction pad.
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputDirectionPad API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("directionPad")));
/// The only stick.
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputThumbstick API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
/// The left stick.
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputLeftThumbstick API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right stick.
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputRightThumbstick API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Pressing the only stick.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputThumbstickButton API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
/// Pressing the left stick.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftThumbstickButton API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Pressing the right stick.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightThumbstickButton API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The button in the grip.
extern GCInputButtonName GCInputGripButton API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
/// The button on the left shoulder.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftShoulder API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The button on the right shoulder.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightShoulder API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The second button on the left shoulder.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftBumper API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
/// The second button on the right shoulder.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightBumper API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
/// The only trigger.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputTrigger API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
/// The left trigger.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftTrigger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right trigger.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightTrigger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The button on the left side.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftSideButton API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4));
/// The button on the right side.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightSideButton API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4));
/// A button on the back, at the left.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputBackLeftButton(NSInteger position) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
/// A button on the back, at the right.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputBackRightButton(NSInteger position) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
/// The button with the maker's sign.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonHome API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The menu button.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonMenu API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The second button for menus.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonOptions API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The button that shares.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonShare API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The first paddle of an Xbox controller.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleOne API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The second paddle of an Xbox controller.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleTwo API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The third paddle of an Xbox controller.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleThree API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The fourth paddle of an Xbox controller.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleFour API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The first finger on a PlayStation controller's touchpad.
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputDualShockTouchpadOne API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The second finger on a PlayStation controller's touchpad.
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputDualShockTouchpadTwo API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Pressing a PlayStation controller's touchpad.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputDualShockTouchpadButton API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The steering wheel.
__attribute__((visibility("default"))) extern GCInputAxisName GCInputSteeringWheel API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The gear lever.
__attribute__((visibility("default"))) extern GCInputElementName GCInputShifter API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The pedal to go faster.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputPedalAccelerator API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The brake.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputPedalBrake API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The clutch.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputPedalClutch API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The paddle to the left of a steering wheel.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftPaddle API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The paddle to the right of a steering wheel.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightPaddle API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// The name of a button of an arcade stick, by its row and column.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputArcadeButtonName(NSInteger row, NSInteger column) __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
/// The tip of a pen.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputStylusTip API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);
/// The first button of a pen.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputStylusPrimaryButton API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);
/// The second button of a pen.
__attribute__((visibility("default"))) extern GCInputButtonName GCInputStylusSecondaryButton API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);

#ifdef __cplusplus
}
#endif
