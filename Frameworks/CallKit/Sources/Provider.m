#import "Bridge.h"

#if !TARGET_OS_OSX

// The app's side of its calls.

/// How long a provider has to perform an action.
static const NSTimeInterval PerformTimeout = 60;

static NSError *IncomingCallError(void) {
    return [NSError errorWithDomain:CXErrorDomainIncomingCall code:CXErrorCodeIncomingCallErrorUnentitled userInfo:nil];
}

@implementation CXCallUpdate

- (id)copyWithZone:(NSZone *)zone {
    CXCallUpdate *copy = [CXCallUpdate new];
    copy.remoteHandle = _remoteHandle;
    copy.localizedCallerName = _localizedCallerName;
    copy.supportsHolding = _supportsHolding;
    copy.supportsGrouping = _supportsGrouping;
    copy.supportsUngrouping = _supportsUngrouping;
    copy.supportsDTMF = _supportsDTMF;
    copy.hasVideo = _hasVideo;
    return copy;
}
@end

/// AVFAudio's class, which is there if the app uses it.
@interface NSObject (AudioSession)
+ (AVAudioSession *)sharedInstance;
@end

@implementation CXProvider {
    __weak id<CXProviderDelegate> _delegate;
    dispatch_queue_t _queue;
    // The rest is used on the service queue.
    NSMutableArray<CXTransaction *> *_pending;
    BOOL _isInvalid, _hasAudio;
}

/// The provider that does what is requested: the last one that was made. It is used on the service queue.
static __weak CXProvider *currentProvider;

- (instancetype)initWithConfiguration:(CXProviderConfiguration *)configuration {
    if ((self = [super init])) {
        _configuration = [configuration copy];
        _pending = [NSMutableArray array];
        CXProvider *made = self;
        dispatch_async(CXServiceQueue(), ^{ currentProvider = made; });
    }
    return self;
}

- (void)setDelegate:(id<CXProviderDelegate>)delegate queue:(dispatch_queue_t)queue {
    @synchronized(self) {
        _delegate = delegate;
        _queue = queue ?: dispatch_get_main_queue();
    }
    [self tell:@selector(providerDidBegin:) body:^(id<CXProviderDelegate> delegate) { [delegate providerDidBegin:self]; }];
}

/// Calls the delegate on its queue if it has a method. It is NO if there is no delegate.
- (BOOL)tell:(SEL)method body:(void (^)(id<CXProviderDelegate> delegate))body {
    @synchronized(self) {
        id<CXProviderDelegate> delegate = _delegate;
        if (!delegate) return NO;
        if ([delegate respondsToSelector:method]) dispatch_async(_queue, ^{ body(delegate); });
        return YES;
    }
}

- (void)invalidate {
    dispatch_async(CXServiceQueue(), ^{
        if (self->_isInvalid) return;
        self->_isInvalid = YES;
        [self->_pending removeAllObjects];
        if (currentProvider == self) CXEndCalls();
        [self updateAudio];
    });
}

// MARK: Reports

/// Nothing here can ring, so that an incoming call is refused and the app can show it itself.
- (void)reportNewIncomingCallWithUUID:(NSUUID *)UUID update:(CXCallUpdate *)update completion:(void (^)(NSError *))completion {
    @synchronized(self) { dispatch_async(_queue ?: dispatch_get_main_queue(), ^{ completion(IncomingCallError()); }); }
}
+ (void)reportNewIncomingVoIPPushPayload:(NSDictionary *)dictionaryPayload completion:(void (^)(NSError *))completion {
    if (completion) dispatch_async(dispatch_get_main_queue(), ^{ completion(IncomingCallError()); });
}

/// Nothing shows the call.
- (void)reportCallWithUUID:(NSUUID *)UUID updated:(CXCallUpdate *)update {}
- (void)reportOutgoingCallWithUUID:(NSUUID *)UUID startedConnectingAtDate:(NSDate *)dateStartedConnecting {}

- (void)reportCallWithUUID:(NSUUID *)UUID endedAtDate:(NSDate *)dateEnded reason:(CXCallEndedReason)endedReason {
    dispatch_async(CXServiceQueue(), ^{
        CXCallEnded(UUID);
        [self updateAudio];
    });
}
- (void)reportOutgoingCallWithUUID:(NSUUID *)UUID connectedAtDate:(NSDate *)dateConnected {
    dispatch_async(CXServiceQueue(), ^{ CXCallConnected(UUID); });
}

// MARK: Transactions

- (NSArray<CXTransaction *> *)pendingTransactions {
    __block NSArray *pending;
    dispatch_sync(CXServiceQueue(), ^{ pending = [self->_pending copy]; });
    return pending;
}

- (NSArray<CXCallAction *> *)pendingCallActionsOfClass:(Class)callActionClass withCallUUID:(NSUUID *)callUUID {
    NSMutableArray *actions = [NSMutableArray array];
    for (CXTransaction *transaction in self.pendingTransactions) {
        for (CXAction *action in transaction.actions) {
            if (!action.complete && [action isKindOfClass:callActionClass] && [((CXCallAction *)action).callUUID isEqual:callUUID]) [actions addObject:action];
        }
    }
    return actions;
}

void CXRequestTransaction(CXTransaction *transaction, void (^done)(NSError *)) {
    dispatch_async(CXServiceQueue(), ^{
        CXProvider *provider = currentProvider;
        NSInteger code = provider ? [provider begin:transaction] : CXErrorCodeRequestTransactionErrorUnknownCallProvider;
        done(code < 0 ? nil : [NSError errorWithDomain:CXErrorDomainRequestTransaction code:code userInfo:nil]);
        if (code < 0) [provider perform:transaction];
    });
}

/// A code for why the transaction can't be done, or -1.
- (NSInteger)begin:(CXTransaction *)transaction {
    @synchronized(self) {
        if (_isInvalid || !_delegate) return CXErrorCodeRequestTransactionErrorUnknownCallProvider;
    }
    NSMutableArray *calls = [NSMutableArray array], *requests = [NSMutableArray array], *others = [NSMutableArray array];
    for (CXAction *action in transaction.actions) {
        if (![action isKindOfClass:CXCallAction.class] || !((CXCallAction *)action).callUUID) return CXErrorCodeRequestTransactionErrorInvalidAction;
        [calls addObject:((CXCallAction *)action).callUUID];
        [requests addObject:@(action.request)];
        [others addObject:action.otherCall ?: NSNull.null];
    }
    return CXBeginRequests(calls, requests, others, self.configuration.maximumCallGroups);
}

- (void)perform:(CXTransaction *)transaction {
    [_pending addObject:transaction];
    for (CXCallAction *action in transaction.actions) {
        [action handOverWithTimeout:PerformTimeout finished:^(CXAction *finished, BOOL isFulfilled) {
            dispatch_async(CXServiceQueue(), ^{ [self finished:(CXCallAction *)finished of:transaction isFulfilled:isFulfilled]; });
        }];
        __weak CXCallAction *late = action;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(PerformTimeout * NSEC_PER_SEC)), CXServiceQueue(), ^{
            CXCallAction *action = late;
            if (!action || action.complete) return;
            [action fail];
            [self tell:@selector(provider:timedOutPerformingAction:)
                  body:^(id<CXProviderDelegate> delegate) { [delegate provider:self timedOutPerformingAction:action]; }];
        });
    }
    // A method that every delegate answers to, as those below are looked for one by one.
    [self tell:@selector(providerDidReset:) body:^(id<CXProviderDelegate> delegate) {
        if ([delegate respondsToSelector:@selector(provider:executeTransaction:)] && [delegate provider:self executeTransaction:transaction]) return;
        for (CXAction *action in transaction.actions) {
            SEL performer = action.performer;
            if (performer && [delegate respondsToSelector:performer]) {
                ((void (*)(id, SEL, CXProvider *, CXAction *))[(NSObject *)delegate methodForSelector:performer])(delegate, performer, self, action);
            } else {
                [action fail];
            }
        }
    }];
}

- (void)finished:(CXCallAction *)action of:(CXTransaction *)transaction isFulfilled:(BOOL)isFulfilled {
    if (transaction.complete) [_pending removeObject:transaction];
    if (_isInvalid) return;
    CXFinishRequest(action.callUUID, action.request, action.otherCall, isFulfilled);
    [self updateAudio];
}

/// Tells the delegate to begin with the calls' audio when there is a call, and to stop when there is none. An app without
/// audio sessions isn't told.
- (void)updateAudio {
    BOOL hasAudio = !_isInvalid && CXHasCalls();
    Class sessions = NSClassFromString(@"AVAudioSession");
    if (hasAudio == _hasAudio || !sessions) return;
    _hasAudio = hasAudio;
    AVAudioSession *session = [sessions sharedInstance];
    if (hasAudio) {
        [self tell:@selector(provider:didActivateAudioSession:) body:^(id<CXProviderDelegate> delegate) { [delegate provider:self didActivateAudioSession:session]; }];
    } else {
        [self tell:@selector(provider:didDeactivateAudioSession:) body:^(id<CXProviderDelegate> delegate) { [delegate provider:self didDeactivateAudioSession:session]; }];
    }
}
@end
#endif
