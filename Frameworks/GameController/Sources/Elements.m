#import "Internal.h"

@implementation GCControllerElement {
    __weak GCControllerElement *_collection;
    NSString *_name, *_symbol, *_unmappedName, *_unmappedSymbol;
}
@synthesize preferredSystemGestureState = _preferredSystemGestureState;
- (void)setModel:(id)model index:(NSInteger)index collection:(GCControllerElement *)collection profile:(GCPhysicalInputProfile *)profile {
    _model = model;
    _index = index;
    _collection = collection;
    _profile = profile;
}
- (GCControllerElement *)collection { return _collection; }
- (BOOL)isAnalog { return GCModelIsAnalog(_model, _index); }
- (NSString *)unmappedLocalizedName { return _unmappedName ?: GCModelLabel(_model, _index); }
- (void)setUnmappedLocalizedName:(NSString *)name { _unmappedName = name; }
- (NSString *)unmappedSfSymbolsName { return _unmappedSymbol ?: GCModelSymbol(_model, _index); }
- (void)setUnmappedSfSymbolsName:(NSString *)name { _unmappedSymbol = name; }
- (NSString *)localizedName { return _name ?: self.unmappedLocalizedName; }
- (void)setLocalizedName:(NSString *)name { _name = name; }
- (NSString *)sfSymbolsName { return _symbol ?: self.unmappedSfSymbolsName; }
- (void)setSfSymbolsName:(NSString *)name { _symbol = name; }
- (NSSet<NSString *> *)aliases { return [NSSet setWithArray:GCModelNames(_model, _index) ?: @[]]; }
- (BOOL)isBoundToSystemGesture { return GCModelHasSystemGesture(_model, _index); }

- (dispatch_queue_t)queue { return _profile.device.handlerQueue ?: dispatch_get_main_queue(); }
- (BOOL)isSettable {
    GCPhysicalInputProfile *profile = _profile;
    return !(profile && profile->_isLive);
}
- (GCControllerElement *)elementAt:(NSInteger)index { return index == _index ? self : [_collection elementAt:index]; }
- (void)reportX:(float)x y:(float)y pressed:(BOOL)pressed pressChanged:(BOOL)pressChanged {}
/// Its name in the model, which begins its description.
- (NSString *)elementName { return GCModelNames(_model, _index).firstObject; }
@end

// QUIRK: the handlers of an element whose value a program sets run later on the device's queue, in the order of the
// changes, each with the value of its change, while the element has the last one already. Observed on macOS 27.0 with
// `controllerWithExtendedGamepad`, and pinned by the public tests ("order").

@implementation GCControllerButtonInput
- (float)value { return GCModelValue(_model, _index); }
- (BOOL)isPressed { return self.value > 0; }
- (BOOL)isTouched { return self.value > 0; }
- (void)setValue:(float)value {
    if (!self.isSettable) return;
    GCModelSet(_model, _index, value, ^(NSInteger element, float x, float y, BOOL pressed, BOOL pressChanged) {
        [[self elementAt:element] reportX:x y:y pressed:pressed pressChanged:pressChanged];
    });
}
- (void)reportX:(float)x y:(float)y pressed:(BOOL)pressed pressChanged:(BOOL)pressChanged {
    GCControllerButtonValueChangedHandler valueChanged = self.valueChangedHandler, pressedChanged = pressChanged ? self.pressedChangedHandler : nil;
    GCControllerButtonTouchedChangedHandler touchedChanged = pressChanged ? self.touchedChangedHandler : nil;
    if (!valueChanged && !pressedChanged && !touchedChanged) return;
    dispatch_async(self.queue, ^{
        if (valueChanged) valueChanged(self, x, pressed);
        if (touchedChanged) touchedChanged(self, x, pressed, pressed);
        if (pressedChanged) pressedChanged(self, x, pressed);
    });
}
- (NSString *)description { return [NSString stringWithFormat:@"%@ (value: %.3f, pressed: %d)", self.elementName, self.value, self.isPressed]; }
@end

@implementation GCControllerAxisInput
- (float)value { return GCModelValue(_model, _index); }
- (void)setValue:(float)value {
    if (!self.isSettable) return;
    GCModelSet(_model, _index, value, ^(NSInteger element, float x, float y, BOOL pressed, BOOL pressChanged) {
        [[self elementAt:element] reportX:x y:y pressed:pressed pressChanged:pressChanged];
    });
}
- (void)reportX:(float)x y:(float)y pressed:(BOOL)pressed pressChanged:(BOOL)pressChanged {
    GCControllerAxisValueChangedHandler changed = self.valueChangedHandler;
    if (changed) dispatch_async(self.queue, ^{ changed(self, x); });
}
- (NSString *)description { return [NSString stringWithFormat:@"%@ (%+.3f)", self.elementName, self.value]; }
@end

@implementation GCControllerDirectionPad
- (id)part:(NSUInteger)place { return place < _parts.count ? _parts[place] : nil; }
- (GCControllerAxisInput *)xAxis { return [self part:0]; }
- (GCControllerAxisInput *)yAxis { return [self part:1]; }
- (GCControllerButtonInput *)up { return [self part:2]; }
- (GCControllerButtonInput *)down { return [self part:3]; }
- (GCControllerButtonInput *)left { return [self part:4]; }
- (GCControllerButtonInput *)right { return [self part:5]; }
- (GCControllerElement *)elementAt:(NSInteger)index { return index == _index ? self : [self part:(NSUInteger)(index - _index - 1)]; }
- (void)setValueForXAxis:(float)x yAxis:(float)y {
    if (!self.isSettable) return;
    GCModelSetPad(_model, _index, x, y, ^(NSInteger element, float x, float y, BOOL pressed, BOOL pressChanged) {
        [[self elementAt:element] reportX:x y:y pressed:pressed pressChanged:pressChanged];
    });
}
- (void)reportX:(float)x y:(float)y pressed:(BOOL)pressed pressChanged:(BOOL)pressChanged {
    GCControllerDirectionPadValueChangedHandler changed = self.valueChangedHandler;
    if (changed) dispatch_async(self.queue, ^{ changed(self, x, y); });
}
- (NSString *)description {
    return [NSString stringWithFormat:@"%@ (x: %+.3f, y: %+.3f)", self.elementName, self.xAxis.value, self.yAxis.value];
}
@end

@implementation GCDeviceCursor
@end

// No gamepad reports a touchpad here, so that a touchpad is only what a program sets.
@implementation GCControllerTouchpad {
    GCControllerButtonInput *_button;
    GCControllerDirectionPad *_touchSurface;
}
@synthesize touchState = _touchState;
- (instancetype)init {
    if ((self = [super init])) {
        GCExtendedGamepad *elements = [GCExtendedGamepad new];
        _button = elements.buttonA;
        _touchSurface = elements.dpad;
    }
    return self;
}
- (GCControllerButtonInput *)button { return _button; }
- (GCControllerDirectionPad *)touchSurface { return _touchSurface; }
- (void)setValueForXAxis:(float)x yAxis:(float)y touchDown:(BOOL)isDown buttonValue:(float)value {
    BOOL wasDown = _touchState != GCTouchStateUp;
    BOOL moved = _touchSurface.xAxis.value != x || _touchSurface.yAxis.value != y;
    [_touchSurface setValueForXAxis:x yAxis:y];
    [_button setValue:value];
    GCControllerTouchpadHandler handler = nil;
    if (isDown != wasDown) {
        _touchState = isDown ? GCTouchStateDown : GCTouchStateUp;
        handler = isDown ? self.touchDown : self.touchUp;
    } else if (isDown && moved) {
        _touchState = GCTouchStateMoving;
        handler = self.touchMoved;
    }
    BOOL pressed = _button.isPressed;
    if (handler) dispatch_async(self.queue, ^{ handler(self, x, y, value, pressed); });
}
@end

@implementation GCDualSenseAdaptiveTrigger
@synthesize mode = _mode;
- (GCDualSenseAdaptiveTriggerStatus)status { return GCDualSenseAdaptiveTriggerStatusUnknown; }
- (float)armPosition { return self.value; }
- (void)setModeSlopeFeedbackWithStartPosition:(float)start endPosition:(float)end startStrength:(float)from endStrength:(float)to {
    _mode = GCDualSenseAdaptiveTriggerModeSlopeFeedback;
}
- (void)setModeFeedbackWithStartPosition:(float)start resistiveStrength:(float)strength { _mode = GCDualSenseAdaptiveTriggerModeFeedback; }
- (void)setModeFeedbackWithResistiveStrengths:(GCDualSenseAdaptiveTriggerPositionalResistiveStrengths)strengths {
    _mode = GCDualSenseAdaptiveTriggerModeFeedback;
}
- (void)setModeWeaponWithStartPosition:(float)start endPosition:(float)end resistiveStrength:(float)strength {
    _mode = GCDualSenseAdaptiveTriggerModeWeapon;
}
- (void)setModeVibrationWithStartPosition:(float)start amplitude:(float)amplitude frequency:(float)frequency {
    _mode = GCDualSenseAdaptiveTriggerModeVibration;
}
- (void)setModeVibrationWithAmplitudes:(GCDualSenseAdaptiveTriggerPositionalAmplitudes)amplitudes frequency:(float)frequency {
    _mode = GCDualSenseAdaptiveTriggerModeVibration;
}
- (void)setModeOff { _mode = GCDualSenseAdaptiveTriggerModeOff; }
@end
