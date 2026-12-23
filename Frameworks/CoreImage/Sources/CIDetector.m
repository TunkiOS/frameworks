// Detectors, which find nothing here, and the features that they would find.
#import "Internal.h"

@implementation CIDetector

+ (CIDetector *)detectorOfType:(NSString *)type context:(CIContext *)context options:(NSDictionary<NSString *, id> *)options {
    if ([@[CIDetectorTypeFace, CIDetectorTypeRectangle, CIDetectorTypeQRCode, CIDetectorTypeText] containsObject:type ?: @""]) return [self new];
    NSLog(@"[CIDetector detectorOfType:context:options:] failed because type %@ is unknown.", type);
    return nil;
}

- (NSArray<CIFeature *> *)featuresInImage:(CIImage *)image { return [self featuresInImage:image options:nil]; }
- (NSArray<CIFeature *> *)featuresInImage:(CIImage *)image options:(NSDictionary<NSString *, id> *)options { return @[]; }

@end

@implementation CIFeature
- (NSString *)type { return nil; }
- (CGRect)bounds { return CGRectZero; }
@end

@implementation CIFaceFeature
@synthesize bounds, hasLeftEyePosition, leftEyePosition, hasRightEyePosition, rightEyePosition, hasMouthPosition, mouthPosition, hasTrackingID, trackingID,
    hasTrackingFrameCount, trackingFrameCount, hasFaceAngle, faceAngle, hasSmile, leftEyeClosed, rightEyeClosed;
- (NSString *)type { return CIFeatureTypeFace; }
@end

@implementation CIRectangleFeature
@synthesize bounds, topLeft, topRight, bottomLeft, bottomRight;
- (NSString *)type { return CIFeatureTypeRectangle; }
@end

@implementation CIQRCodeFeature

@synthesize bounds, topLeft, topRight, bottomLeft, bottomRight, symbolDescriptor;
- (NSString *)type { return CIFeatureTypeQRCode; }
- (NSString *)messageString { return nil; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeRect:bounds forKey:@"bounds"];
    [coder encodePoint:topLeft forKey:@"topLeft"];
    [coder encodePoint:topRight forKey:@"topRight"];
    [coder encodePoint:bottomLeft forKey:@"bottomLeft"];
    [coder encodePoint:bottomRight forKey:@"bottomRight"];
    [coder encodeObject:symbolDescriptor forKey:@"symbol"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        bounds = [coder decodeRectForKey:@"bounds"];
        topLeft = [coder decodePointForKey:@"topLeft"];
        topRight = [coder decodePointForKey:@"topRight"];
        bottomLeft = [coder decodePointForKey:@"bottomLeft"];
        bottomRight = [coder decodePointForKey:@"bottomRight"];
        symbolDescriptor = [coder decodeObjectOfClass:CIQRCodeDescriptor.class forKey:@"symbol"];
    }
    return self;
}

@end

@implementation CITextFeature
- (NSString *)type { return CIFeatureTypeText; }
- (CGRect)bounds { return CGRectZero; }
- (CGPoint)topLeft { return CGPointZero; }
- (CGPoint)topRight { return CGPointZero; }
- (CGPoint)bottomLeft { return CGPointZero; }
- (CGPoint)bottomRight { return CGPointZero; }
- (NSArray *)subFeatures { return nil; }
@end
