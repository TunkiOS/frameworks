// Command queues and command buffers.
#import "Objects.h"

@implementation MetalQueue
- (id<MTLCommandBuffer>)_commandBufferRetainingReferences:(BOOL)retains {
    TKPMetal_handle buffer = METAL_CALL(command_queue_command_buffer, _handle);
    return buffer ? [[MetalCommandBuffer alloc] initWithQueue:self handle:buffer retainsReferences:retains] : nil;
}
- (id<MTLCommandBuffer>)commandBuffer { return [self _commandBufferRetainingReferences:YES]; }
- (id<MTLCommandBuffer>)commandBufferWithUnretainedReferences { return [self _commandBufferRetainingReferences:NO]; }
- (id<MTLCommandBuffer>)commandBufferWithDescriptor:(MTLCommandBufferDescriptor *)descriptor {
    return [self _commandBufferRetainingReferences:descriptor.retainedReferences];
}
- (void)insertDebugCaptureBoundary {}
// There are no residency sets to add.
- (void)addResidencySet:(id<MTLResidencySet>)residencySet {}
- (void)addResidencySets:(id<MTLResidencySet> const __unsafe_unretained *)residencySets count:(NSUInteger)count {}
- (void)removeResidencySet:(id<MTLResidencySet>)residencySet {}
- (void)removeResidencySets:(id<MTLResidencySet> const __unsafe_unretained *)residencySets count:(NSUInteger)count {}
@end

/// What the platform library calls back with. It stays if the library never does.
HIDDEN @interface MetalCallback : NSObject
@property (nullable) MetalCommandBuffer *buffer;
@end
@implementation MetalCallback
@end

@interface MetalCommandBuffer ()
- (void)_scheduled;
- (void)_finished;
@end

static void Scheduled(void *context) {
    @autoreleasepool { [((MetalCallback *)CFBridgingRelease(context)).buffer _scheduled]; }
}
static void Completed(void *context) {
    @autoreleasepool { [((MetalCallback *)CFBridgingRelease(context)).buffer _finished]; }
}

@implementation MetalCommandBuffer {
    MetalQueue *_queue;
    BOOL _retains, _enqueued, _committed, _isScheduled, _isFinishing, _isDone;
    /// Guards what is below, and is signalled when the work is done and its handlers were called.
    NSCondition *_state;
    NSMutableArray *_used, *_scheduledHandlers, *_doneHandlers;
    NSString *_failure;
    NSThread *_finisher;
}
- (instancetype)initWithQueue:(MetalQueue *)queue handle:(TKPMetal_handle)handle retainsReferences:(BOOL)retainsReferences {
    if (!(self = [super initWithDevice:queue.device handle:handle release:queue->_operations->command_buffer_release])) return nil;
    _queue = queue;
    _retains = retainsReferences;
    _state = [NSCondition new];
    _used = [NSMutableArray array];
    _scheduledHandlers = [NSMutableArray array];
    _doneHandlers = [NSMutableArray array];
    return self;
}
- (id<MTLCommandQueue>)commandQueue { return _queue; }
- (BOOL)retainedReferences { return _retains; }
- (MTLCommandBufferErrorOption)errorOptions { return MTLCommandBufferErrorOptionNone; }
- (id<MTLLogContainer>)logs { return (id<MTLLogContainer>)@[]; }
// The platform library does not measure the work.
- (CFTimeInterval)kernelStartTime { return 0; }
- (CFTimeInterval)kernelEndTime { return 0; }
- (CFTimeInterval)GPUStartTime { return 0; }
- (CFTimeInterval)GPUEndTime { return 0; }

- (void)keep:(id)object {
    if (!object) return;
    [_state lock];
    if (!_isDone) [_used addObject:object];
    [_state unlock];
}
- (void)whenDone:(void (^)(BOOL))block {
    [_state lock];
    BOOL late = _isFinishing;
    if (!late) [_doneHandlers addObject:[block copy]];
    [_state unlock];
    if (late) block(self.status == MTLCommandBufferStatusCompleted);
}
- (void)addScheduledHandler:(MTLCommandBufferHandler)block {
    [_state lock];
    BOOL late = _isScheduled;
    if (!late) [_scheduledHandlers addObject:[block copy]];
    [_state unlock];
    if (late) block(self);
}
- (void)addCompletedHandler:(MTLCommandBufferHandler)block {
    MetalCommandBuffer *__unsafe_unretained buffer = self;
    // The buffer is there for as long as it has the handler.
    [self whenDone:^(BOOL succeeded) { block(buffer); }];
}

#pragma mark Running

- (void)enqueue { _enqueued = YES; }
- (void)commit {
    [_state lock];
    BOOL again = _committed;
    _committed = YES;
    [_state unlock];
    if (again) {
        MetalLog(self, _cmd, @"it was committed before");
        return;
    }
    MetalCallback *scheduled = [MetalCallback new], *completed = [MetalCallback new];
    scheduled.buffer = completed.buffer = self;
    // Without callbacks a thread waits instead.
    BOOL isCalled = [self _add:_operations->command_buffer_add_scheduled_handler function:Scheduled callback:scheduled]
        & [self _add:_operations->command_buffer_add_completed_handler function:Completed callback:completed];
    NSString *reason = nil;
    if (!METAL_TRY(reason, command_buffer_commit, _handle)) {
        MetalLog(self, _cmd, reason);
        [_state lock];
        _failure = reason;
        [_state unlock];
        [self _finished];
        scheduled.buffer = completed.buffer = nil;
    } else if (!isCalled) {
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            METAL_CALL(command_buffer_wait_until_completed, self->_handle);
            [self _finished];
        });
    }
}
- (BOOL)_add:(bool (*)(TKPMetal_handle, TKPMetal_handler, void *, TKPMetal_error))add function:(TKPMetal_handler)function callback:(MetalCallback *)callback {
    char *message = NULL;
    void *context = (void *)CFBridgingRetain(callback);
    if (add && add(_handle, function, context, &message)) return YES;
    CFRelease(context);
    if (message) _operations->string_free(message);
    return NO;
}
- (void)_scheduled {
    [_state lock];
    NSArray *handlers = _isScheduled ? nil : [_scheduledHandlers copy];
    _isScheduled = YES;
    [_scheduledHandlers removeAllObjects];
    [_state unlock];
    for (MTLCommandBufferHandler handler in handlers) handler(self);
}
- (void)_finished {
    [self _scheduled];
    [_state lock];
    BOOL again = _isFinishing;
    NSArray *handlers = again ? nil : [_doneHandlers copy];
    _isFinishing = YES;
    if (!again) _finisher = NSThread.currentThread;
    [_doneHandlers removeAllObjects];
    [_state unlock];
    if (again) return;
    BOOL succeeded = self.status == MTLCommandBufferStatusCompleted;
    for (void (^handler)(BOOL) in handlers) handler(succeeded);
    [_state lock];
    NSArray *used = [_used copy];
    [_used removeAllObjects];
    _isDone = YES;
    _finisher = nil;
    [_state broadcast];
    [_state unlock];
    // What was used goes here, where nothing is locked.
    (void)used;
}

- (void)waitUntilScheduled {
    if (!_failure) METAL_CALL(command_buffer_wait_until_scheduled, _handle);
}
- (void)waitUntilCompleted {
    if (!_committed) {
        MetalLog(self, _cmd, @"it was not committed");
        return;
    }
    if (!_failure) METAL_CALL(command_buffer_wait_until_completed, _handle);
    // QUIRK: this waits for the completed handlers as well (seen on macOS 27.0, pinned by the test "waiting"). A handler may wait too.
    [_state lock];
    while (!_isDone && _finisher != NSThread.currentThread) [_state wait];
    [_state unlock];
}
- (MTLCommandBufferStatus)status {
    if (_failure) return MTLCommandBufferStatusError;
    if (!_committed) return _enqueued ? MTLCommandBufferStatusEnqueued : MTLCommandBufferStatusNotEnqueued;
    MTLCommandBufferStatus status = _operations->command_buffer_status ? _operations->command_buffer_status(_handle) : 0;
    return MAX(status, _isFinishing ? MTLCommandBufferStatusCompleted : MTLCommandBufferStatusCommitted);
}
- (NSError *)error {
    if (_failure) return MetalError(MTLCommandBufferErrorDomain, MTLCommandBufferErrorInternal, _failure);
    char *message = _committed && _operations->command_buffer_error ? _operations->command_buffer_error(_handle) : NULL;
    return message ? MetalError(MTLCommandBufferErrorDomain, MTLCommandBufferErrorInternal, MetalText(_operations, message)) : nil;
}

#pragma mark Drawables and events

// A drawable is shown once the work that draws it is done, and not at all if that failed.
- (void)presentDrawable:(id<MTLDrawable>)drawable {
    [self whenDone:^(BOOL succeeded) { if (succeeded) [drawable present]; }];
}
- (void)presentDrawable:(id<MTLDrawable>)drawable atTime:(CFTimeInterval)presentationTime {
    [self whenDone:^(BOOL succeeded) { if (succeeded) [drawable presentAtTime:presentationTime]; }];
}
- (void)presentDrawable:(id<MTLDrawable>)drawable afterMinimumDuration:(CFTimeInterval)duration {
    [self whenDone:^(BOOL succeeded) { if (succeeded) [drawable presentAfterMinimumDuration:duration]; }];
}
// An event gets its value once the whole buffer is done, even if that failed, as something may wait for it.
- (void)encodeSignalEvent:(id<MTLEvent>)event value:(uint64_t)value {
    if (![(id)event isKindOfClass:MetalEvent.class]) return;
    id signal = ((MetalEvent *)event).signal;
    [self whenDone:^(BOOL succeeded) { MTLSignalSetValue(signal, value); }];
}
// The platform library runs a queue's buffers in order, and nothing holds back one that waits for something else.
- (void)encodeWaitForEvent:(id<MTLEvent>)event value:(uint64_t)value {}

#pragma mark Encoders

- (id<MTLComputeCommandEncoder>)computeCommandEncoder { return [self computeCommandEncoderWithDispatchType:MTLDispatchTypeSerial]; }
- (id<MTLComputeCommandEncoder>)computeCommandEncoderWithDescriptor:(MTLComputePassDescriptor *)descriptor {
    return [self computeCommandEncoderWithDispatchType:descriptor.dispatchType];
}
- (id<MTLComputeCommandEncoder>)computeCommandEncoderWithDispatchType:(MTLDispatchType)dispatchType {
    TKPMetal_handle handle = METAL_CALL(command_buffer_compute_command_encoder, _handle);
    if (!handle) return nil;
    MetalComputeEncoder *encoder = [[MetalComputeEncoder alloc] initWithCommandBuffer:self handle:handle release:_operations->compute_encoder_release end:_operations->compute_encoder_end];
    encoder.dispatchType = dispatchType;
    return encoder;
}
- (id<MTLRenderCommandEncoder>)renderCommandEncoderWithDescriptor:(MTLRenderPassDescriptor *)descriptor {
    TKPMetal_render_pass_descriptor pass = {0};
    NSMutableArray *used = [NSMutableArray array];
    MetalFillPass(&pass, descriptor, used);
    TKPMetal_handle handle = METAL_CALL(command_buffer_render_command_encoder, _handle, &pass);
    if (!handle) return nil;
    [self keep:used];
    [self whenDone:^(BOOL succeeded) {
        for (id object in used) if ([object isKindOfClass:MetalTexture.class]) [object storeToSurface];
    }];
    return [[MetalRenderEncoder alloc] initWithCommandBuffer:self handle:handle release:_operations->render_encoder_release end:_operations->render_encoder_end];
}
- (id<MTLBlitCommandEncoder>)blitCommandEncoder {
    TKPMetal_handle handle = METAL_CALL(command_buffer_blit_command_encoder, _handle);
    return handle ? [[MetalBlitEncoder alloc] initWithCommandBuffer:self handle:handle release:_operations->blit_encoder_release end:_operations->blit_encoder_end] : nil;
}
- (id<MTLBlitCommandEncoder>)blitCommandEncoderWithDescriptor:(MTLBlitPassDescriptor *)descriptor { return [self blitCommandEncoder]; }

- (void)pushDebugGroup:(NSString *)string {}
- (void)popDebugGroup {}
- (void)useResidencySet:(id<MTLResidencySet>)residencySet {}
- (void)useResidencySets:(id<MTLResidencySet> const __unsafe_unretained *)residencySets count:(NSUInteger)count {}
@end
