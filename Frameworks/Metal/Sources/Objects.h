// What a device makes: objects over the handles of the platform library's Metal extension.
#import "Internal.h"
#include "TKPMetal.h"

// What a class leaves out of its protocols is handled by MetalObject, and what a superclass has is found when the program runs.
#pragma clang diagnostic ignored "-Wprotocol"
#pragma clang diagnostic ignored "-Wobjc-protocol-property-synthesis"

NS_ASSUME_NONNULL_BEGIN

@class MetalDevice, MetalCommandBuffer;

/// An object of a device. What its protocols have and it does not implement does nothing, returns zero, sets an error where
/// it takes one, and says so in the log once.
HIDDEN @interface MetalObject : NSObject {
@public
    const TKPMetalOperations *_operations;
    TKPMetal_handle _Nullable _handle;
    void (*_Nullable _release)(TKPMetal_handle);
}
@property (readonly) MetalDevice<MTLDevice> *device;
@property (copy, atomic, nullable) NSString *label;
/// Takes over the handle, which the function releases.
- (instancetype)initWithDevice:(nullable MetalDevice *)device handle:(nullable TKPMetal_handle)handle release:(void (*_Nullable)(TKPMetal_handle))release;
@end

/// The handle of an object that a program passed, or nothing for one that is not of the class.
extern TKPMetal_handle _Nullable MetalHandle(id _Nullable object, Class class) HIDDEN;

/// Says once what went wrong, and frees the message.
extern void MetalReport(id object, SEL selector, const TKPMetalOperations *operations, char *_Nullable message, BOOL isKnown) HIDDEN;
extern void MetalLog(id object, SEL selector, NSString *problem) HIDDEN;
extern NSError *MetalError(NSErrorDomain domain, NSInteger code, NSString *text) HIDDEN;
/// The message as text, freeing it, or a general text.
extern NSString *MetalText(const TKPMetalOperations *operations, char *_Nullable message) HIDDEN;

/// Calls an operation that has an error slot last, and reports its failure. An operation the library does not have fails.
#define METAL_CALL(operation, ...) ({ \
    char *_message = NULL; \
    __typeof__(_operations->operation(__VA_ARGS__, &_message)) _result = 0; \
    if (_operations->operation) _result = _operations->operation(__VA_ARGS__, &_message); \
    if (!_result || _message) MetalReport(self, _cmd, _operations, _message, _operations->operation != NULL); \
    _result; \
})

/// As above, but the reason of a failure goes to a string variable.
#define METAL_TRY(reason, operation, ...) ({ \
    char *_message = NULL; \
    __typeof__(_operations->operation(__VA_ARGS__, &_message)) _result = 0; \
    if (_operations->operation) _result = _operations->operation(__VA_ARGS__, &_message); \
    if (!_result) reason = MetalText(_operations, _message); \
    else if (_message) _operations->string_free(_message); \
    _result; \
})

HIDDEN @interface MetalDevice : MetalObject <MTLDevice>
/// The bytes of the buffers and textures that are alive.
- (void)allocate:(NSInteger)bytes;
@end

@class MetalHeap;

/// What buffers and textures have in common.
HIDDEN @interface MetalResource : MetalObject
@property (readonly) MTLResourceOptions resourceOptions;
@property (readonly) NSUInteger allocatedSize;
@property (nullable) MetalHeap<MTLHeap> *heap;
@property NSUInteger heapOffset;
- (void)takeOptions:(MTLResourceOptions)options length:(NSUInteger)length;
@end

HIDDEN @interface MetalBuffer : MetalResource <MTLBuffer>
@property (copy, nullable) void (^deallocator)(void);
@end

HIDDEN @interface MetalTexture : MetalResource <MTLTexture>
- (instancetype)initWithDevice:(MetalDevice *)device handle:(TKPMetal_handle)handle descriptor:(nullable MTLTextureDescriptor *)descriptor parent:(nullable MetalTexture *)parent;
@property (getter=isShareable) BOOL shareable;
/// Shows a surface's plane.
- (void)takeSurface:(IOSurfaceRef)surface plane:(NSUInteger)plane;
/// Puts the pixels into the surface it shows, if it shows one.
- (void)storeToSurface;
@end

HIDDEN @interface MetalHeap : MetalObject <MTLHeap>
- (instancetype)initWithDevice:(MetalDevice *)device descriptor:(MTLHeapDescriptor *)descriptor;
/// The resources made from it that are still alive.
@property (readonly) NSArray<id<MTLResource>> *resources;
@end

HIDDEN @interface MetalSampler : MetalObject <MTLSamplerState> @end
HIDDEN @interface MetalDepthStencil : MetalObject <MTLDepthStencilState> @end
HIDDEN @interface MetalFence : MetalObject <MTLFence> @end

HIDDEN @interface MetalEvent : MetalObject <MTLEvent>
@property (readonly) id signal;
- (instancetype)initWithDevice:(MetalDevice *)device signal:(nullable id)signal;
@end
HIDDEN @interface MetalSharedEvent : MetalEvent <MTLSharedEvent> @end

HIDDEN @interface MetalLibrary : MetalObject <MTLLibrary> @end
HIDDEN @interface MetalFunction : MetalObject <MTLFunction> @end
HIDDEN @interface MetalArgumentEncoder : MetalObject <MTLArgumentEncoder> @end

HIDDEN @interface MetalRenderPipeline : MetalObject <MTLRenderPipelineState>
@property (readonly, nullable) MTLRenderPipelineReflection *reflection;
@end
HIDDEN @interface MetalComputePipeline : MetalObject <MTLComputePipelineState>
@property (readonly, nullable) MTLComputePipelineReflection *reflection;
@end

HIDDEN @interface MetalQueue : MetalObject <MTLCommandQueue> @end

HIDDEN @interface MetalCommandBuffer : MetalObject <MTLCommandBuffer>
- (instancetype)initWithQueue:(MetalQueue *)queue handle:(TKPMetal_handle)handle retainsReferences:(BOOL)retainsReferences;
/// Keeps an object until the work is done.
- (void)keep:(nullable id)object;
/// The block is called once the work is done, with whether it was done without an error.
- (void)whenDone:(void (^)(BOOL succeeded))block;
@end

HIDDEN @interface MetalEncoder : MetalObject <MTLCommandEncoder> {
@public
    MetalCommandBuffer *_commandBuffer;
    bool (*_Nullable _end)(TKPMetal_handle, TKPMetal_error);
}
- (instancetype)initWithCommandBuffer:(MetalCommandBuffer *)commandBuffer handle:(TKPMetal_handle)handle release:(void (*_Nullable)(TKPMetal_handle))release end:(bool (*_Nullable)(TKPMetal_handle, TKPMetal_error))end;
@end
HIDDEN @interface MetalComputeEncoder : MetalEncoder <MTLComputeCommandEncoder>
@property MTLDispatchType dispatchType;
@end
HIDDEN @interface MetalRenderEncoder : MetalEncoder <MTLRenderCommandEncoder> @end
HIDDEN @interface MetalBlitEncoder : MetalEncoder <MTLBlitCommandEncoder> @end

/// Fills in the platform library's form of a pass. The attachments' textures and the visibility buffer go to the array.
extern void MetalFillPass(TKPMetal_render_pass_descriptor *pass, MTLRenderPassDescriptor *descriptor, NSMutableArray *used) HIDDEN;
extern void MetalFillPipeline(TKPMetal_render_pipeline_descriptor *pipeline, MTLRenderPipelineDescriptor *descriptor) HIDDEN;
extern TKPMetal_texture_descriptor MetalTextureDescription(MTLTextureDescriptor *descriptor) HIDDEN;

extern NSArray<id<MTLBinding>> *MTLBindingsOf(const TKPMetal_reflection *tables, const TKPMetal_argument *_Nullable arguments, size_t count) HIDDEN;

NS_ASSUME_NONNULL_END
