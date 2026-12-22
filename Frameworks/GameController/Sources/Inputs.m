#import "Internal.h"

// The elements of a controller for `GCDevicePhysicalInput`: each refers to a model, which goes on changing for the live
// input and stays as it is for a state that was captured.

@implementation GCPhysicalInputElementCollection {
    NSArray *_elements;
    NSDictionary *_names;
}
- (instancetype)initWithElements:(NSArray *)elements {
    if ((self = [super init])) {
        _elements = [elements copy];
        NSMutableDictionary *names = [NSMutableDictionary new];
        for (id<GCPhysicalInputElement> element in elements) for (NSString *name in element.aliases) names[name] = element;
        _names = [names copy];
    }
    return self;
}
- (NSUInteger)count { return _elements.count; }
- (id)elementForAlias:(id)alias { return alias ? _names[alias] : nil; }
- (id)objectForKeyedSubscript:(id)key { return [self elementForAlias:key]; }
- (NSEnumerator *)elementEnumerator { return _elements.objectEnumerator; }
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(__unsafe_unretained id *)buffer count:(NSUInteger)count {
    return [_elements countByEnumeratingWithState:state objects:buffer count:count];
}
@end

/// Where a value comes from: the element itself, and the side of it for one of a pad's buttons.
HIDDEN @interface GCModelSource : NSObject <GCPhysicalInputSource> {
    @package
    id _model;
    NSInteger _index;
    GCPhysicalInputSourceDirection _direction;
}
@end
@implementation GCModelSource
- (NSSet<NSString *> *)elementAliases { return [NSSet setWithArray:GCModelNames(_model, _index) ?: @[]]; }
- (NSString *)elementLocalizedName { return GCModelLabel(_model, _index); }
- (NSString *)sfSymbolsName { return GCModelSymbol(_model, _index); }
- (GCPhysicalInputSourceDirection)direction { return _direction; }
@end

/// What the inputs share: the place of their value, the element they are part of and the value they reported last.
HIDDEN @interface GCModelInput : NSObject {
    @package
    id _model;
    NSInteger _index;
    __weak id<GCPhysicalInputElement> _element;
    GCPhysicalInputSourceDirection _direction;
    float _last, _lastY;
}
- (instancetype)initWithModel:(id)model index:(NSInteger)index element:(id<GCPhysicalInputElement>)element direction:(GCPhysicalInputSourceDirection)direction;
/// Runs the handlers, on the current queue, if the value is another one.
- (void)report;
@end
@implementation GCModelInput
- (instancetype)initWithModel:(id)model index:(NSInteger)index element:(id<GCPhysicalInputElement>)element direction:(GCPhysicalInputSourceDirection)direction {
    if ((self = [super init])) {
        _model = model;
        _index = index;
        _element = element;
        _direction = direction;
    }
    return self;
}
- (BOOL)isAnalog { return GCModelIsAnalog(_model, _index); }
- (BOOL)canWrap { return NO; }
- (NSTimeInterval)lastValueTimestamp { return GCModelTime(_model, _index); }
- (NSTimeInterval)lastValueLatency { return 0; }
- (NSSet<id<GCPhysicalInputSource>> *)sources {
    GCModelSource *source = [GCModelSource new];
    NSInteger parent = GCModelParent(_model, _index);
    source->_model = _model;
    source->_index = parent < 0 ? _index : parent;
    source->_direction = _direction;
    return [NSSet setWithObject:source];
}
- (void)report {}
@end

HIDDEN @interface GCModelButtonInput : GCModelInput <GCLinearInput, GCPressedStateInput, GCTouchedStateInput>
@end
@implementation GCModelButtonInput
@synthesize valueDidChangeHandler, pressedDidChangeHandler, touchedDidChangeHandler;
- (float)value { return GCModelValue(_model, _index); }
- (BOOL)isPressed { return self.value > 0; }
- (BOOL)isTouched { return self.value > 0; }
- (NSTimeInterval)lastPressedStateTimestamp { return self.lastValueTimestamp; }
- (NSTimeInterval)lastPressedStateLatency { return 0; }
- (NSTimeInterval)lastTouchedStateTimestamp { return self.lastValueTimestamp; }
- (NSTimeInterval)lastTouchedStateLatency { return 0; }
- (id<GCPhysicalInputExtents>)physicalExtents { return nil; }
- (void)report {
    float value = self.value, last = _last;
    id<GCPhysicalInputElement> element = _element;
    if (value == last || !element) return;
    _last = value;
    if (self.valueDidChangeHandler) self.valueDidChangeHandler(element, self, value);
    if ((value > 0) == (last > 0)) return;
    if (self.touchedDidChangeHandler) self.touchedDidChangeHandler(element, self, value > 0);
    if (self.pressedDidChangeHandler) self.pressedDidChangeHandler(element, self, value > 0);
}
@end

HIDDEN @interface GCModelAxisInput : GCModelInput <GCAxisInput>
@end
@implementation GCModelAxisInput
@synthesize valueDidChangeHandler;
- (float)value { return GCModelValue(_model, _index); }
- (void)report {
    float value = self.value;
    id<GCPhysicalInputElement> element = _element;
    if (value == _last || !element) return;
    _last = value;
    if (self.valueDidChangeHandler) self.valueDidChangeHandler(element, self, value);
}
@end

HIDDEN @interface GCModelPairInput : GCModelInput <GCAxis2DInput>
@end
@implementation GCModelPairInput
@synthesize valueDidChangeHandler;
- (GCPoint2)value { return GCPoint2Make(GCModelValue(_model, _index + 1), GCModelValue(_model, _index + 2)); }
- (NSTimeInterval)lastValueTimestamp { return GCModelTime(_model, _index); }
- (void)report {
    GCPoint2 value = self.value;
    id<GCPhysicalInputElement> element = _element;
    if ((value.x == _last && value.y == _lastY) || !element) return;
    _last = value.x;
    _lastY = value.y;
    if (self.valueDidChangeHandler) self.valueDidChangeHandler(element, self, value);
}
@end

/// What the elements share.
HIDDEN @interface GCModelElement : NSObject <GCPhysicalInputElement> {
    @package
    id _model;
    NSInteger _index;
    NSArray<GCModelInput *> *_inputs;
}
- (instancetype)initWithModel:(id)model index:(NSInteger)index;
@end
@implementation GCModelElement
- (instancetype)initWithModel:(id)model index:(NSInteger)index {
    if ((self = [super init])) {
        _model = model;
        _index = index;
    }
    return self;
}
- (NSSet<NSString *> *)aliases { return [NSSet setWithArray:GCModelNames(_model, _index) ?: @[]]; }
- (NSString *)localizedName { return GCModelLabel(_model, _index); }
- (NSString *)sfSymbolsName { return GCModelSymbol(_model, _index); }
@end

HIDDEN @interface GCModelButton : GCModelElement <GCButtonElement>
@end
@implementation GCModelButton
- (instancetype)initWithModel:(id)model index:(NSInteger)index {
    if ((self = [super initWithModel:model index:index]))
        _inputs = @[[[GCModelButtonInput alloc] initWithModel:model index:index element:self direction:GCPhysicalInputSourceDirectionNotApplicable]];
    return self;
}
- (id<GCPressedStateInput, GCLinearInput>)pressedInput { return (id)_inputs[0]; }
- (id<GCTouchedStateInput>)touchedInput { return (id)_inputs[0]; }
- (id<GCLinearInput>)forceInput { return nil; }
@end

HIDDEN @interface GCModelPad : GCModelElement <GCDirectionPadElement>
@end
@implementation GCModelPad
- (instancetype)initWithModel:(id)model index:(NSInteger)index {
    if ((self = [super initWithModel:model index:index])) {
        GCPhysicalInputSourceDirection up = GCPhysicalInputSourceDirectionUp, down = GCPhysicalInputSourceDirectionDown;
        GCPhysicalInputSourceDirection left = GCPhysicalInputSourceDirectionLeft, right = GCPhysicalInputSourceDirectionRight;
        // In the order of the places: the pad, x, y, up, down, left and right.
        _inputs = @[[[GCModelPairInput alloc] initWithModel:model index:index element:self direction:up | down | left | right],
                    [[GCModelAxisInput alloc] initWithModel:model index:index + 1 element:self direction:left | right],
                    [[GCModelAxisInput alloc] initWithModel:model index:index + 2 element:self direction:up | down],
                    [[GCModelButtonInput alloc] initWithModel:model index:index + 3 element:self direction:up],
                    [[GCModelButtonInput alloc] initWithModel:model index:index + 4 element:self direction:down],
                    [[GCModelButtonInput alloc] initWithModel:model index:index + 5 element:self direction:left],
                    [[GCModelButtonInput alloc] initWithModel:model index:index + 6 element:self direction:right]];
    }
    return self;
}
- (id<GCAxis2DInput>)xyAxes { return (id)_inputs[0]; }
- (id<GCAxisInput>)xAxis { return (id)_inputs[1]; }
- (id<GCAxisInput>)yAxis { return (id)_inputs[2]; }
- (id<GCLinearInput, GCPressedStateInput>)up { return (id)_inputs[3]; }
- (id<GCLinearInput, GCPressedStateInput>)down { return (id)_inputs[4]; }
- (id<GCLinearInput, GCPressedStateInput>)left { return (id)_inputs[5]; }
- (id<GCLinearInput, GCPressedStateInput>)right { return (id)_inputs[6]; }
@end

/// A state of the queue, which knows what changed since the one before.
HIDDEN @interface GCModelStateChange : GCControllerInputState <GCDevicePhysicalInputStateDiff> {
    @package
    /// The places of the elements that changed.
    NSIndexSet *_changes;
}
@end

@implementation GCControllerInputState
- (instancetype)initWithModel:(id)model device:(id<GCDevice>)device {
    if ((self = [super init])) {
        _model = model;
        _device = device;
        NSMutableArray *all = [NSMutableArray new], *buttons = [NSMutableArray new], *pads = [NSMutableArray new];
        NSInteger count = GCModelCount(model);
        for (NSInteger i = 0; i < count; i++) {
            // The axes and buttons of a pad are inputs of its element.
            if (GCModelParent(model, i) >= 0) continue;
            BOOL isPad = GCModelKind(model, i) == GCElementPad;
            GCModelElement *element = [[isPad ? GCModelPad.class : GCModelButton.class alloc] initWithModel:model index:i];
            [all addObject:element];
            [isPad ? pads : buttons addObject:element];
        }
        _list = [all copy];
        _elements = [[GCPhysicalInputElementCollection alloc] initWithElements:all];
        _buttons = [[GCPhysicalInputElementCollection alloc] initWithElements:buttons];
        _dpads = [[GCPhysicalInputElementCollection alloc] initWithElements:pads];
        _none = [[GCPhysicalInputElementCollection alloc] initWithElements:@[]];
    }
    return self;
}
- (instancetype)init { return [self initWithModel:nil device:nil]; }
- (id<GCDevice>)device { return _device; }
- (NSTimeInterval)lastEventTimestamp { return GCModelLastTime(_model); }
- (NSTimeInterval)lastEventLatency { return 0; }
- (GCPhysicalInputElementCollection *)elements { return _elements; }
- (GCPhysicalInputElementCollection *)buttons { return _buttons; }
- (GCPhysicalInputElementCollection *)axes { return _none; }
- (GCPhysicalInputElementCollection *)switches { return _none; }
- (GCPhysicalInputElementCollection *)dpads { return _dpads; }
- (id)objectForKeyedSubscript:(NSString *)key { return [_elements elementForAlias:key]; }
/// How many elements there are of each kind, for the descriptions.
- (NSString *)counts {
    return [NSString stringWithFormat:@"%lu buttons, 0 axes, 0 switches, %lu dpads", (unsigned long)_buttons.count, (unsigned long)_dpads.count];
}
- (NSString *)description { return [NSString stringWithFormat:@"DeviceInput SNAPSHOT, timestamp: %f, %@", self.lastEventTimestamp, self.counts]; }
@end

@implementation GCModelStateChange
- (GCDevicePhysicalInputElementChange)changeForElement:(id<GCPhysicalInputElement>)element {
    if (![(id)element isKindOfClass:GCModelElement.class]) return GCDevicePhysicalInputElementUnknownChange;
    return [_changes containsIndex:(NSUInteger)((GCModelElement *)element)->_index] ? GCDevicePhysicalInputElementChanged : GCDevicePhysicalInputElementNoChange;
}
- (NSEnumerator<id<GCPhysicalInputElement>> *)changedElements {
    NSIndexSet *changes = _changes;
    return [_list objectsAtIndexes:[_list indexesOfObjectsPassingTest:^BOOL(GCModelElement *element, NSUInteger place, BOOL *stop) {
        return [changes containsIndex:(NSUInteger)element->_index];
    }]].objectEnumerator;
}
@end

@implementation GCControllerLiveInput {
    NSMutableArray<GCModelStateChange *> *_states;
}
@synthesize queue = _queue, elementValueDidChangeHandler = _elementValueDidChangeHandler;
@synthesize inputStateAvailableHandler = _inputStateAvailableHandler, inputStateQueueDepth = _inputStateQueueDepth;
- (instancetype)initWithModel:(id)model device:(id<GCDevice>)device {
    if ((self = [super initWithModel:model device:device])) {
        _states = [NSMutableArray new];
        _inputStateQueueDepth = 1;
    }
    return self;
}
- (GCControllerLiveInput *)unmappedInput { return self; }
- (GCControllerInputState *)capture { return [[GCControllerInputState alloc] initWithModel:GCModelCopy(_model) device:_device]; }
- (GCControllerInputState<GCDevicePhysicalInputStateDiff> *)nextInputState {
    @synchronized(_states) {
        GCModelStateChange *state = _states.firstObject;
        if (state) [_states removeObjectAtIndex:0];
        return state;
    }
}
- (void)changed:(NSIndexSet *)places {
    GCModelStateChange *state = [[GCModelStateChange alloc] initWithModel:GCModelCopy(_model) device:_device];
    state->_changes = [places copy];
    @synchronized(_states) {
        [_states addObject:state];
        while ((NSInteger)_states.count > MAX(self.inputStateQueueDepth, 1)) {
            // The state after the one that is dropped has its changes too.
            NSMutableIndexSet *changes = [_states[0]->_changes mutableCopy];
            [_states removeObjectAtIndex:0];
            [changes addIndexes:_states[0]->_changes];
            _states[0]->_changes = changes;
        }
    }
    dispatch_async(self.queue ?: _device.handlerQueue ?: dispatch_get_main_queue(), ^{
        void (^elementChanged)(id<GCDevicePhysicalInput>, id<GCPhysicalInputElement>) = self.elementValueDidChangeHandler;
        void (^available)(id<GCDevicePhysicalInput>) = self.inputStateAvailableHandler;
        for (GCModelElement *element in self->_list) {
            if (![places containsIndex:(NSUInteger)element->_index]) continue;
            for (GCModelInput *input in element->_inputs) [input report];
            if (elementChanged) elementChanged(self, element);
        }
        if (available) available(self);
    });
}
- (NSString *)description { return [NSString stringWithFormat:@"DeviceInput LIVE, %@", self.counts]; }
@end
