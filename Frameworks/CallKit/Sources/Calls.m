#import "Bridge.h"

#if !TARGET_OS_OSX

// Calls, and what watches them and asks for changes.

dispatch_queue_t CXServiceQueue(void) {
    static dispatch_queue_t queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ queue = dispatch_queue_create("CallKit.service", DISPATCH_QUEUE_SERIAL); });
    return queue;
}

@implementation CXCall {
    CXState _state;
}

- (instancetype)initWithUUID:(NSUUID *)UUID state:(CXState)state {
    if ((self = [super init])) {
        _UUID = [UUID copy];
        _state = state;
    }
    return self;
}

- (BOOL)isOutgoing { return (_state & CXStateOutgoing) != 0; }
- (BOOL)isOnHold { return (_state & CXStateOnHold) != 0; }
- (BOOL)hasConnected { return (_state & CXStateConnected) != 0; }
- (BOOL)hasEnded { return (_state & CXStateEnded) != 0; }

- (BOOL)isEqualToCall:(CXCall *)call { return call && [_UUID isEqual:call.UUID] && _state == call->_state; }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:CXCall.class] && [self isEqualToCall:object]; }
- (NSUInteger)hash { return _UUID.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p UUID=%@ state=%ld>", self.class, self, _UUID.UUIDString, (long)_state]; }
@end

@interface CXCallObserver ()
- (void)tell:(CXCall *)call;
@end

/// The observers there are, which is used on the service queue.
static NSHashTable<CXCallObserver *> *Observers(void) {
    static NSHashTable *observers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ observers = [NSHashTable weakObjectsHashTable]; });
    return observers;
}

void CXCallChanged(NSUUID *call, CXState state) {
    CXCall *changed = [[CXCall alloc] initWithUUID:call state:state];
    for (CXCallObserver *observer in Observers().allObjects) [observer tell:changed];
}

@implementation CXCallObserver {
    __weak id<CXCallObserverDelegate> _delegate;
    dispatch_queue_t _queue;
}

- (instancetype)init {
    if ((self = [super init])) {
        CXCallObserver *made = self;
        dispatch_async(CXServiceQueue(), ^{ [Observers() addObject:made]; });
    }
    return self;
}

- (NSArray<CXCall *> *)calls {
    NSMutableArray *calls = [NSMutableArray array];
    dispatch_sync(CXServiceQueue(), ^{
        CXEachCall(^(NSUUID *call, CXState state) { [calls addObject:[[CXCall alloc] initWithUUID:call state:state]]; });
    });
    return calls;
}

- (void)setDelegate:(id<CXCallObserverDelegate>)delegate queue:(dispatch_queue_t)queue {
    @synchronized(self) {
        _delegate = delegate;
        _queue = queue ?: dispatch_get_main_queue();
    }
}

- (void)tell:(CXCall *)call {
    @synchronized(self) {
        id<CXCallObserverDelegate> delegate = _delegate;
        if (delegate) dispatch_async(_queue, ^{ [delegate callObserver:self callChanged:call]; });
    }
}
@end

@implementation CXCallController {
    dispatch_queue_t _queue;
}

- (instancetype)initWithQueue:(dispatch_queue_t)queue {
    if ((self = [super init])) {
        _queue = queue;
        _callObserver = [CXCallObserver new];
    }
    return self;
}
- (instancetype)init { return [self initWithQueue:dispatch_get_main_queue()]; }

- (void)requestTransaction:(CXTransaction *)transaction completion:(void (^)(NSError *))completion {
    dispatch_queue_t queue = _queue;
    // The provider gets actions of its own.
    CXRequestTransaction([transaction copy], ^(NSError *error) { dispatch_async(queue, ^{ completion(error); }); });
}
- (void)requestTransactionWithActions:(NSArray<CXAction *> *)actions completion:(void (^)(NSError *))completion {
    [self requestTransaction:[[CXTransaction alloc] initWithActions:actions] completion:completion];
}
- (void)requestTransactionWithAction:(CXAction *)action completion:(void (^)(NSError *))completion {
    [self requestTransaction:[[CXTransaction alloc] initWithAction:action] completion:completion];
}
@end
#endif
