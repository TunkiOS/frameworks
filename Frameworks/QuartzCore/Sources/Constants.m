#import <QuartzCore/QuartzCore.h>

// The exported constants the headers declare.

CAAnimationCalculationMode const kCAAnimationLinear = @"linear";
CAAnimationCalculationMode const kCAAnimationDiscrete = @"discrete";
CAAnimationCalculationMode const kCAAnimationPaced = @"paced";
CAAnimationCalculationMode const kCAAnimationCubic = @"cubic";
CAAnimationCalculationMode const kCAAnimationCubicPaced = @"cubicPaced";
CAAnimationRotationMode const kCAAnimationRotateAuto = @"auto";
CAAnimationRotationMode const kCAAnimationRotateAutoReverse = @"autoReverse";
CATransitionType const kCATransitionFade = @"fade";
CATransitionType const kCATransitionMoveIn = @"moveIn";
CATransitionType const kCATransitionPush = @"push";
CATransitionType const kCATransitionReveal = @"reveal";
CATransitionSubtype const kCATransitionFromRight = @"fromRight";
CATransitionSubtype const kCATransitionFromLeft = @"fromLeft";
CATransitionSubtype const kCATransitionFromTop = @"fromTop";
CATransitionSubtype const kCATransitionFromBottom = @"fromBottom";
CAEmitterLayerEmitterShape const kCAEmitterLayerPoint = @"point";
CAEmitterLayerEmitterShape const kCAEmitterLayerLine = @"line";
CAEmitterLayerEmitterShape const kCAEmitterLayerRectangle = @"rectangle";
CAEmitterLayerEmitterShape const kCAEmitterLayerCuboid = @"cuboid";
CAEmitterLayerEmitterShape const kCAEmitterLayerCircle = @"circle";
CAEmitterLayerEmitterShape const kCAEmitterLayerSphere = @"sphere";
CAEmitterLayerEmitterMode const kCAEmitterLayerPoints = @"points";
CAEmitterLayerEmitterMode const kCAEmitterLayerOutline = @"outline";
CAEmitterLayerEmitterMode const kCAEmitterLayerSurface = @"surface";
CAEmitterLayerEmitterMode const kCAEmitterLayerVolume = @"volume";
CAEmitterLayerRenderMode const kCAEmitterLayerUnordered = @"unordered";
CAEmitterLayerRenderMode const kCAEmitterLayerOldestFirst = @"oldestFirst";
CAEmitterLayerRenderMode const kCAEmitterLayerOldestLast = @"oldestLast";
CAEmitterLayerRenderMode const kCAEmitterLayerBackToFront = @"backToFront";
CAEmitterLayerRenderMode const kCAEmitterLayerAdditive = @"additive";
CAGradientLayerType const kCAGradientLayerAxial = @"axial";
CAGradientLayerType const kCAGradientLayerRadial = @"radial";
CAGradientLayerType const kCAGradientLayerConic = @"conic";
CALayerContentsGravity const kCAGravityCenter = @"center";
CALayerContentsGravity const kCAGravityTop = @"top";
CALayerContentsGravity const kCAGravityBottom = @"bottom";
CALayerContentsGravity const kCAGravityLeft = @"left";
CALayerContentsGravity const kCAGravityRight = @"right";
CALayerContentsGravity const kCAGravityTopLeft = @"topLeft";
CALayerContentsGravity const kCAGravityTopRight = @"topRight";
CALayerContentsGravity const kCAGravityBottomLeft = @"bottomLeft";
CALayerContentsGravity const kCAGravityBottomRight = @"bottomRight";
CALayerContentsGravity const kCAGravityResize = @"resize";
CALayerContentsGravity const kCAGravityResizeAspect = @"resizeAspect";
CALayerContentsGravity const kCAGravityResizeAspectFill = @"resizeAspectFill";
CALayerContentsFormat const kCAContentsFormatRGBA8Uint = @"RGBA8";
CALayerContentsFormat const kCAContentsFormatRGBA16Float = @"RGBA16Float";
CALayerContentsFormat const kCAContentsFormatGray8Uint = @"Gray8";
CALayerContentsFormat const kCAContentsFormatAutomatic = @"Automatic";
CAToneMapMode const CAToneMapModeAutomatic = @"automatic";
CAToneMapMode const CAToneMapModeNever = @"never";
CAToneMapMode const CAToneMapModeIfSupported = @"ifSupported";
CADynamicRange const CADynamicRangeAutomatic = @"automatic";
CADynamicRange const CADynamicRangeStandard = @"standard";
CADynamicRange const CADynamicRangeConstrainedHigh = @"constrainedHigh";
CADynamicRange const CADynamicRangeHigh = @"high";
CALayerContentsFilter const kCAFilterNearest = @"nearest";
CALayerContentsFilter const kCAFilterLinear = @"linear";
CALayerContentsFilter const kCAFilterTrilinear = @"trilinear";
CALayerCornerCurve const kCACornerCurveCircular = @"circular";
CALayerCornerCurve const kCACornerCurveContinuous = @"continuous";
NSString * const kCAOnOrderIn = @"onOrderIn";
NSString * const kCAOnOrderOut = @"onOrderOut";
NSString * const kCATransition = @"transition";
CAMediaTimingFillMode const kCAFillModeBoth = @"both";
CAMediaTimingFillMode const kCAFillModeBackwards = @"backwards";
CAMediaTimingFillMode const kCAFillModeForwards = @"forwards";
CAMediaTimingFillMode const kCAFillModeRemoved = @"removed";
CAMediaTimingFunctionName const kCAMediaTimingFunctionLinear = @"linear";
CAMediaTimingFunctionName const kCAMediaTimingFunctionEaseIn = @"easeIn";
CAMediaTimingFunctionName const kCAMediaTimingFunctionEaseOut = @"easeOut";
CAMediaTimingFunctionName const kCAMediaTimingFunctionEaseInEaseOut = @"easeInEaseOut";
CAMediaTimingFunctionName const kCAMediaTimingFunctionDefault = @"default";
CAScrollLayerScrollMode const kCAScrollNone = @"none";
CAScrollLayerScrollMode const kCAScrollVertically = @"vertically";
CAScrollLayerScrollMode const kCAScrollHorizontally = @"horizontally";
CAScrollLayerScrollMode const kCAScrollBoth = @"both";
CAShapeLayerFillRule const kCAFillRuleNonZero = @"non-zero";
CAShapeLayerFillRule const kCAFillRuleEvenOdd = @"even-odd";
CAShapeLayerLineCap const kCALineCapButt = @"butt";
CAShapeLayerLineCap const kCALineCapRound = @"round";
CAShapeLayerLineCap const kCALineCapSquare = @"square";
CAShapeLayerLineJoin const kCALineJoinMiter = @"miter";
CAShapeLayerLineJoin const kCALineJoinRound = @"round";
CAShapeLayerLineJoin const kCALineJoinBevel = @"bevel";
CATextLayerTruncationMode const kCATruncationNone = @"none";
CATextLayerTruncationMode const kCATruncationStart = @"start";
CATextLayerTruncationMode const kCATruncationEnd = @"end";
CATextLayerTruncationMode const kCATruncationMiddle = @"middle";
CATextLayerAlignmentMode const kCAAlignmentNatural = @"natural";
CATextLayerAlignmentMode const kCAAlignmentLeft = @"left";
CATextLayerAlignmentMode const kCAAlignmentRight = @"right";
CATextLayerAlignmentMode const kCAAlignmentCenter = @"center";
CATextLayerAlignmentMode const kCAAlignmentJustified = @"justified";
NSString * const kCATransactionDisableActions = @"disableActions";
NSString * const kCATransactionAnimationDuration = @"animationDuration";
NSString * const kCATransactionAnimationTimingFunction = @"animationTimingFunction";
NSString * const kCATransactionCompletionBlock = @"completionBlock";
CAValueFunctionName const kCAValueFunctionRotateX = @"rotateX";
CAValueFunctionName const kCAValueFunctionRotateY = @"rotateY";
CAValueFunctionName const kCAValueFunctionRotateZ = @"rotateZ";
CAValueFunctionName const kCAValueFunctionScale = @"scale";
CAValueFunctionName const kCAValueFunctionScaleX = @"scaleX";
CAValueFunctionName const kCAValueFunctionScaleY = @"scaleY";
CAValueFunctionName const kCAValueFunctionScaleZ = @"scaleZ";
CAValueFunctionName const kCAValueFunctionTranslate = @"translate";
CAValueFunctionName const kCAValueFunctionTranslateX = @"translateX";
CAValueFunctionName const kCAValueFunctionTranslateY = @"translateY";
CAValueFunctionName const kCAValueFunctionTranslateZ = @"translateZ";

const CAFrameRateRange CAFrameRateRangeDefault = { 0, 0, 0 };

const CATransform3D CATransform3DIdentity = {
    1, 0, 0, 0,
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1
};
CAPackageType const kCAPackageTypeArchive = @"com.apple.coreanimation-archive";
CAPackageType const kCAPackageTypeCAMLFile = @"com.apple.coreanimation-caml";
CAPackageType const kCAPackageTypeCAMLBundle = @"com.apple.coreanimation-caml-bundle";

NSString * const kCARendererColorSpace = @"kCARendererColorSpace";
NSString * const kCARendererMetalCommandQueue = @"kCARendererMetalCommandQueue";

// Clang imports these SDK factory selectors as Swift initializers. Objective-C
// category thunks keep them class methods while the Swift code owns their state.
@interface CARenderer (FactoryImplementation)
+ (CARenderer *)_makeRendererWithMTLTexture:(id<MTLTexture>)texture options:(NSDictionary *)options;
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
+ (CARenderer *)_makeRendererWithCGLContext:(void *)context options:(NSDictionary *)options;
#endif
@end

@implementation CARenderer (FactoryBridge)
+ (CARenderer *)rendererWithMTLTexture:(id<MTLTexture>)texture options:(NSDictionary *)options {
    return [self _makeRendererWithMTLTexture:texture options:options];
}
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
+ (CARenderer *)rendererWithCGLContext:(void *)context options:(NSDictionary *)options {
    return [self _makeRendererWithCGLContext:context options:options];
}
#endif
@end

@interface CALayer (RemoteFactoryImplementation)
+ (CALayer *)_layerForRemoteClientId:(uint32_t)identifier;
@end
@implementation CALayer (CARemoteLayerServer)
+ (CALayer *)layerWithRemoteClientId:(uint32_t)identifier {
    return [self _layerForRemoteClientId:identifier];
}
@end

@implementation CALayer (LayerFactoryBridge)
+ (instancetype)layer {
    return [[self alloc] init];
}
@end

@implementation NSValue (CATransform3DAdditions)
+ (NSValue *)valueWithCATransform3D:(CATransform3D)transform {
    return [NSValue valueWithBytes:&transform objCType:@encode(CATransform3D)];
}

- (CATransform3D)CATransform3DValue {
    CATransform3D transform;
    [self getValue:&transform size:sizeof(transform)];
    return transform;
}
@end

// The header gives CAValueFunction two protected instance variables, which clients that subclass it
// find through these offset symbols. The class keeps them as its first two stored properties
// (see CAValueFunction.swift), after the superclass's isa pointer.
extern unsigned long CAValueFunctionStringOffset __asm__("_OBJC_IVAR_$_CAValueFunction._string");
extern unsigned long CAValueFunctionImplOffset __asm__("_OBJC_IVAR_$_CAValueFunction._impl");
__attribute__((visibility("default"), used, section("__DATA,__objc_ivar"))) unsigned long CAValueFunctionStringOffset = sizeof(void *);
__attribute__((visibility("default"), used, section("__DATA,__objc_ivar"))) unsigned long CAValueFunctionImplOffset = 2 * sizeof(void *);
