#import "Bridge.h"

// What programs have registered for, and what happens unasked. All of it is told on the main run loop.

@implementation IOBluetoothUserNotification {
    BTOccasion _occasion;
    void (^_block)(IOBluetoothUserNotification *, id);
    BOOL (^_matches)(id);
    BOOL _listensForRFCOMM;
    uint16_t _number;
}

/// Those that are registered, which this keeps.
static NSMutableArray<IOBluetoothUserNotification *> *Registered(void) {
    static NSMutableArray *registered;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ registered = [NSMutableArray new]; });
    return registered;
}

+ (instancetype)notificationFor:(BTOccasion)occasion
                        calling:(void (^)(IOBluetoothUserNotification *, id))block
                       matching:(BOOL (^)(id))matches {
    // Asking for the controller begins to watch it. Without one nothing will ever happen.
    if (!BTController()) return nil;
    IOBluetoothUserNotification *notification = [self new];
    notification->_occasion = occasion;
    notification->_block = block;
    notification->_matches = matches;
    @synchronized(Registered()) {
        [Registered() addObject:notification];
    }
    return notification;
}

+ (instancetype)notificationFor:(BTOccasion)occasion observer:(id)observer selector:(SEL)selector matching:(BOOL (^)(id))matches {
    if (!observer || !selector) return nil;
    __weak id target = observer;
    return [self notificationFor:occasion
                         calling:^(IOBluetoothUserNotification *notification, id object) {
                             id observer = target;
                             if (![observer respondsToSelector:selector]) return;
                             ((void (*)(id, SEL, id, id))[observer methodForSelector:selector])(observer, selector, notification, object);
                         }
                        matching:matches];
}

- (void)listenForRFCOMM:(BOOL)isRFCOMM number:(uint16_t)number {
    if (!BTListen(isRFCOMM, number)) return;
    _listensForRFCOMM = isRFCOMM;
    _number = number;
}

- (void)unregister {
    uint16_t number;
    @synchronized(Registered()) {
        [Registered() removeObjectIdenticalTo:self];
        number = _number;
        _number = 0;
    }
    if (number) BTStopListening(_listensForRFCOMM, number);
}

+ (BOOL)tellOf:(BTOccasion)occasion object:(id)object {
    BOOL wasTold = NO;
    NSArray *registered;
    @synchronized(Registered()) {
        registered = [Registered() copy];
    }
    for (IOBluetoothUserNotification *notification in registered) {
        if (notification->_occasion != occasion || (notification->_matches && !notification->_matches(object))) continue;
        // One that was called before may have unregistered this one.
        BOOL isRegistered;
        @synchronized(Registered()) {
            isRegistered = [Registered() containsObject:notification];
        }
        if (!isRegistered) continue;
        wasTold = YES;
        notification->_block(notification, object);
    }
    return wasTold;
}

+ (void)receive:(NSString *)event object:(id)object {
    if ([event isEqual:@"connected"] || [event isEqual:@"disconnected"]) {
        BTOccasion occasion = [event isEqual:@"connected"] ? BTOccasionConnect : BTOccasionDisconnect;
        [IOBluetoothUserNotification tellOf:occasion object:[IOBluetoothDevice deviceWithKnownAddress:object]];
    } else if ([event isEqual:@"channel"]) {
        NSDictionary *link = BTLinkDescription(object);
        IOBluetoothDevice *device = [IOBluetoothDevice deviceWithKnownAddress:link[@"address"]];
        uint16_t number = [link[@"number"] unsignedShortValue];
        if ([link[@"rfcomm"] boolValue]) [IOBluetoothRFCOMMChannel receiveLink:object device:device number:(BluetoothRFCOMMChannelID)number];
        else [IOBluetoothL2CAPChannel receiveLink:object device:device number:number];
    } else {
        NSString *name = [event isEqual:@"on"] ? IOBluetoothHostControllerPoweredOnNotification : IOBluetoothHostControllerPoweredOffNotification;
        [NSNotificationCenter.defaultCenter postNotificationName:name object:[IOBluetoothHostController defaultController]];
    }
}

@end
