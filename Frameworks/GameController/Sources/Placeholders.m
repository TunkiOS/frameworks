// Placeholder bodies for what GameController declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GameController/GameController.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GameController: %s is not implemented\n", name);
    abort();
}

BOOL GCExtendedGamepadSnapShotDataV100FromNSData(GCExtendedGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) { Stop(__func__); }
BOOL GCExtendedGamepadSnapshotDataFromNSData(GCExtendedGamepadSnapshotData * _Nullable snapshotData, NSData * _Nullable data) { Stop(__func__); }
BOOL GCGamepadSnapShotDataV100FromNSData(GCGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) { Stop(__func__); }
GCInputButtonName GCInputArcadeButtonName(NSInteger row, NSInteger column) { Stop(__func__); }
GCInputButtonName GCInputBackLeftButton(NSInteger position) { Stop(__func__); }
GCInputButtonName GCInputBackRightButton(NSInteger position) { Stop(__func__); }
BOOL GCMicroGamepadSnapShotDataV100FromNSData(GCMicroGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) { Stop(__func__); }
BOOL GCMicroGamepadSnapshotDataFromNSData(GCMicroGamepadSnapshotData * _Nullable snapshotData, NSData * _Nullable data) { Stop(__func__); }
NSData * _Nullable NSDataFromGCExtendedGamepadSnapShotDataV100(GCExtendedGamepadSnapShotDataV100 * _Nullable snapshotData) { Stop(__func__); }
NSData * _Nullable NSDataFromGCExtendedGamepadSnapshotData(GCExtendedGamepadSnapshotData * _Nullable snapshotData) { Stop(__func__); }
NSData * _Nullable NSDataFromGCGamepadSnapShotDataV100(GCGamepadSnapShotDataV100 * _Nullable snapshotData) { Stop(__func__); }
NSData * _Nullable NSDataFromGCMicroGamepadSnapShotDataV100(GCMicroGamepadSnapShotDataV100 * _Nullable snapshotData) { Stop(__func__); }
NSData * _Nullable NSDataFromGCMicroGamepadSnapshotData(GCMicroGamepadSnapshotData * _Nullable snapshotData) { Stop(__func__); }
NSString * _Nonnull NSStringFromGCPoint2(GCPoint2 point) { Stop(__func__); }

@implementation GCColor
- (nonnull instancetype)initWithRed:(float)red green:(float)green blue:(float)blue { Stop(__func__); }
- (float)red { Stop(__func__); }
- (float)green { Stop(__func__); }
- (float)blue { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GCController
+ (nonnull NSArray<GCController *> *)controllers { Stop(__func__); }
+ (GCController *)current { Stop(__func__); }
- (void (^)(GCController * _Nonnull))controllerPausedHandler { Stop(__func__); }
- (void)setControllerPausedHandler:(void (^)(GCController * _Nonnull))value { Stop(__func__); }
+ (BOOL)shouldMonitorBackgroundEvents { Stop(__func__); }
+ (void)setShouldMonitorBackgroundEvents:(BOOL)value { Stop(__func__); }
- (BOOL)isAttachedToDevice { Stop(__func__); }
- (GCControllerPlayerIndex)playerIndex { Stop(__func__); }
- (void)setPlayerIndex:(GCControllerPlayerIndex)value { Stop(__func__); }
- (GCControllerLiveInput *)input { Stop(__func__); }
- (GCDeviceBattery *)battery { Stop(__func__); }
- (GCPhysicalInputProfile *)physicalInputProfile { Stop(__func__); }
- (GCGamepad *)gamepad { Stop(__func__); }
- (GCMicroGamepad *)microGamepad { Stop(__func__); }
- (GCExtendedGamepad *)extendedGamepad { Stop(__func__); }
- (GCMotion *)motion { Stop(__func__); }
- (GCDeviceLight *)light { Stop(__func__); }
- (GCDeviceHaptics *)haptics { Stop(__func__); }
+ (BOOL)supportsHIDDevice:(nonnull IOHIDDeviceRef)device { Stop(__func__); }
- (BOOL)isSnapshot { Stop(__func__); }
- (nonnull GCController *)capture { Stop(__func__); }
+ (nonnull GCController *)controllerWithMicroGamepad { Stop(__func__); }
+ (nonnull GCController *)controllerWithExtendedGamepad { Stop(__func__); }
+ (void)startWirelessControllerDiscoveryWithCompletionHandler:(nullable void (^)(void))completionHandler { Stop(__func__); }
+ (void)stopWirelessControllerDiscovery { Stop(__func__); }
- (dispatch_queue_t)handlerQueue { Stop(__func__); }
- (void)setHandlerQueue:(dispatch_queue_t)value { Stop(__func__); }
- (NSString *)vendorName { Stop(__func__); }
- (NSString *)productCategory { Stop(__func__); }
@end

@implementation GCControllerAxisInput
- (GCControllerAxisValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCControllerAxisValueChangedHandler)value { Stop(__func__); }
- (float)value { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
@end

@implementation GCControllerButtonInput
- (GCControllerButtonValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCControllerButtonValueChangedHandler)value { Stop(__func__); }
- (GCControllerButtonValueChangedHandler)pressedChangedHandler { Stop(__func__); }
- (void)setPressedChangedHandler:(GCControllerButtonValueChangedHandler)value { Stop(__func__); }
- (GCControllerButtonTouchedChangedHandler)touchedChangedHandler { Stop(__func__); }
- (void)setTouchedChangedHandler:(GCControllerButtonTouchedChangedHandler)value { Stop(__func__); }
- (float)value { Stop(__func__); }
- (BOOL)isPressed { Stop(__func__); }
- (BOOL)isTouched { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
@end

@implementation GCControllerDirectionPad
- (GCControllerDirectionPadValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCControllerDirectionPadValueChangedHandler)value { Stop(__func__); }
- (GCControllerAxisInput *)xAxis { Stop(__func__); }
- (GCControllerAxisInput *)yAxis { Stop(__func__); }
- (GCControllerButtonInput *)up { Stop(__func__); }
- (GCControllerButtonInput *)down { Stop(__func__); }
- (GCControllerButtonInput *)left { Stop(__func__); }
- (GCControllerButtonInput *)right { Stop(__func__); }
- (void)setValueForXAxis:(float)xAxis yAxis:(float)yAxis { Stop(__func__); }
@end

@implementation GCControllerElement
- (GCControllerElement *)collection { Stop(__func__); }
- (BOOL)isAnalog { Stop(__func__); }
- (NSString *)sfSymbolsName { Stop(__func__); }
- (void)setSfSymbolsName:(NSString *)value { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (void)setLocalizedName:(NSString *)value { Stop(__func__); }
- (NSString *)unmappedSfSymbolsName { Stop(__func__); }
- (void)setUnmappedSfSymbolsName:(NSString *)value { Stop(__func__); }
- (NSString *)unmappedLocalizedName { Stop(__func__); }
- (void)setUnmappedLocalizedName:(NSString *)value { Stop(__func__); }
- (NSSet<NSString *> *)aliases { Stop(__func__); }
- (BOOL)isBoundToSystemGesture { Stop(__func__); }
- (GCSystemGestureState)preferredSystemGestureState { Stop(__func__); }
- (void)setPreferredSystemGestureState:(GCSystemGestureState)value { Stop(__func__); }
@end

@implementation GCControllerHomeButtonSettingsManager
- (nonnull instancetype)initWithQueue:(nullable dispatch_queue_t)queue { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (GCControllerHomeButtonSettingsDidChangeHandler)settingsDidChangeHandler { Stop(__func__); }
- (void)setSettingsDidChangeHandler:(GCControllerHomeButtonSettingsDidChangeHandler)value { Stop(__func__); }
- (BOOL)openControllerHomeButtonSettingsForActivity:(GCControllerHomeButtonSettingsCustomizationActivity)activity error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemAction:(GCControllerHomeButtonSettingCustomizationStatus * _Nullable)customization withError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemActionWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppAction:(GCControllerHomeButtonSettingCustomizationStatus * _Nullable)customization withError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppActionWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation GCControllerInputState
- (id<GCDevice>)device { Stop(__func__); }
- (NSTimeInterval)lastEventTimestamp { Stop(__func__); }
- (NSTimeInterval)lastEventLatency { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCPhysicalInputElementName> *,id<GCPhysicalInputElement>> *)elements { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCButtonElementName> *,id<GCButtonElement>> *)buttons { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCAxisElementName> *,id<GCAxisElement>> *)axes { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCSwitchElementName> *,id<GCSwitchElement>> *)switches { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCDirectionPadElementName> *,id<GCDirectionPadElement>> *)dpads { Stop(__func__); }
- (__kindof id<GCPhysicalInputElement> _Nullable)objectForKeyedSubscript:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation GCControllerLiveInput
- (GCControllerLiveInput *)unmappedInput { Stop(__func__); }
- (nonnull GCControllerInputState *)capture { Stop(__func__); }
- (nullable GCControllerInputState<GCDevicePhysicalInputStateDiff> *)nextInputState { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
- (void)setQueue:(dispatch_queue_t)value { Stop(__func__); }
- (void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull __strong, __kindof id<GCPhysicalInputElement> _Nonnull))elementValueDidChangeHandler { Stop(__func__); }
- (void)setElementValueDidChangeHandler:(void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull __strong, __kindof id<GCPhysicalInputElement> _Nonnull))value { Stop(__func__); }
- (void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull))inputStateAvailableHandler { Stop(__func__); }
- (void)setInputStateAvailableHandler:(void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull))value { Stop(__func__); }
- (NSInteger)inputStateQueueDepth { Stop(__func__); }
- (void)setInputStateQueueDepth:(NSInteger)value { Stop(__func__); }
@end

@implementation GCControllerTouchpad
- (GCControllerButtonInput *)button { Stop(__func__); }
- (GCControllerTouchpadHandler)touchDown { Stop(__func__); }
- (void)setTouchDown:(GCControllerTouchpadHandler)value { Stop(__func__); }
- (GCControllerTouchpadHandler)touchMoved { Stop(__func__); }
- (void)setTouchMoved:(GCControllerTouchpadHandler)value { Stop(__func__); }
- (GCControllerTouchpadHandler)touchUp { Stop(__func__); }
- (void)setTouchUp:(GCControllerTouchpadHandler)value { Stop(__func__); }
- (GCControllerDirectionPad *)touchSurface { Stop(__func__); }
- (GCTouchState)touchState { Stop(__func__); }
- (BOOL)reportsAbsoluteTouchSurfaceValues { Stop(__func__); }
- (void)setReportsAbsoluteTouchSurfaceValues:(BOOL)value { Stop(__func__); }
- (void)setValueForXAxis:(float)xAxis yAxis:(float)yAxis touchDown:(BOOL)touchDown buttonValue:(float)buttonValue { Stop(__func__); }
@end

@implementation GCDeviceBattery
- (float)batteryLevel { Stop(__func__); }
- (GCDeviceBatteryState)batteryState { Stop(__func__); }
@end

@implementation GCDeviceCursor
@end

@implementation GCDeviceHaptics
- (NSSet<GCHapticsLocality> *)supportedLocalities { Stop(__func__); }
- (nullable CHHapticEngine *)createEngineWithLocality:(nonnull GCHapticsLocality)locality { Stop(__func__); }
@end

@implementation GCDeviceLight
- (GCColor *)color { Stop(__func__); }
- (void)setColor:(GCColor *)value { Stop(__func__); }
@end

@implementation GCDirectionalGamepad
@end

@implementation GCDualSenseAdaptiveTrigger
- (GCDualSenseAdaptiveTriggerMode)mode { Stop(__func__); }
- (GCDualSenseAdaptiveTriggerStatus)status { Stop(__func__); }
- (float)armPosition { Stop(__func__); }
- (void)setModeSlopeFeedbackWithStartPosition:(float)startPosition endPosition:(float)endPosition startStrength:(float)startStrength endStrength:(float)endStrength { Stop(__func__); }
- (void)setModeFeedbackWithStartPosition:(float)startPosition resistiveStrength:(float)resistiveStrength { Stop(__func__); }
- (void)setModeFeedbackWithResistiveStrengths:(GCDualSenseAdaptiveTriggerPositionalResistiveStrengths)positionalResistiveStrengths { Stop(__func__); }
- (void)setModeWeaponWithStartPosition:(float)startPosition endPosition:(float)endPosition resistiveStrength:(float)resistiveStrength { Stop(__func__); }
- (void)setModeVibrationWithStartPosition:(float)startPosition amplitude:(float)amplitude frequency:(float)frequency { Stop(__func__); }
- (void)setModeVibrationWithAmplitudes:(GCDualSenseAdaptiveTriggerPositionalAmplitudes)positionalAmplitudes frequency:(float)frequency { Stop(__func__); }
- (void)setModeOff { Stop(__func__); }
@end

@implementation GCDualSenseGamepad
- (GCControllerButtonInput *)touchpadButton { Stop(__func__); }
- (GCControllerDirectionPad *)touchpadPrimary { Stop(__func__); }
- (GCControllerDirectionPad *)touchpadSecondary { Stop(__func__); }
- (GCDualSenseAdaptiveTrigger *)leftTrigger { Stop(__func__); }
- (GCDualSenseAdaptiveTrigger *)rightTrigger { Stop(__func__); }
@end

@implementation GCDualShockGamepad
- (GCControllerButtonInput *)touchpadButton { Stop(__func__); }
- (GCControllerDirectionPad *)touchpadPrimary { Stop(__func__); }
- (GCControllerDirectionPad *)touchpadSecondary { Stop(__func__); }
@end

@implementation GCEventViewController
- (BOOL)controllerUserInteractionEnabled { Stop(__func__); }
- (void)setControllerUserInteractionEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation GCExtendedGamepad
- (GCController *)controller { Stop(__func__); }
- (GCExtendedGamepadValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCExtendedGamepadValueChangedHandler)value { Stop(__func__); }
- (nonnull GCExtendedGamepadSnapshot *)saveSnapshot { Stop(__func__); }
- (GCControllerDirectionPad *)dpad { Stop(__func__); }
- (GCControllerButtonInput *)buttonA { Stop(__func__); }
- (GCControllerButtonInput *)buttonB { Stop(__func__); }
- (GCControllerButtonInput *)buttonX { Stop(__func__); }
- (GCControllerButtonInput *)buttonY { Stop(__func__); }
- (GCControllerButtonInput *)buttonMenu { Stop(__func__); }
- (GCControllerButtonInput *)buttonOptions { Stop(__func__); }
- (GCControllerButtonInput *)buttonHome { Stop(__func__); }
- (GCControllerDirectionPad *)leftThumbstick { Stop(__func__); }
- (GCControllerDirectionPad *)rightThumbstick { Stop(__func__); }
- (GCControllerButtonInput *)leftShoulder { Stop(__func__); }
- (GCControllerButtonInput *)rightShoulder { Stop(__func__); }
- (GCControllerButtonInput *)leftTrigger { Stop(__func__); }
- (GCControllerButtonInput *)rightTrigger { Stop(__func__); }
- (GCControllerButtonInput *)leftThumbstickButton { Stop(__func__); }
- (GCControllerButtonInput *)rightThumbstickButton { Stop(__func__); }
- (void)setStateFromExtendedGamepad:(nonnull GCExtendedGamepad *)extendedGamepad { Stop(__func__); }
@end

@implementation GCExtendedGamepadSnapshot
- (NSData *)snapshotData { Stop(__func__); }
- (void)setSnapshotData:(NSData *)value { Stop(__func__); }
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data { Stop(__func__); }
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data { Stop(__func__); }
@end

@implementation GCGamepad
- (GCController *)controller { Stop(__func__); }
- (GCGamepadValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCGamepadValueChangedHandler)value { Stop(__func__); }
- (nonnull GCGamepadSnapshot *)saveSnapshot { Stop(__func__); }
- (GCControllerDirectionPad *)dpad { Stop(__func__); }
- (GCControllerButtonInput *)buttonA { Stop(__func__); }
- (GCControllerButtonInput *)buttonB { Stop(__func__); }
- (GCControllerButtonInput *)buttonX { Stop(__func__); }
- (GCControllerButtonInput *)buttonY { Stop(__func__); }
- (GCControllerButtonInput *)leftShoulder { Stop(__func__); }
- (GCControllerButtonInput *)rightShoulder { Stop(__func__); }
@end

@implementation GCGamepadSnapshot
- (NSData *)snapshotData { Stop(__func__); }
- (void)setSnapshotData:(NSData *)value { Stop(__func__); }
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data { Stop(__func__); }
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data { Stop(__func__); }
@end

@implementation GCGearShifterElement
- (id<GCSwitchPositionInput>)patternInput { Stop(__func__); }
- (id<GCRelativeInput>)sequentialInput { Stop(__func__); }
- (NSSet<NSString *> *)aliases { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)sfSymbolsName { Stop(__func__); }
@end

@implementation GCKeyboard
- (GCKeyboardInput *)keyboardInput { Stop(__func__); }
+ (GCKeyboard *)coalescedKeyboard { Stop(__func__); }
- (dispatch_queue_t)handlerQueue { Stop(__func__); }
- (void)setHandlerQueue:(dispatch_queue_t)value { Stop(__func__); }
- (NSString *)vendorName { Stop(__func__); }
- (NSString *)productCategory { Stop(__func__); }
- (GCPhysicalInputProfile *)physicalInputProfile { Stop(__func__); }
@end

@implementation GCKeyboardInput
- (GCKeyboardValueChangedHandler)keyChangedHandler { Stop(__func__); }
- (void)setKeyChangedHandler:(GCKeyboardValueChangedHandler)value { Stop(__func__); }
- (BOOL)isAnyKeyPressed { Stop(__func__); }
- (GCControllerButtonInput * _Nullable)buttonForKeyCode:(GCKeyCode)code { Stop(__func__); }
@end

@implementation GCMicroGamepad
- (GCController *)controller { Stop(__func__); }
- (GCMicroGamepadValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCMicroGamepadValueChangedHandler)value { Stop(__func__); }
- (nonnull GCMicroGamepadSnapshot *)saveSnapshot { Stop(__func__); }
- (GCControllerDirectionPad *)dpad { Stop(__func__); }
- (GCControllerButtonInput *)buttonA { Stop(__func__); }
- (GCControllerButtonInput *)buttonX { Stop(__func__); }
- (GCControllerButtonInput *)buttonMenu { Stop(__func__); }
- (BOOL)reportsAbsoluteDpadValues { Stop(__func__); }
- (void)setReportsAbsoluteDpadValues:(BOOL)value { Stop(__func__); }
- (BOOL)allowsRotation { Stop(__func__); }
- (void)setAllowsRotation:(BOOL)value { Stop(__func__); }
- (void)setStateFromMicroGamepad:(nonnull GCMicroGamepad *)microGamepad { Stop(__func__); }
@end

@implementation GCMicroGamepadSnapshot
- (NSData *)snapshotData { Stop(__func__); }
- (void)setSnapshotData:(NSData *)value { Stop(__func__); }
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data { Stop(__func__); }
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data { Stop(__func__); }
@end

@implementation GCMotion
- (GCController *)controller { Stop(__func__); }
- (GCMotionValueChangedHandler)valueChangedHandler { Stop(__func__); }
- (void)setValueChangedHandler:(GCMotionValueChangedHandler)value { Stop(__func__); }
- (BOOL)sensorsRequireManualActivation { Stop(__func__); }
- (BOOL)sensorsActive { Stop(__func__); }
- (void)setSensorsActive:(BOOL)value { Stop(__func__); }
- (BOOL)hasGravityAndUserAcceleration { Stop(__func__); }
- (GCAcceleration)gravity { Stop(__func__); }
- (GCAcceleration)userAcceleration { Stop(__func__); }
- (GCAcceleration)acceleration { Stop(__func__); }
- (BOOL)hasAttitudeAndRotationRate { Stop(__func__); }
- (BOOL)hasAttitude { Stop(__func__); }
- (BOOL)hasRotationRate { Stop(__func__); }
- (GCQuaternion)attitude { Stop(__func__); }
- (GCRotationRate)rotationRate { Stop(__func__); }
- (void)setGravity:(GCAcceleration)gravity { Stop(__func__); }
- (void)setUserAcceleration:(GCAcceleration)userAcceleration { Stop(__func__); }
- (void)setAcceleration:(GCAcceleration)acceleration { Stop(__func__); }
- (void)setAttitude:(GCQuaternion)attitude { Stop(__func__); }
- (void)setRotationRate:(GCRotationRate)rotationRate { Stop(__func__); }
- (void)setStateFromMotion:(nonnull GCMotion *)motion { Stop(__func__); }
@end

@implementation GCMouse
- (GCMouseInput *)mouseInput { Stop(__func__); }
+ (GCMouse *)current { Stop(__func__); }
+ (nonnull NSArray<GCMouse *> *)mice { Stop(__func__); }
- (dispatch_queue_t)handlerQueue { Stop(__func__); }
- (void)setHandlerQueue:(dispatch_queue_t)value { Stop(__func__); }
- (NSString *)vendorName { Stop(__func__); }
- (NSString *)productCategory { Stop(__func__); }
- (GCPhysicalInputProfile *)physicalInputProfile { Stop(__func__); }
@end

@implementation GCMouseInput
- (GCMouseMoved)mouseMovedHandler { Stop(__func__); }
- (void)setMouseMovedHandler:(GCMouseMoved)value { Stop(__func__); }
- (GCDeviceCursor *)scroll { Stop(__func__); }
- (GCControllerButtonInput *)leftButton { Stop(__func__); }
- (GCControllerButtonInput *)rightButton { Stop(__func__); }
- (GCControllerButtonInput *)middleButton { Stop(__func__); }
- (NSArray<GCControllerButtonInput *> *)auxiliaryButtons { Stop(__func__); }
@end

@implementation GCPhysicalInputElementCollection
- (NSUInteger)count { Stop(__func__); }
- (id _Nullable)elementForAlias:(nonnull id)alias { Stop(__func__); }
- (id _Nullable)objectForKeyedSubscript:(nonnull id)key { Stop(__func__); }
- (nonnull NSEnumerator<id> *)elementEnumerator { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation GCPhysicalInputProfile
- (id<GCDevice>)device { Stop(__func__); }
- (NSTimeInterval)lastEventTimestamp { Stop(__func__); }
- (BOOL)hasRemappedElements { Stop(__func__); }
- (void (^)(__kindof GCPhysicalInputProfile * _Nonnull __strong, GCControllerElement * _Nonnull))valueDidChangeHandler { Stop(__func__); }
- (void)setValueDidChangeHandler:(void (^)(__kindof GCPhysicalInputProfile * _Nonnull __strong, GCControllerElement * _Nonnull))value { Stop(__func__); }
- (NSDictionary<NSString *,GCControllerElement *> *)elements { Stop(__func__); }
- (NSDictionary<NSString *,GCControllerButtonInput *> *)buttons { Stop(__func__); }
- (NSDictionary<NSString *,GCControllerAxisInput *> *)axes { Stop(__func__); }
- (NSDictionary<NSString *,GCControllerDirectionPad *> *)dpads { Stop(__func__); }
- (NSDictionary<NSString *,GCControllerTouchpad *> *)touchpads { Stop(__func__); }
- (NSSet<GCControllerElement *> *)allElements { Stop(__func__); }
- (NSSet<GCControllerButtonInput *> *)allButtons { Stop(__func__); }
- (NSSet<GCControllerAxisInput *> *)allAxes { Stop(__func__); }
- (NSSet<GCControllerDirectionPad *> *)allDpads { Stop(__func__); }
- (NSSet<GCControllerTouchpad *> *)allTouchpads { Stop(__func__); }
- (__kindof GCControllerElement * _Nullable)objectForKeyedSubscript:(nonnull NSString *)key { Stop(__func__); }
- (nonnull instancetype)capture { Stop(__func__); }
- (void)setStateFromPhysicalInput:(nonnull GCPhysicalInputProfile *)physicalInput { Stop(__func__); }
- (nonnull NSString *)mappedElementAliasForPhysicalInputName:(nonnull NSString *)inputName { Stop(__func__); }
- (nonnull NSSet<NSString *> *)mappedPhysicalInputNamesForElementAlias:(nonnull NSString *)elementAlias { Stop(__func__); }
@end

@implementation GCRacingWheel
+ (NSSet<GCRacingWheel *> *)connectedRacingWheels { Stop(__func__); }
- (BOOL)acquireDeviceWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)relinquishDevice { Stop(__func__); }
- (BOOL)isAcquired { Stop(__func__); }
- (GCRacingWheelInput *)wheelInput { Stop(__func__); }
- (BOOL)isSnapshot { Stop(__func__); }
- (nonnull GCRacingWheel *)capture { Stop(__func__); }
- (dispatch_queue_t)handlerQueue { Stop(__func__); }
- (void)setHandlerQueue:(dispatch_queue_t)value { Stop(__func__); }
- (NSString *)vendorName { Stop(__func__); }
- (NSString *)productCategory { Stop(__func__); }
- (GCPhysicalInputProfile *)physicalInputProfile { Stop(__func__); }
@end

@implementation GCRacingWheelInput
- (nonnull GCRacingWheelInputState *)capture { Stop(__func__); }
- (nullable GCRacingWheelInputState<GCDevicePhysicalInputStateDiff> *)nextInputState { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
- (void)setQueue:(dispatch_queue_t)value { Stop(__func__); }
- (void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull __strong, __kindof id<GCPhysicalInputElement> _Nonnull))elementValueDidChangeHandler { Stop(__func__); }
- (void)setElementValueDidChangeHandler:(void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull __strong, __kindof id<GCPhysicalInputElement> _Nonnull))value { Stop(__func__); }
- (void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull))inputStateAvailableHandler { Stop(__func__); }
- (void)setInputStateAvailableHandler:(void (^)(__kindof id<GCDevicePhysicalInput> _Nonnull))value { Stop(__func__); }
- (NSInteger)inputStateQueueDepth { Stop(__func__); }
- (void)setInputStateQueueDepth:(NSInteger)value { Stop(__func__); }
@end

@implementation GCRacingWheelInputState
- (GCSteeringWheelElement *)wheel { Stop(__func__); }
- (id<GCButtonElement>)acceleratorPedal { Stop(__func__); }
- (id<GCButtonElement>)brakePedal { Stop(__func__); }
- (id<GCButtonElement>)clutchPedal { Stop(__func__); }
- (GCGearShifterElement *)shifter { Stop(__func__); }
- (id<GCDevice>)device { Stop(__func__); }
- (NSTimeInterval)lastEventTimestamp { Stop(__func__); }
- (NSTimeInterval)lastEventLatency { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCPhysicalInputElementName> *,id<GCPhysicalInputElement>> *)elements { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCButtonElementName> *,id<GCButtonElement>> *)buttons { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCAxisElementName> *,id<GCAxisElement>> *)axes { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCSwitchElementName> *,id<GCSwitchElement>> *)switches { Stop(__func__); }
- (GCPhysicalInputElementCollection<NSString<GCDirectionPadElementName> *,id<GCDirectionPadElement>> *)dpads { Stop(__func__); }
- (__kindof id<GCPhysicalInputElement> _Nullable)objectForKeyedSubscript:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation GCSteeringWheelElement
- (float)maximumDegreesOfRotation { Stop(__func__); }
- (NSSet<NSString *> *)aliases { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)sfSymbolsName { Stop(__func__); }
- (id<GCAxisInput>)absoluteInput { Stop(__func__); }
- (id<GCRelativeInput>)relativeInput { Stop(__func__); }
@end

@implementation GCXboxGamepad
- (GCControllerButtonInput *)paddleButton1 { Stop(__func__); }
- (GCControllerButtonInput *)paddleButton2 { Stop(__func__); }
- (GCControllerButtonInput *)paddleButton3 { Stop(__func__); }
- (GCControllerButtonInput *)paddleButton4 { Stop(__func__); }
- (GCControllerButtonInput *)buttonShare { Stop(__func__); }
@end

@implementation NSValue (GameControllerPlaceholders)
+ (nonnull instancetype)valueWithGCPoint2:(GCPoint2)point { Stop(__func__); }
- (GCPoint2)GCPoint2Value { Stop(__func__); }
@end
