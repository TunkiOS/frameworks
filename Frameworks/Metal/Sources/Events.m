// Events, which command buffers signal once they are done and programs wait for.
#import "Objects.h"

@implementation MetalEvent
- (instancetype)initWithDevice:(MetalDevice *)device signal:(id)signal {
    if ((self = [super initWithDevice:device handle:NULL release:NULL])) _signal = signal ?: MTLSignalCreate();
    return self;
}
@end

@implementation MetalSharedEvent
- (uint64_t)signaledValue { return MTLSignalGetValue(self.signal); }
- (void)setSignaledValue:(uint64_t)value { MTLSignalSetValue(self.signal, value); }
- (void)notifyListener:(MTLSharedEventListener *)listener atValue:(uint64_t)value block:(MTLSharedEventNotificationBlock)block {
    dispatch_queue_t queue = listener.dispatchQueue;
    MTLSignalNotify(self.signal, value, ^(uint64_t reached) {
        dispatch_async(queue, ^{ block(self, reached); });
    });
}
- (BOOL)waitUntilSignaledValue:(uint64_t)value timeoutMS:(uint64_t)milliseconds { return MTLSignalWait(self.signal, value, milliseconds); }
- (MTLSharedEventHandle *)newSharedEventHandle { return MTLMakeEventHandle(self.signal, self.label); }
@end

@implementation MTLSharedEventListener
+ (MTLSharedEventListener *)sharedListener {
    static MTLSharedEventListener *listener;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ listener = [self new]; });
    return listener;
}
- (instancetype)init {
    if ((self = [super init])) _dispatchQueue = dispatch_queue_create("MTLSharedEventListener", DISPATCH_QUEUE_SERIAL);
    return self;
}
- (instancetype)initWithDispatchQueue:(dispatch_queue_t)dispatchQueue {
    if ((self = [super init])) _dispatchQueue = dispatchQueue;
    return self;
}
@end

#pragma mark Handles

// Handles work in the program that made them. Nothing sends them to another.

struct MTLSharedEventHandlePrivate { const void *signal, *label; };
struct MTLSharedTextureHandlePrivate { const void *texture; };

static void RefuseCoder(id object) {
    [NSException raise:NSInvalidArgumentException format:@"%@ cannot be archived or sent to another program", [object class]];
}

@implementation MTLSharedEventHandle
+ (BOOL)supportsSecureCoding { return YES; }
- (NSString *)label { return _priv ? (__bridge NSString *)_priv->label : nil; }
- (void)encodeWithCoder:(NSCoder *)coder { RefuseCoder(self); }
- (instancetype)initWithCoder:(NSCoder *)coder { return nil; }
- (void)dealloc {
    if (!_priv) return;
    CFBridgingRelease(_priv->signal);
    CFBridgingRelease(_priv->label);
    free(_priv);
}
- (id)_metalSignal { return _priv ? (__bridge id)_priv->signal : nil; }
- (void)_setMetalSignal:(id)signal label:(NSString *)label {
    _priv = calloc(1, sizeof *_priv);
    _priv->signal = CFBridgingRetain(signal);
    _priv->label = CFBridgingRetain([label copy]);
}
@end

MTLSharedEventHandle *MTLMakeEventHandle(id signal, NSString *label) {
    MTLSharedEventHandle *handle = [MTLSharedEventHandle new];
    [handle _setMetalSignal:signal label:label];
    return handle;
}
id MTLSignalOfHandle(MTLSharedEventHandle *handle) { return [handle _metalSignal]; }

@implementation MTLSharedTextureHandle
+ (BOOL)supportsSecureCoding { return YES; }
- (id<MTLTexture>)_metalTexture { return _priv ? (__bridge id)_priv->texture : nil; }
- (void)_setMetalTexture:(id<MTLTexture>)texture {
    _priv = calloc(1, sizeof *_priv);
    _priv->texture = CFBridgingRetain(texture);
}
- (id<MTLDevice>)device { return self._metalTexture.device; }
- (NSString *)label { return self._metalTexture.label; }
- (void)encodeWithCoder:(NSCoder *)coder { RefuseCoder(self); }
- (instancetype)initWithCoder:(NSCoder *)coder { return nil; }
- (void)dealloc {
    if (!_priv) return;
    CFBridgingRelease(_priv->texture);
    free(_priv);
}
@end

MTLSharedTextureHandle *MTLMakeTextureHandle(id<MTLTexture> texture) {
    MTLSharedTextureHandle *handle = [MTLSharedTextureHandle new];
    [handle _setMetalTexture:texture];
    return handle;
}
id<MTLTexture> MTLTextureOfHandle(MTLSharedTextureHandle *handle) { return handle._metalTexture; }
