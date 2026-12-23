#import "Internal.h"

@implementation GCPhysicalInputProfile {
    NSDictionary *_elements, *_buttons, *_axes, *_dpads;
}
+ (GCLayout)layout { return GCLayoutEmpty; }
- (instancetype)init { return [self initWithModel:GCModelCreate(self.class.layout) device:nil]; }
- (instancetype)initWithModel:(id)model device:(id<GCDevice>)device {
    if ((self = [super init])) {
        _model = model;
        _device = device;
        NSArray<Class> *classes = @[GCControllerButtonInput.class, GCControllerAxisInput.class, GCControllerDirectionPad.class];
        NSMutableArray<GCControllerElement *> *list = [NSMutableArray new];
        NSArray<NSMutableDictionary *> *kinds = @[[NSMutableDictionary new], [NSMutableDictionary new], [NSMutableDictionary new]];
        NSMutableDictionary *all = [NSMutableDictionary new];
        NSInteger count = GCModelCount(model);
        for (NSInteger i = 0; i < count; i++) {
            GCElementKind kind = GCModelKind(model, i);
            GCControllerElement *element = [classes[(NSUInteger)kind] new];
            NSInteger parent = GCModelParent(model, i);
            [element setModel:model index:i collection:parent < 0 ? nil : list[(NSUInteger)parent] profile:self];
            [list addObject:element];
            for (NSString *name in GCModelNames(model, i)) all[name] = kinds[(NSUInteger)kind][name] = element;
        }
        // A pad is followed by its two axes and its four buttons.
        for (GCControllerElement *element in list) {
            if ([element isKindOfClass:GCControllerDirectionPad.class])
                ((GCControllerDirectionPad *)element)->_parts = [list subarrayWithRange:NSMakeRange((NSUInteger)element->_index + 1, 6)];
        }
        _list = [list copy];
        _elements = [all copy];
        _buttons = [kinds[GCElementButton] copy];
        _axes = [kinds[GCElementAxis] copy];
        _dpads = [kinds[GCElementPad] copy];
    }
    return self;
}
- (NSTimeInterval)lastEventTimestamp { return GCModelLastTime(_model); }
- (BOOL)hasRemappedElements { return NO; }
- (NSDictionary<NSString *, GCControllerElement *> *)elements { return _elements; }
- (NSDictionary<NSString *, GCControllerButtonInput *> *)buttons { return _buttons; }
- (NSDictionary<NSString *, GCControllerAxisInput *> *)axes { return _axes; }
- (NSDictionary<NSString *, GCControllerDirectionPad *> *)dpads { return _dpads; }
- (NSDictionary<NSString *, GCControllerTouchpad *> *)touchpads { return @{}; }
- (NSSet<GCControllerElement *> *)allElements { return [NSSet setWithArray:_list]; }
- (NSSet<GCControllerButtonInput *> *)allButtons { return [NSSet setWithArray:_buttons.allValues]; }
- (NSSet<GCControllerAxisInput *> *)allAxes { return [NSSet setWithArray:_axes.allValues]; }
- (NSSet<GCControllerDirectionPad *> *)allDpads { return [NSSet setWithArray:_dpads.allValues]; }
- (NSSet<GCControllerTouchpad *> *)allTouchpads { return [NSSet set]; }
- (GCControllerElement *)objectForKeyedSubscript:(NSString *)key { return key ? _elements[key] : nil; }
- (instancetype)capture { return [[self.class alloc] initWithModel:GCModelCopy(_model) device:nil]; }
- (void)setStateFromPhysicalInput:(GCPhysicalInputProfile *)other {
    if (_isLive || !other) return;
    GCModelTake(_model, other->_model, ^(NSInteger element, float x, float y, BOOL pressed, BOOL pressChanged) {
        [self->_list[(NSUInteger)element] reportX:x y:y pressed:pressed pressChanged:pressChanged];
    });
}
// Nobody can remap the elements here, so that every name stands for itself.
- (NSString *)mappedElementAliasForPhysicalInputName:(NSString *)name { return name; }
- (NSSet<NSString *> *)mappedPhysicalInputNamesForElementAlias:(NSString *)alias { return [NSSet setWithObject:alias]; }

- (void (^)(id, GCControllerElement *))changeHandler { return nil; }
- (NSArray<GCControllerElement *> *)read:(id)reading time:(NSTimeInterval)time {
    NSMutableOrderedSet<GCControllerElement *> *changed = [NSMutableOrderedSet new];
    GCModelRead(_model, reading, time, ^(NSInteger index, float x, float y, BOOL pressed, BOOL pressChanged) {
        GCControllerElement *element = self->_list[(NSUInteger)index];
        [element reportX:x y:y pressed:pressed pressChanged:pressChanged];
        [changed addObject:element.collection ?: element];
    });
    // The profile's handlers hear of a pad, not of its axes and buttons.
    void (^handler)(id, GCControllerElement *) = self.changeHandler, (^general)(id, GCControllerElement *) = self.valueDidChangeHandler;
    if (changed.count && (handler || general)) dispatch_async(self.device.handlerQueue ?: dispatch_get_main_queue(), ^{
        for (GCControllerElement *element in changed) {
            if (handler) handler(self, element);
            if (general) general(self, element);
        }
    });
    return changed.array;
}
- (NSString *)description {
    return [NSString stringWithFormat:@"%lu elements (%lu buttons, %lu axes, %lu dpads)", (unsigned long)_list.count,
            (unsigned long)self.allButtons.count, (unsigned long)_axes.count, (unsigned long)_dpads.count];
}
@end

#define BUTTON(property, name) - (GCControllerButtonInput *)property { return self.buttons[name]; }
#define PAD(property, name) - (GCControllerDirectionPad *)property { return self.dpads[name]; }
#define CONTROLLER - (GCController *)controller { id device = self.device; return [device isKindOfClass:GCController.class] ? device : nil; }

@implementation GCExtendedGamepad
+ (GCLayout)layout { return GCLayoutExtended; }
CONTROLLER
- (void (^)(id, GCControllerElement *))changeHandler { return (id)self.valueChangedHandler; }
- (GCExtendedGamepadSnapshot *)saveSnapshot {
    return [[GCExtendedGamepadSnapshot alloc] initWithSnapshotData:GCModelArchive(_model, GCArchiveExtended)];
}
PAD(dpad, @"Direction Pad")
BUTTON(buttonA, @"Button A")
BUTTON(buttonB, @"Button B")
BUTTON(buttonX, @"Button X")
BUTTON(buttonY, @"Button Y")
BUTTON(buttonMenu, @"Button Menu")
BUTTON(buttonOptions, @"Button Options")
BUTTON(buttonHome, @"Button Home")
PAD(leftThumbstick, @"Left Thumbstick")
PAD(rightThumbstick, @"Right Thumbstick")
BUTTON(leftShoulder, @"Left Shoulder")
BUTTON(rightShoulder, @"Right Shoulder")
BUTTON(leftTrigger, @"Left Trigger")
BUTTON(rightTrigger, @"Right Trigger")
BUTTON(leftThumbstickButton, @"Left Thumbstick Button")
BUTTON(rightThumbstickButton, @"Right Thumbstick Button")
- (void)setStateFromExtendedGamepad:(GCExtendedGamepad *)other { [self setStateFromPhysicalInput:other]; }

// QUIRK: a controller's `gamepad` and `microGamepad` are its extended gamepad, which therefore answers what a micro gamepad
// does: its pad reports absolute values and doesn't turn. Observed on macOS 27.0 with `controllerWithExtendedGamepad`, and
// pinned by the public tests ("profiles").
- (BOOL)reportsAbsoluteDpadValues { return YES; }
- (void)setReportsAbsoluteDpadValues:(BOOL)value {}
- (BOOL)allowsRotation { return NO; }
- (void)setAllowsRotation:(BOOL)value {}
- (void)setStateFromMicroGamepad:(GCMicroGamepad *)other { [self setStateFromPhysicalInput:other]; }
@end

@implementation GCXboxGamepad
BUTTON(paddleButton1, @"Paddle 1")
BUTTON(paddleButton2, @"Paddle 2")
BUTTON(paddleButton3, @"Paddle 3")
BUTTON(paddleButton4, @"Paddle 4")
BUTTON(buttonShare, @"Button Share")
@end

// The gamepads of the platform don't report the touchpads of these two, so that no controller has them as its profile.
@implementation GCDualShockGamepad
BUTTON(touchpadButton, @"Touchpad Button")
PAD(touchpadPrimary, @"Touchpad 1")
PAD(touchpadSecondary, @"Touchpad 2")
@end

@implementation GCDualSenseGamepad
@dynamic leftTrigger, rightTrigger;
BUTTON(touchpadButton, @"Touchpad Button")
PAD(touchpadPrimary, @"Touchpad 1")
PAD(touchpadSecondary, @"Touchpad 2")
@end

@implementation GCGamepad
+ (GCLayout)layout { return GCLayoutStandard; }
CONTROLLER
- (void (^)(id, GCControllerElement *))changeHandler { return (id)self.valueChangedHandler; }
- (GCGamepadSnapshot *)saveSnapshot { return [[GCGamepadSnapshot alloc] initWithSnapshotData:GCModelArchive(_model, GCArchiveStandard)]; }
PAD(dpad, @"Direction Pad")
BUTTON(buttonA, @"Button A")
BUTTON(buttonB, @"Button B")
BUTTON(buttonX, @"Button X")
BUTTON(buttonY, @"Button Y")
BUTTON(leftShoulder, @"Left Shoulder")
BUTTON(rightShoulder, @"Right Shoulder")
@end

@implementation GCMicroGamepad
+ (GCLayout)layout { return GCLayoutMicro; }
CONTROLLER
- (void (^)(id, GCControllerElement *))changeHandler { return (id)self.valueChangedHandler; }
- (GCMicroGamepadSnapshot *)saveSnapshot { return [[GCMicroGamepadSnapshot alloc] initWithSnapshotData:GCModelArchive(_model, GCArchiveMicro)]; }
PAD(dpad, @"Direction Pad")
BUTTON(buttonA, @"Button A")
BUTTON(buttonX, @"Button X")
BUTTON(buttonMenu, @"Button Menu")
- (void)setStateFromMicroGamepad:(GCMicroGamepad *)other { [self setStateFromPhysicalInput:other]; }
@end

@implementation GCDirectionalGamepad
@end

// QUIRK: the data of a snapshot stays what it was given when its elements are set. Observed on macOS 27.0 with `saveSnapshot`,
// and pinned by the public tests ("archives").
#define SNAPSHOT(format) \
    @synthesize snapshotData = _snapshotData; \
    - (instancetype)initWithSnapshotData:(NSData *)data { \
        if ((self = [super init])) self.snapshotData = data; \
        return self; \
    } \
    - (instancetype)initWithController:(GCController *)controller snapshotData:(NSData *)data { \
        if ((self = [self initWithSnapshotData:data])) self.device = controller; \
        return self; \
    } \
    - (NSData *)snapshotData { @synchronized(self) { return _snapshotData; } } \
    - (void)setSnapshotData:(NSData *)data { \
        @synchronized(self) { _snapshotData = [data copy]; } \
        GCModelUnarchive(_model, format, data); \
    }

@implementation GCExtendedGamepadSnapshot
+ (GCLayout)layout { return GCLayoutExtendedSnapshot; }
SNAPSHOT(GCArchiveExtended)
@end

@implementation GCGamepadSnapshot
SNAPSHOT(GCArchiveStandard)
@end

@implementation GCMicroGamepadSnapshot
SNAPSHOT(GCArchiveMicro)
@end
