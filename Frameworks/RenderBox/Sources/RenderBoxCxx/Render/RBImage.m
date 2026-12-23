//
//  RBImage.m
//  RenderBox

#include <RenderBox/RBImage.h>

#if RB_OBJC_FOUNDATION

CGAffineTransform RBImageSimpleTransform(CGRect destination) {
    return CGAffineTransformIdentity;
}

CGAffineTransform RBTiledImageTransform(CGSize pixelSize, CGFloat scale, CGPoint origin, CGRect source) {
    return CGAffineTransformIdentity;
}

RBImage RBImageMakeCGImage(CGImageRef image) {
    return (RBImage){ RBImageTypeCGImage, (void *)image };
}

RBImage RBImageMakeIOSurface(IOSurfaceRef surface) {
    return (RBImage){ RBImageTypeIOSurface, (void *)surface };
}

CGImageRef RBImageCopyCGImage(RBImage image) {
    if (image.type == RBImageTypeCGImage && image.data != NULL) {
        return CGImageRetain((CGImageRef)image.data);
    }
    return NULL;
}

#endif /* RB_OBJC_FOUNDATION */
