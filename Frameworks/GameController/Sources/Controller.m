#import "Internal.h"

// The connected controllers, in the order in which they came, and the one that was used last. Both are changed on the
// main thread, and guarded by the array.
static NSMutableArray<GCController *> *connected;
static GCController *current;
static BOOL monitorsBackground;

static void Post(NSNotificationName name, GCController *controller) {
    [NSNotificationCenter.defaultCenter postNotificationName:name object:controller];
}

static GCController *Find(uint64_t identifier) {
    @synchronized(connected) {
        for (GCController *controller in connected) if (controller->_identifier == identifier) return controller;
    }
    return nil;
}

static void MakeCurrent(GCController *controller) {
    GCController *former;
    @synchronized(connected) {
        former = current;
        current = controller;
    }
    if (former == controller) return;
    if (former) Post(GCControllerDidStopBeingCurrentNotification, former);
    if (controller) Post(GCControllerDidBecomeCurrentNotification, controller);
}

@implementation GCController {
    GCControllerLiveInput *_input;
    GCPhysicalInputProfile *_profile;
    BOOL _isSnapshot;
}
@synthesize handlerQueue = _handlerQueue, vendorName = _vendorName, productCategory = _productCategory, motion = _motion;

/// A program hears of its first controllers through notifications, before it calls anything here.
+ (void)load {
    connected = [NSMutableArray new];
    dispatch_async(dispatch_get_main_queue(), ^{ [self start]; });
}
+ (void)start {
    static BOOL isStarted;
    if (isStarted || !NSThread.isMainThread) return;
    isStarted = YES;
    GCGamepadsStart(^(uint64_t identifier, NSString *name, NSString *category, BOOL isConnected) {
        GCController *controller = Find(identifier);
        if (isConnected == (controller != nil)) return;
        if (isConnected) {
            Class profile = [category isEqual:GCProductCategoryXboxOne] ? GCXboxGamepad.class : GCExtendedGamepad.class;
            controller = [[GCController alloc] initWithProfile:[[profile alloc] initWithModel:GCModelCreate(GCLayoutGamepad) device:nil]
                                                          name:name category:category snapshot:NO];
            controller->_identifier = identifier;
            @synchronized(connected) { [connected addObject:controller]; }
            Post(GCControllerDidConnectNotification, controller);
            if (!current) MakeCurrent(controller);
        } else {
            GCController *next;
            @synchronized(connected) {
                [connected removeObject:controller];
                next = connected.firstObject;
            }
            if (current == controller) MakeCurrent(next);
            Post(GCControllerDidDisconnectNotification, controller);
        }
    }, ^(uint64_t identifier, id reading) {
        GCController *controller = Find(identifier);
        if ([controller read:reading]) MakeCurrent(controller);
    });
}

- (instancetype)initWithProfile:(GCPhysicalInputProfile *)profile name:(NSString *)name category:(NSString *)category snapshot:(BOOL)snapshot {
    if ((self = [super init])) {
        _profile = profile;
        _profile.device = self;
        _profile->_isLive = !snapshot;
        _vendorName = [name copy];
        _productCategory = [category copy];
        _isSnapshot = snapshot;
        _handlerQueue = dispatch_get_main_queue();
        // QUIRK: a controller that a program makes is the first player's, and one that is connected is nobody's yet. Observed
        // on macOS 27.0 with `controllerWithExtendedGamepad`, and pinned by the public tests ("defaults").
        _playerIndex = snapshot ? GCControllerPlayerIndex1 : GCControllerPlayerIndexUnset;
        if (snapshot) {
            _motion = [GCMotion new];
            _motion->_controller = self;
        }
        // QUIRK: the input of a controller that a program makes has no elements. Observed and pinned as above.
        _input = [[GCControllerLiveInput alloc] initWithModel:snapshot ? GCModelCreate(GCLayoutEmpty) : profile->_model device:snapshot ? nil : self];
    }
    return self;
}
- (instancetype)init { return [self initWithProfile:[GCExtendedGamepad new] name:nil category:GCProductCategoryMFi snapshot:YES]; }

/// Takes what the gamepad reports, and returns whether anything changed.
- (BOOL)read:(id)reading {
    BOOL wasPaused = self.extendedGamepad.buttonMenu.isPressed;
    NSArray<GCControllerElement *> *changed = [_profile read:reading time:NSProcessInfo.processInfo.systemUptime];
    if (!changed.count) return NO;
    void (^paused)(GCController *) = self.controllerPausedHandler;
    if (paused && !wasPaused && self.extendedGamepad.buttonMenu.isPressed) dispatch_async(_handlerQueue, ^{ paused(self); });
    NSMutableIndexSet *places = [NSMutableIndexSet new];
    for (GCControllerElement *element in changed) [places addIndex:(NSUInteger)element->_index];
    [_input changed:places];
    return YES;
}

+ (NSArray<GCController *> *)controllers {
    // The controllers that are there from the beginning are known at the first question.
    [self start];
    GCGamepadsUpdate();
    @synchronized(connected) { return [connected copy]; }
}
+ (GCController *)current { @synchronized(connected) { return current; } }
+ (BOOL)shouldMonitorBackgroundEvents { return monitorsBackground; }
+ (void)setShouldMonitorBackgroundEvents:(BOOL)value { monitorsBackground = value; }
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
+ (BOOL)supportsHIDDevice:(IOHIDDeviceRef)device { return NO; }
#endif

- (BOOL)isAttachedToDevice { return NO; }
- (GCControllerLiveInput *)input { return _input; }
- (GCDeviceBattery *)battery { return nil; }
- (GCDeviceLight *)light { return nil; }
- (GCDeviceHaptics *)haptics { return nil; }
- (GCPhysicalInputProfile *)physicalInputProfile { return _profile; }
- (GCExtendedGamepad *)extendedGamepad { return [_profile isKindOfClass:GCExtendedGamepad.class] ? (GCExtendedGamepad *)_profile : nil; }
- (GCGamepad *)gamepad { return (GCGamepad *)self.extendedGamepad; }
- (GCMicroGamepad *)microGamepad { return [_profile isKindOfClass:GCMicroGamepad.class] ? (GCMicroGamepad *)_profile : (GCMicroGamepad *)self.extendedGamepad; }

- (BOOL)isSnapshot { return _isSnapshot; }
- (GCController *)capture {
    GCController *copy = [[GCController alloc] initWithProfile:[_profile capture] name:_vendorName category:_productCategory snapshot:YES];
    if (_motion) [copy->_motion setStateFromMotion:_motion];
    return copy;
}
+ (GCController *)controllerWithMicroGamepad {
    return [[self alloc] initWithProfile:[GCMicroGamepad new] name:@"MicroGamepad" category:@"Siri Remote" snapshot:YES];
}
+ (GCController *)controllerWithExtendedGamepad {
    return [[self alloc] initWithProfile:[GCExtendedGamepad new] name:@"ExtendedGamepad" category:GCProductCategoryMFi snapshot:YES];
}

// The system pairs controllers, and the platform reports every one that is paired, so that there is nothing to search for.
+ (void)startWirelessControllerDiscoveryWithCompletionHandler:(void (^)(void))completion {
    if (completion) dispatch_async(dispatch_get_main_queue(), completion);
}
+ (void)stopWirelessControllerDiscovery {}

- (NSString *)description { return [NSString stringWithFormat:@"<GCController %p ('%@' - %p)>", self, _productCategory, self]; }
@end
