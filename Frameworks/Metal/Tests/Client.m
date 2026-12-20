#import <Metal/Metal.h>
#include <assert.h>
extern void verify(void);
@interface Frame : NSObject
@property int count;
@end
@implementation Frame
- (void)present { self.count++; }
@end
int main(void) {
    @autoreleasepool {
        id<MTLDevice> d = MTLCreateSystemDefaultDevice();
        assert([d.name isEqual:@"Fixture"] && d.maxBufferLength == 32);
        assert(![d newBufferWithLength:33 options:0]);
        id<MTLBuffer> b = [d newBufferWithLength:32 options:0];
        assert(b.length == 32);
        id<MTLCommandQueue> q = [d newCommandQueue];
        id<MTLCommandBuffer> cmd = [q commandBuffer];
        id<MTLBlitCommandEncoder> blit = [cmd blitCommandEncoder];
        [blit fillBuffer:b range:NSMakeRange(4, 16) value:42];
        [blit endEncoding];
        dispatch_semaphore_t done = dispatch_semaphore_create(0);
        [cmd addCompletedHandler:^(id<MTLCommandBuffer> c) {
            assert(c.status == MTLCommandBufferStatusCompleted);
            dispatch_semaphore_signal(done);
        }];
        Frame *frame = [Frame new];
        [cmd presentDrawable:(id)frame];
        [cmd commit];
        [cmd waitUntilCompleted];
        assert(frame.count == 1);
        assert(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC)) == 0);
        assert(((char *)b.contents)[4] == 42 && ((char *)b.contents)[20] == 0);
        id<MTLCommandBuffer> failed = [q commandBuffer];
        [failed presentDrawable:(id)frame];
        [failed commit];
        assert(frame.count == 1);
        assert(failed.status == MTLCommandBufferStatusError);
        assert([failed.error.localizedDescription isEqual:@"submission failed"]);
        MTLRenderPipelineDescriptor *p = [MTLRenderPipelineDescriptor new];
        p.vertexDescriptor = [MTLVertexDescriptor new];
        p.vertexDescriptor.attributes[1].offset = 8;
        assert(p.vertexDescriptor.attributes[1].offset == 8);
        MTLTextureDescriptor *t = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:128 height:64 mipmapped:YES];
        assert(t.mipmapLevelCount == 8);
        assert(![d newTextureWithDescriptor:t]);
        t = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm_sRGB
            width:16 height:16 mipmapped:NO];
        MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor renderPassDescriptor];
        pass.colorAttachments[0].texture = [d newTextureWithDescriptor:t];
        pass.colorAttachments[0].loadAction = MTLLoadActionClear;
        pass.colorAttachments[0].clearColor = (MTLClearColor){0, 0, 0.5, 1};
        id<MTLCommandBuffer> render = [q commandBuffer];
        id<MTLRenderCommandEncoder> encoder = [render renderCommandEncoderWithDescriptor:pass];
        assert(encoder);
        [encoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:6];
        [encoder endEncoding];
        [render commit];
        [render waitUntilCompleted];
        assert(render.status == MTLCommandBufferStatusCompleted);
    }
    verify();
}
