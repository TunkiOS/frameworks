#import "Internal.h"

@implementation GCColor
@synthesize red = _red, green = _green, blue = _blue;
- (instancetype)initWithRed:(float)red green:(float)green blue:(float)blue {
    if ((self = [super init])) {
        _red = red;
        _green = green;
        _blue = blue;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[GCColor alloc] initWithRed:_red green:_green blue:_blue]; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeFloat:_red forKey:@"red"];
    [coder encodeFloat:_green forKey:@"green"];
    [coder encodeFloat:_blue forKey:@"blue"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithRed:[coder decodeFloatForKey:@"red"] green:[coder decodeFloatForKey:@"green"] blue:[coder decodeFloatForKey:@"blue"]];
}
- (NSString *)description { return [NSString stringWithFormat:@"<GCColor r=%f g=%f b=%f>", _red, _green, _blue]; }
@end

@implementation GCMotion {
    BOOL _isInactive;
}
@synthesize gravity = _gravity, userAcceleration = _userAcceleration, acceleration = _acceleration;
@synthesize attitude = _attitude, rotationRate = _rotationRate;
// QUIRK: the motion of a controller that a program makes begins with gravity pulling down, and says that it has none of the
// readings, even once they are set; `acceleration` isn't the sum of the other two. Observed on macOS 27.0 with
// `controllerWithExtendedGamepad`, and pinned by the public tests ("motion").
- (instancetype)init {
    if ((self = [super init])) _gravity = (GCAcceleration){0, 0, -1};
    return self;
}
- (GCController *)controller { return _controller; }
- (BOOL)sensorsRequireManualActivation { return NO; }
- (BOOL)sensorsActive { return !_isInactive; }
- (void)setSensorsActive:(BOOL)value { _isInactive = !value; }
- (BOOL)hasGravityAndUserAcceleration { return NO; }
- (BOOL)hasAttitudeAndRotationRate { return NO; }
- (BOOL)hasAttitude { return NO; }
- (BOOL)hasRotationRate { return NO; }
- (void)setGravity:(GCAcceleration)gravity { _gravity = gravity; }
- (void)setUserAcceleration:(GCAcceleration)acceleration { _userAcceleration = acceleration; }
- (void)setAcceleration:(GCAcceleration)acceleration { _acceleration = acceleration; }
- (void)setAttitude:(GCQuaternion)attitude { _attitude = attitude; }
- (void)setRotationRate:(GCRotationRate)rate { _rotationRate = rate; }
- (void)setStateFromMotion:(GCMotion *)motion {
    if (!motion) return;
    _gravity = motion.gravity;
    _userAcceleration = motion.userAcceleration;
    _acceleration = motion.acceleration;
    _attitude = motion.attitude;
    _rotationRate = motion.rotationRate;
}
@end

// The platform reports no battery, light or motor of a gamepad that these could stand for, so that no controller has them.

@implementation GCDeviceBattery
- (float)batteryLevel { return 0; }
- (GCDeviceBatteryState)batteryState { return GCDeviceBatteryStateUnknown; }
@end

@implementation GCDeviceLight
@end

@implementation GCDeviceHaptics
- (NSSet<GCHapticsLocality> *)supportedLocalities { return [NSSet set]; }
- (CHHapticEngine *)createEngineWithLocality:(GCHapticsLocality)locality { return nil; }
@end

// Neither does it report keyboards, mice and racing wheels apart from the windows that get their events: none is connected.

@implementation GCKeyboard {
    GCKeyboardInput *_input;
}
@synthesize handlerQueue = _handlerQueue;
+ (GCKeyboard *)coalescedKeyboard { return nil; }
- (instancetype)init {
    if ((self = [super init])) {
        _handlerQueue = dispatch_get_main_queue();
        _input = [GCKeyboardInput new];
        _input.device = self;
    }
    return self;
}
- (GCKeyboardInput *)keyboardInput { return _input; }
- (GCPhysicalInputProfile *)physicalInputProfile { return _input; }
- (NSString *)vendorName { return @"Generic Keyboard"; }
- (NSString *)productCategory { return GCProductCategoryKeyboard; }
@end

@implementation GCKeyboardInput
- (BOOL)isAnyKeyPressed { return NO; }
- (GCControllerButtonInput *)buttonForKeyCode:(GCKeyCode)code { return nil; }
@end

@implementation GCMouse {
    GCMouseInput *_input;
}
@synthesize handlerQueue = _handlerQueue;
+ (GCMouse *)current { return nil; }
+ (NSArray<GCMouse *> *)mice { return @[]; }
- (instancetype)init {
    if ((self = [super init])) {
        _handlerQueue = dispatch_get_main_queue();
        _input = [GCMouseInput new];
        _input.device = self;
    }
    return self;
}
- (GCMouseInput *)mouseInput { return _input; }
- (GCPhysicalInputProfile *)physicalInputProfile { return _input; }
- (NSString *)vendorName { return @"Generic Mouse"; }
- (NSString *)productCategory { return GCProductCategoryMouse; }
@end

@implementation GCMouseInput {
    GCDeviceCursor *_scroll;
    GCControllerButtonInput *_leftButton;
}
- (instancetype)init {
    if ((self = [super init])) {
        _scroll = [GCDeviceCursor new];
        _leftButton = [GCControllerButtonInput new];
    }
    return self;
}
- (GCDeviceCursor *)scroll { return _scroll; }
- (GCControllerButtonInput *)leftButton { return _leftButton; }
- (GCControllerButtonInput *)rightButton { return nil; }
- (GCControllerButtonInput *)middleButton { return nil; }
- (NSArray<GCControllerButtonInput *> *)auxiliaryButtons { return nil; }
@end

@implementation GCSteeringWheelElement
- (float)maximumDegreesOfRotation { return 0; }
- (NSSet<NSString *> *)aliases { return [NSSet setWithObject:GCInputSteeringWheel]; }
- (NSString *)localizedName { return nil; }
- (NSString *)sfSymbolsName { return nil; }
- (id<GCAxisInput>)absoluteInput { return nil; }
- (id<GCRelativeInput>)relativeInput { return nil; }
@end

@implementation GCGearShifterElement
- (id<GCSwitchPositionInput>)patternInput { return nil; }
- (id<GCRelativeInput>)sequentialInput { return nil; }
- (NSSet<NSString *> *)aliases { return [NSSet setWithObject:GCInputShifter]; }
- (NSString *)localizedName { return nil; }
- (NSString *)sfSymbolsName { return nil; }
@end

@implementation GCRacingWheelInputState {
    GCSteeringWheelElement *_wheel;
    GCPhysicalInputElementCollection *_none;
    @package
    __weak id<GCDevice> _device;
}
- (instancetype)init {
    if ((self = [super init])) {
        _wheel = [[GCSteeringWheelElement class] new];
        _none = [[GCPhysicalInputElementCollection alloc] initWithElements:@[]];
    }
    return self;
}
- (GCSteeringWheelElement *)wheel { return _wheel; }
- (id<GCButtonElement>)acceleratorPedal { return nil; }
- (id<GCButtonElement>)brakePedal { return nil; }
- (id<GCButtonElement>)clutchPedal { return nil; }
- (GCGearShifterElement *)shifter { return nil; }
- (id<GCDevice>)device { return _device; }
- (NSTimeInterval)lastEventTimestamp { return 0; }
- (NSTimeInterval)lastEventLatency { return 0; }
- (GCPhysicalInputElementCollection *)elements { return _none; }
- (GCPhysicalInputElementCollection *)buttons { return _none; }
- (GCPhysicalInputElementCollection *)axes { return _none; }
- (GCPhysicalInputElementCollection *)switches { return _none; }
- (GCPhysicalInputElementCollection *)dpads { return _none; }
- (id)objectForKeyedSubscript:(NSString *)key { return nil; }
@end

@implementation GCRacingWheelInput
@synthesize queue = _queue, elementValueDidChangeHandler = _elementValueDidChangeHandler;
@synthesize inputStateAvailableHandler = _inputStateAvailableHandler, inputStateQueueDepth = _inputStateQueueDepth;
- (GCRacingWheelInputState *)capture { return [GCRacingWheelInputState new]; }
- (GCRacingWheelInputState<GCDevicePhysicalInputStateDiff> *)nextInputState { return nil; }
@end

@implementation GCRacingWheel {
    GCRacingWheelInput *_input;
}
@synthesize handlerQueue = _handlerQueue;
+ (NSSet<GCRacingWheel *> *)connectedRacingWheels { return [NSSet set]; }
- (BOOL)acquireDeviceWithError:(NSError **)error {
    if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil];
    return NO;
}
- (void)relinquishDevice {}
- (BOOL)isAcquired { return NO; }
- (GCRacingWheelInput *)wheelInput {
    @synchronized(self) {
        if (!_input) _input = [GCRacingWheelInput new];
        return _input;
    }
}
- (BOOL)isSnapshot { return YES; }
- (GCRacingWheel *)capture { return [[GCRacingWheel class] new]; }
- (NSString *)vendorName { return nil; }
- (NSString *)productCategory { return @"Racing Wheel"; }
- (GCPhysicalInputProfile *)physicalInputProfile { return [GCPhysicalInputProfile new]; }
@end

@implementation GCControllerHomeButtonSettingsManager
- (instancetype)initWithQueue:(dispatch_queue_t)queue { return [super init]; }
- (instancetype)init { return [self initWithQueue:nil]; }
// There are no settings to open or to read.
static BOOL NoSettings(NSError **error) {
    if (error) *error = [NSError errorWithDomain:@"GCControllerHomeButtonSettings" code:0 userInfo:@{
        NSLocalizedDescriptionKey: @"Unable to retrieve settings for the current application."
    }];
    return NO;
}
- (BOOL)openControllerHomeButtonSettingsForActivity:(GCControllerHomeButtonSettingsCustomizationActivity)activity error:(NSError **)error {
    return NoSettings(error);
}
// QUIRK: for a program without settings, the system's action is another one, by default, and the program's is unavailable, with
// an error. Observed on macOS 27.0 with a command-line program, and pinned by the public tests ("home button").
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemAction:(GCControllerHomeButtonSettingCustomizationStatus *)status
                                                                        withError:(NSError **)error {
    if (status) *status = GCControllerHomeButtonSettingCustomizationDefault;
    return GCControllerHomeButtonSettingSystemActionOther;
}
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemActionWithError:(NSError **)error {
    return [self readControllerHomeButtonSystemAction:NULL withError:error];
}
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppAction:(GCControllerHomeButtonSettingCustomizationStatus *)status
                                                                      withError:(NSError **)error {
    NoSettings(error);
    return GCControllerHomeButtonSettingInAppActionUnavailable;
}
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppActionWithError:(NSError **)error {
    return [self readControllerHomeButtonInAppAction:NULL withError:error];
}
@end

// Gamepads never drive the user interface here, so that there is nothing to hold back.
@implementation GCEventViewController
@end
