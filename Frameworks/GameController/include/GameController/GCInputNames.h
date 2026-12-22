#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCPhysicalInputElementName
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCButtonElementName <GCPhysicalInputElementName>
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCAxisElementName <GCPhysicalInputElementName>
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCSwitchElementName <GCPhysicalInputElementName>
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCDirectionPadElementName <GCPhysicalInputElementName>
@end

typedef NSString<GCPhysicalInputElementName> *const GCInputElementName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
typedef NSString<GCButtonElementName> *const GCInputButtonName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
typedef NSString<GCAxisElementName> *const GCInputAxisName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
typedef NSString<GCSwitchElementName> *const GCInputSwitchName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
typedef NSString<GCDirectionPadElementName> *const GCInputDirectionPadName __attribute__((swift_private)) __attribute__((swift_wrapper(struct)));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonA API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("a")));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonB API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("b")));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonX API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("x")));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonY API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("y")));
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputDirectionPad API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("directionPad")));
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputThumbstick API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputLeftThumbstick API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputRightThumbstick API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputThumbstickButton API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftThumbstickButton API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightThumbstickButton API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
extern GCInputButtonName GCInputGripButton API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftShoulder API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightShoulder API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftBumper API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightBumper API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputTrigger API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftTrigger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightTrigger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftSideButton API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightSideButton API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputBackLeftButton(NSInteger position) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputBackRightButton(NSInteger position) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonHome API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonMenu API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonOptions API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputButtonShare API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleOne API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleTwo API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleThree API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputXboxPaddleFour API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputDualShockTouchpadOne API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputDirectionPadName GCInputDualShockTouchpadTwo API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputDualShockTouchpadButton API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern GCInputAxisName GCInputSteeringWheel API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputElementName GCInputShifter API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputPedalAccelerator API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputPedalBrake API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputPedalClutch API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputLeftPaddle API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputRightPaddle API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputArcadeButtonName(NSInteger row, NSInteger column) __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
__attribute__((visibility("default"))) extern GCInputButtonName GCInputStylusTip API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputStylusPrimaryButton API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);
__attribute__((visibility("default"))) extern GCInputButtonName GCInputStylusSecondaryButton API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);

#ifdef __cplusplus
}
#endif
