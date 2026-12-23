#import "Bridge.h"

// The channels to a device. Both classes have a model that does the work, and tell their delegates what it tells, on the main
// run loop. A channel is kept from when it begins to open until it has closed.

/// The channels that are kept, by their numbers.
static NSMutableDictionary<NSNumber *, id> *Kept(void) {
    static NSMutableDictionary *channels;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ channels = [NSMutableDictionary new]; });
    return channels;
}

static IOBluetoothObjectID Keep(id channel) {
    static IOBluetoothObjectID last;
    @synchronized(Kept()) {
        Kept()[@(++last)] = channel;
        return last;
    }
}

static void Release(IOBluetoothObjectID number) {
    @synchronized(Kept()) {
        [Kept() removeObjectForKey:@(number)];
    }
}

static id Find(Class class, BOOL (^matches)(id channel)) {
    @synchronized(Kept()) {
        for (id channel in Kept().allValues) {
            if ([channel isKindOfClass:class] && matches(channel)) return channel;
        }
    }
    return nil;
}

static BOOL IsDirection(IOBluetoothUserNotificationChannelDirection direction, BOOL isIncoming) {
    return direction == kIOBluetoothUserNotificationChannelDirectionAny ||
           (direction == kIOBluetoothUserNotificationChannelDirectionIncoming) == isIncoming;
}

/// Has a method called for a class's channels of a number, or of any if it is 0, and listens for devices that open one.
static IOBluetoothUserNotification *RegisterForOpen(Class class, id object, SEL selector, uint16_t number,
                                                    IOBluetoothUserNotificationChannelDirection direction, uint16_t (^numberOf)(id)) {
    IOBluetoothUserNotification *notification = [IOBluetoothUserNotification
        notificationFor:BTOccasionChannelOpen
               observer:object
               selector:selector
               matching:^(id channel) {
                   return (BOOL)([channel isKindOfClass:class] && (number == 0 || numberOf(channel) == number) &&
                                 IsDirection(direction, [channel isIncoming]));
               }];
    if (number && direction != kIOBluetoothUserNotificationChannelDirectionOutgoing) {
        [notification listenForRFCOMM:class == [IOBluetoothRFCOMMChannel class] number:number];
    }
    return notification;
}

static IOBluetoothUserNotification *RegisterForClose(id channel, id observer, SEL selector) {
    return [IOBluetoothUserNotification notificationFor:BTOccasionChannelClose
                                               observer:observer
                                               selector:selector
                                               matching:^(id object) { return (BOOL)(object == channel); }];
}

@implementation IOBluetoothL2CAPChannel {
    id _model;
    __weak id _delegate;
    /// Whether the delegate hears that it has opened: a call that waited has told already.
    BOOL _tellsOfOpening;
    /// What came while there was no delegate.
    NSMutableArray<NSData *> *_waiting;
}

- (instancetype)initWithDevice:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number link:(id)link {
    if ((self = [super init])) {
        mDevice = device;
        mChannelPSM = number;
        mIncomingChannel = link != nil;
        _waiting = [NSMutableArray new];
        __weak IOBluetoothL2CAPChannel *weakSelf = self;
        BTChannelTell tell = ^(NSString *event, NSData *data, IOReturn status) { [weakSelf receive:event data:data status:status]; };
        _model = link ? BTChannelCreateIncoming(link, tell) : BTChannelCreate(device.addressString, NO, number, tell);
        mObjectID = Keep(self);
    }
    return self;
}

+ (instancetype)channelToDevice:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number delegate:(id)delegate {
    IOBluetoothL2CAPChannel *channel = [[self alloc] initWithDevice:device number:number link:nil];
    channel->_delegate = delegate;
    return channel;
}

+ (instancetype)openChannelToDevice:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number {
    return Find(self, ^(IOBluetoothL2CAPChannel *channel) {
        return (BOOL)(channel->mDevice == device && channel->mChannelPSM == number && BTChannelIsOpen(channel->_model));
    });
}

+ (void)receiveLink:(id)link device:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number {
    BTChannelAccept([[self alloc] initWithDevice:device number:number link:link]->_model);
}

- (IOReturn)openAndWait:(BOOL)waits {
    _tellsOfOpening = !waits;
    IOReturn status = BTChannelOpen(_model, waits);
    if (status != kIOReturnSuccess) Release(mObjectID);
    return status;
}

- (void)receive:(NSString *)event data:(NSData *)data status:(IOReturn)status {
    id<IOBluetoothL2CAPChannelDelegate, NSObject> delegate = _delegate;
    if ([event isEqual:@"data"]) {
        [_waiting addObject:data];
        [self tellOfData];
    } else if ([event isEqual:@"opened"]) {
        BOOL isTaken = YES;
        if (status == kIOReturnSuccess) {
            [NSNotificationCenter.defaultCenter postNotificationName:IOBluetoothL2CAPChannelPublishedNotification object:self];
            isTaken = [IOBluetoothUserNotification tellOf:BTOccasionChannelOpen object:self] || !mIncomingChannel || _delegate;
        }
        // Nobody can use a channel that nobody was told of.
        if (!isTaken) [self closeChannel];
        if (_tellsOfOpening && [delegate respondsToSelector:@selector(l2capChannelOpenComplete:status:)]) {
            [delegate l2capChannelOpenComplete:self status:status];
        }
        if (status != kIOReturnSuccess) Release(mObjectID);
    } else {
        mIsClosed = YES;
        if ([delegate respondsToSelector:@selector(l2capChannelClosed:)]) [delegate l2capChannelClosed:self];
        [IOBluetoothUserNotification tellOf:BTOccasionChannelClose object:self];
        [NSNotificationCenter.defaultCenter postNotificationName:IOBluetoothL2CAPChannelTerminatedNotification object:self];
        Release(mObjectID);
    }
}

- (void)tellOfData {
    while (_waiting.count) {
        id<IOBluetoothL2CAPChannelDelegate, NSObject> delegate = _delegate;
        if (!delegate) return;
        NSMutableData *data = [_waiting.firstObject mutableCopy];
        [_waiting removeObjectAtIndex:0];
        BTChannelTake(_model, data.length);
        if ([delegate respondsToSelector:@selector(l2capChannelData:data:length:)]) {
            [delegate l2capChannelData:self data:data.mutableBytes length:data.length];
        }
    }
}

+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector {
    return [self registerForChannelOpenNotifications:object selector:selector withPSM:0 direction:kIOBluetoothUserNotificationChannelDirectionAny];
}
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object
                                                            selector:(SEL)selector
                                                             withPSM:(BluetoothL2CAPPSM)psm
                                                           direction:(IOBluetoothUserNotificationChannelDirection)inDirection {
    return RegisterForOpen([IOBluetoothL2CAPChannel class], object, selector, psm, inDirection,
                           ^(IOBluetoothL2CAPChannel *channel) { return channel->mChannelPSM; });
}
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)selector {
    return RegisterForClose(self, observer, selector);
}
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID {
    return Find(self, ^(IOBluetoothL2CAPChannel *channel) { return (BOOL)(channel->mObjectID == objectID); });
}

- (IOReturn)closeChannel { return _model ? BTChannelClose(_model) : kIOReturnNotOpen; }
// The platform sets the sizes when a channel opens.
- (IOReturn)requestRemoteMTU:(BluetoothL2CAPMTU)remoteMTU { return _model && BTChannelIsOpen(_model) ? kIOReturnUnsupported : kIOReturnNotOpen; }

- (IOReturn)writeAsyncTrap:(void *)data length:(UInt16)length refcon:(void *)refcon { return [self writeAsync:data length:length refcon:refcon]; }
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon {
    if (!_model) return kIOReturnNotOpen;
    return BTChannelWrite(_model, data, length, ^(IOReturn status) {
        id<IOBluetoothL2CAPChannelDelegate, NSObject> delegate = self->_delegate;
        if ([delegate respondsToSelector:@selector(l2capChannelWriteComplete:refcon:status:)]) {
            [delegate l2capChannelWriteComplete:self refcon:refcon status:status];
        }
    });
}
- (IOReturn)writeSync:(void *)data length:(UInt16)length { return _model ? BTChannelWrite(_model, data, length, nil) : kIOReturnNotOpen; }

// The delegate isn't kept.
- (IOReturn)setDelegate:(id)channelDelegate {
    if (!_model) return kIOReturnNotOpen;
    _delegate = channelDelegate;
    if (channelDelegate) BTOnMain(^{ [self tellOfData]; });
    return kIOReturnSuccess;
}
- (IOReturn)setDelegate:(id)channelDelegate withConfiguration:(NSDictionary *)channelConfiguration { return [self setDelegate:channelDelegate]; }

- (id)delegate { return _delegate; }
- (IOBluetoothDevice *)device { return mDevice; }
- (IOBluetoothDevice *)getDevice { return mDevice; }
- (BOOL)isIncoming { return mIncomingChannel; }
- (BluetoothL2CAPMTU)outgoingMTU { return _model ? BTChannelMTU(_model, NO) : 0; }
- (BluetoothL2CAPMTU)getOutgoingMTU { return self.outgoingMTU; }
- (BluetoothL2CAPMTU)incomingMTU { return _model ? BTChannelMTU(_model, YES) : 0; }
- (BluetoothL2CAPMTU)getIncomingMTU { return self.incomingMTU; }
- (IOBluetoothObjectID)objectID { return mObjectID; }
- (IOBluetoothObjectID)getObjectID { return mObjectID; }
- (BluetoothL2CAPPSM)PSM { return mChannelPSM; }
- (BluetoothL2CAPPSM)getPSM { return mChannelPSM; }
// The platform doesn't tell the two sides' numbers.
- (BluetoothL2CAPChannelID)localChannelID { return 0; }
- (BluetoothL2CAPChannelID)getLocalChannelID { return 0; }
- (BluetoothL2CAPChannelID)remoteChannelID { return 0; }
- (BluetoothL2CAPChannelID)getRemoteChannelID { return 0; }

@end

@implementation IOBluetoothRFCOMMChannel {
    id _model;
    __weak id _delegate;
    BOOL _tellsOfOpening;
    NSMutableArray<NSData *> *_waiting;
}

- (instancetype)initWithDevice:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number link:(id)link {
    if ((self = [super init])) {
        mDevice = device;
        mChannelID = number;
        mIsIncoming = link != nil;
        _waiting = [NSMutableArray new];
        __weak IOBluetoothRFCOMMChannel *weakSelf = self;
        BTChannelTell tell = ^(NSString *event, NSData *data, IOReturn status) { [weakSelf receive:event data:data status:status]; };
        _model = link ? BTChannelCreateIncoming(link, tell) : BTChannelCreate(device.addressString, YES, number, tell);
        mObjectID = Keep(self);
    }
    return self;
}

+ (instancetype)channelToDevice:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number delegate:(id)delegate {
    IOBluetoothRFCOMMChannel *channel = [[self alloc] initWithDevice:device number:number link:nil];
    channel->_delegate = delegate;
    return channel;
}

+ (instancetype)openChannelToDevice:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number {
    return Find(self, ^(IOBluetoothRFCOMMChannel *channel) {
        return (BOOL)(channel->mDevice == device && channel->mChannelID == number && channel.isOpen);
    });
}

+ (void)receiveLink:(id)link device:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number {
    BTChannelAccept([[self alloc] initWithDevice:device number:number link:link]->_model);
}

- (IOReturn)openAndWait:(BOOL)waits {
    _tellsOfOpening = !waits;
    IOReturn status = BTChannelOpen(_model, waits);
    if (status != kIOReturnSuccess) Release(mObjectID);
    return status;
}

- (void)receive:(NSString *)event data:(NSData *)data status:(IOReturn)status {
    id<IOBluetoothRFCOMMChannelDelegate, NSObject> target = _delegate;
    if ([event isEqual:@"data"]) {
        [_waiting addObject:data];
        [self tellOfData];
    } else if ([event isEqual:@"opened"]) {
        // Nobody can use a channel that nobody was told of.
        if (status == kIOReturnSuccess && ![IOBluetoothUserNotification tellOf:BTOccasionChannelOpen object:self] && mIsIncoming) [self closeChannel];
        if (_tellsOfOpening && [target respondsToSelector:@selector(rfcommChannelOpenComplete:status:)]) {
            [target rfcommChannelOpenComplete:self status:status];
        }
        if (status != kIOReturnSuccess) Release(mObjectID);
    } else {
        if ([target respondsToSelector:@selector(rfcommChannelClosed:)]) [target rfcommChannelClosed:self];
        [IOBluetoothUserNotification tellOf:BTOccasionChannelClose object:self];
        Release(mObjectID);
    }
}

- (void)tellOfData {
    while (_waiting.count) {
        id<IOBluetoothRFCOMMChannelDelegate, NSObject> target = _delegate;
        if (!target) return;
        NSMutableData *data = [_waiting.firstObject mutableCopy];
        [_waiting removeObjectAtIndex:0];
        BTChannelTake(_model, data.length);
        if ([target respondsToSelector:@selector(rfcommChannelData:data:length:)]) {
            [target rfcommChannelData:self data:data.mutableBytes length:data.length];
        }
    }
}

+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector {
    return [self registerForChannelOpenNotifications:object
                                            selector:selector
                                       withChannelID:0
                                           direction:kIOBluetoothUserNotificationChannelDirectionAny];
}
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object
                                                            selector:(SEL)selector
                                                       withChannelID:(BluetoothRFCOMMChannelID)channelID
                                                           direction:(IOBluetoothUserNotificationChannelDirection)inDirection {
    return RegisterForOpen([IOBluetoothRFCOMMChannel class], object, selector, channelID, inDirection,
                           ^(IOBluetoothRFCOMMChannel *channel) { return (uint16_t)channel->mChannelID; });
}
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)selector {
    return RegisterForClose(self, observer, selector);
}
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID {
    return Find(self, ^(IOBluetoothRFCOMMChannel *channel) { return (BOOL)(channel->mObjectID == objectID); });
}
+ (instancetype)withRFCOMMChannelRef:(IOBluetoothRFCOMMChannelRef)channel { return (__bridge IOBluetoothRFCOMMChannel *)(void *)channel; }
- (IOBluetoothRFCOMMChannelRef)getRFCOMMChannelRef { return (IOBluetoothRFCOMMChannelRef)(__bridge void *)self; }

- (IOReturn)closeChannel { return _model ? BTChannelClose(_model) : kIOReturnNotOpen; }

- (IOReturn)write:(void *)data length:(UInt16)length sleep:(BOOL)sleep { return [self writeSync:data length:length]; }
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon {
    if (!_model) return kIOReturnNotOpen;
    return BTChannelWrite(_model, data, length, ^(IOReturn status) {
        id<IOBluetoothRFCOMMChannelDelegate, NSObject> target = self->_delegate;
        if ([target respondsToSelector:@selector(rfcommChannelWriteComplete:refcon:status:)]) {
            [target rfcommChannelWriteComplete:self refcon:refcon status:status];
        }
        if ([target respondsToSelector:@selector(rfcommChannelWriteComplete:refcon:status:bytesWritten:)]) {
            [target rfcommChannelWriteComplete:self refcon:refcon status:status bytesWritten:status == kIOReturnSuccess ? length : 0];
        }
    });
}
- (IOReturn)writeSync:(void *)data length:(UInt16)length { return _model ? BTChannelWrite(_model, data, length, nil) : kIOReturnNotOpen; }

// This one takes any amount, in as many packets as it needs.
- (IOReturn)writeSimple:(void *)data length:(UInt16)length sleep:(BOOL)sleep bytesSent:(UInt32 *)numBytesSent {
    UInt32 sent = 0;
    IOReturn status = self.isOpen ? kIOReturnSuccess : kIOReturnNotOpen;
    while (status == kIOReturnSuccess && sent < length) {
        UInt16 count = MIN(length - sent, MAX(self.getMTU, 1));
        status = [self writeSync:(uint8_t *)data + sent length:count];
        if (status == kIOReturnSuccess) sent += count;
    }
    if (numBytesSent) *numBytesSent = sent;
    return status;
}

// The platform's channels have no line settings.
- (IOReturn)setSerialParameters:(UInt32)speed dataBits:(UInt8)nBits parity:(BluetoothRFCOMMParityType)parity stopBits:(UInt8)bitStop {
    return self.isOpen ? kIOReturnUnsupported : kIOReturnNotOpen;
}
- (IOReturn)sendRemoteLineStatus:(BluetoothRFCOMMLineStatus)lineStatus { return self.isOpen ? kIOReturnUnsupported : kIOReturnNotOpen; }

// The delegate isn't kept, as Apple documents for OS X 10.6 and later.
- (IOReturn)setDelegate:(id)channelDelegate {
    if (!_model) return kIOReturnNotOpen;
    _delegate = channelDelegate;
    if (channelDelegate) BTOnMain(^{ [self tellOfData]; });
    return kIOReturnSuccess;
}

- (id)delegate { return _delegate; }
- (BOOL)isOpen { return _model && BTChannelIsOpen(_model); }
- (BOOL)isIncoming { return mIsIncoming; }
// The other side is waited for in the writes themselves.
- (BOOL)isTransmissionPaused { return NO; }
- (BluetoothRFCOMMMTU)getMTU { return _model ? BTChannelMTU(_model, NO) : 0; }
- (BluetoothRFCOMMChannelID)getChannelID { return mChannelID; }
- (IOBluetoothDevice *)getDevice { return mDevice; }
- (IOBluetoothObjectID)getObjectID { return mObjectID; }

@end
