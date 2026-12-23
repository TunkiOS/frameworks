#import "Internal.h"
#if TARGET_OS_IOS && !TARGET_OS_VISION

@implementation GCVirtualControllerConfiguration
@end

@implementation GCVirtualControllerElementConfiguration
@end

@implementation GCVirtualController {
    BOOL _isHidden;
    NSMutableDictionary<NSString *, GCVirtualControllerElementConfiguration *> *_elements;
}

+ (GCVirtualController *)virtualControllerWithConfiguration:(GCVirtualControllerConfiguration *)configuration {
    return [[self alloc] initWithConfiguration:configuration];
}
- (instancetype)initWithConfiguration:(GCVirtualControllerConfiguration *)configuration {
    if ((self = [super init])) {
        _isHidden = configuration.hidden;
        _elements = [NSMutableDictionary dictionary];
    }
    return self;
}

/// Nothing is drawn here, so that only a program with controls of its own gets a controller. Another one would leave the player with
/// nothing to press.
- (void)connectWithReplyHandler:(void (^)(NSError *))reply {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self->_isHidden) {
            if (reply) reply([NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil]);
            return;
        }
        if (!self->_controller) {
            GCExtendedGamepad *gamepad = [[GCExtendedGamepad alloc] initWithModel:GCModelCreate(GCLayoutGamepad) device:nil];
            self->_controller = [[GCController alloc] initWithProfile:gamepad name:@"Virtual Controller" category:GCProductCategoryMFi snapshot:NO];
            [self->_controller join];
        }
        if (reply) reply(nil);
    });
}
- (void)disconnect {
    dispatch_async(dispatch_get_main_queue(), ^{
        GCController *controller = self->_controller;
        self->_controller = nil;
        [controller leave];
    });
}

- (void)updateConfigurationForElement:(NSString *)element
                        configuration:(NS_NOESCAPE GCVirtualControllerElementConfiguration *(^)(GCVirtualControllerElementConfiguration *))config {
    _elements[element] = config(_elements[element] ?: [GCVirtualControllerElementConfiguration new]);
}

- (void)put:(GCControllerElement *)element x:(CGFloat)x y:(CGFloat)y {
    if (!element) return;
    [_controller change:^(id model, GCChange change) {
        GCModelPut(model, element->_index, (float)x, (float)y, NSProcessInfo.processInfo.systemUptime, change);
    }];
}
- (void)setValue:(CGFloat)value forButtonElement:(NSString *)element { [self put:_controller.physicalInputProfile.buttons[element] x:value y:0]; }
- (void)setPosition:(CGPoint)position forDirectionPadElement:(NSString *)element {
    [self put:_controller.physicalInputProfile.dpads[element] x:position.x y:position.y];
}

@end
#endif
