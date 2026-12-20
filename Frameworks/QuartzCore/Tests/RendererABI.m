#import <QuartzCore/QuartzCore.h>
#import <Metal/Metal.h>
#import <Foundation/Foundation.h>
#include <assert.h>
#include <math.h>

int main() {
    @autoreleasepool {
        CAEDRMetadata *metadata = [CAEDRMetadata HDR10MetadataWithMinLuminance:0.01 maxLuminance:1000 opticalOutputScale:100];
        assert(metadata && [metadata copy] == metadata);
        assert(CAEDRMetadata.HLGMetadata != nil);
        NSError *error = nil;
        NSData *archive = [NSKeyedArchiver archivedDataWithRootObject:metadata requiringSecureCoding:YES error:&error];
        assert(archive && !error);
        NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:archive error:&error];
        unarchiver.requiresSecureCoding = YES;
        [unarchiver setClass:CAEDRMetadata.class forClassName:@"CAEDRMetadata"];
        assert([unarchiver decodeObjectOfClass:CAEDRMetadata.class forKey:NSKeyedArchiveRootObjectKey]);
        [unarchiver finishDecoding];
        assert([kCARendererColorSpace isEqualToString:@"kCARendererColorSpace"]);
        CARenderer *renderer = [CARenderer rendererWithCGLContext:(void *)1 options:nil];
        assert(renderer);
        renderer.bounds = CGRectMake(0, 0, 10, 10);
        [renderer beginFrameAtTime:0 timeStamp:NULL];
        assert(CGRectEqualToRect(renderer.updateBounds, renderer.bounds));
        [renderer addUpdateRect:CGRectMake(5, 5, 10, 10)];
        assert(CGRectEqualToRect(renderer.updateBounds, CGRectMake(0, 0, 15, 15)));
        [renderer endFrame];
        assert(CGRectIsNull(renderer.updateBounds));
        CARemoteLayerServer *server = CARemoteLayerServer.sharedServer;
        assert(server && server == CARemoteLayerServer.sharedServer);
        CARemoteLayerClient *client = [[CARemoteLayerClient alloc] initWithServerPort:server.serverPort];
        assert(client.clientId != 0);
        CALayer *root = [CALayer layer];
        root.bounds = CGRectMake(0, 0, 13, 19);
        client.layer = root;
        CALayer *copy = [CALayer layerWithRemoteClientId:client.clientId];
        assert(copy && CGRectEqualToRect(copy.bounds, root.bounds));
        [client invalidate];
        assert(client.layer == nil);
        assert(fabs([CALayer cornerCurveExpansionFactor:kCACornerCurveContinuous] - 1.528665) < 0.000001);
        CALayer *parent = [CALayer layer], *child = [CALayer layer];
        parent.bounds = CGRectMake(0, 0, 100, 100);
        child.frame = CGRectMake(10, 20, 30, 40);
        child.autoresizingMask = kCALayerMinXMargin | kCALayerWidthSizable;
        [parent addSublayer:child];
        parent.bounds = CGRectMake(0, 0, 160, 100);
        assert(CGRectEqualToRect(child.frame, CGRectMake(50, 20, 50, 40)));
        assert([child shouldArchiveValueForKey:@"bounds"]);
        CATransform3D transform = CATransform3DMakeTranslation(1, 2, 3);
        NSValue *wrapped = [NSValue valueWithCATransform3D:transform];
        assert(CATransform3DEqualToTransform(wrapped.CATransform3DValue, transform));
        [CATransaction begin];
        [CATransaction setAnimationTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]];
        assert(CATransaction.animationTimingFunction != nil);
        [CATransaction commit];
        puts("QuartzCore renderer, EDR and layer layout ABI passed");
    }
}
