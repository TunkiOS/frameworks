#pragma once
#include <os/availability.h>
#import <SceneKit/SCNGeometry.h>

@class NSFont;
@class NSBezierPath;
@class SCNGeometry;

#ifdef __cplusplus
extern "C" {
#endif

/// A rectangle in the xy plane, facing +z.
__attribute__((visibility("default")))
@interface SCNPlane : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)planeWithWidth:(CGFloat)width height:(CGFloat)height;
/// How far it goes along x.
@property (nonatomic) CGFloat width;
/// How far it goes along y.
@property (nonatomic) CGFloat height;
/// How many parts its width is in.
@property (nonatomic) NSInteger widthSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
/// How round the corners are.
@property (nonatomic) CGFloat cornerRadius API_AVAILABLE(macos(10.9));
/// How many parts each round corner is in.
@property (nonatomic) NSInteger cornerSegmentCount API_AVAILABLE(macos(10.9));
@end

/// A box around the middle.
__attribute__((visibility("default")))
@interface SCNBox : SCNGeometry
/// Makes one of a size, with round edges.
+ (nonnull instancetype)boxWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length chamferRadius:(CGFloat)chamferRadius;
/// How far it goes along x.
@property (nonatomic) CGFloat width;
/// How far it goes along y.
@property (nonatomic) CGFloat height;
/// How far it goes along z.
@property (nonatomic) CGFloat length;
/// How round the edges are.
@property (nonatomic) CGFloat chamferRadius;
/// How many parts its width is in.
@property (nonatomic) NSInteger widthSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
/// How many parts its length is in.
@property (nonatomic) NSInteger lengthSegmentCount;
/// How many parts each round edge is in.
@property (nonatomic) NSInteger chamferSegmentCount;
@end

/// A pyramid standing on the xz plane.
__attribute__((visibility("default")))
@interface SCNPyramid : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)pyramidWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length;
/// How far it goes along x.
@property (nonatomic) CGFloat width;
/// How far it goes along y.
@property (nonatomic) CGFloat height;
/// How far it goes along z.
@property (nonatomic) CGFloat length;
/// How many parts its width is in.
@property (nonatomic) NSInteger widthSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
/// How many parts its length is in.
@property (nonatomic) NSInteger lengthSegmentCount;
@end

/// A ball around the middle.
__attribute__((visibility("default")))
@interface SCNSphere : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)sphereWithRadius:(CGFloat)radius;
/// The distance from the middle to the surface.
@property (nonatomic) CGFloat radius;
/// Whether it is made of triangles of about one size, and not of rings.
@property (getter=isGeodesic, nonatomic) BOOL geodesic;
/// How finely it is made.
@property (nonatomic) NSInteger segmentCount;
@end

/// A cylinder along y.
__attribute__((visibility("default")))
@interface SCNCylinder : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)cylinderWithRadius:(CGFloat)radius height:(CGFloat)height;
/// The distance from the middle to the surface.
@property (nonatomic) CGFloat radius;
/// How far it goes along y.
@property (nonatomic) CGFloat height;
/// How many sides go around it.
@property (nonatomic) NSInteger radialSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
@end

/// A cone along y, whose top may be cut off.
__attribute__((visibility("default")))
@interface SCNCone : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)coneWithTopRadius:(CGFloat)topRadius bottomRadius:(CGFloat)bottomRadius height:(CGFloat)height;
/// The radius of the top; 0 for a point.
@property (nonatomic) CGFloat topRadius;
/// The radius of the bottom; 0 for a point.
@property (nonatomic) CGFloat bottomRadius;
/// How far it goes along y.
@property (nonatomic) CGFloat height;
/// How many sides go around it.
@property (nonatomic) NSInteger radialSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
@end

/// A pipe along y.
__attribute__((visibility("default")))
@interface SCNTube : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)tubeWithInnerRadius:(CGFloat)innerRadius outerRadius:(CGFloat)outerRadius height:(CGFloat)height;
/// The radius of the hole.
@property (nonatomic) CGFloat innerRadius;
/// The radius of the outside.
@property (nonatomic) CGFloat outerRadius;
/// How far it goes along y.
@property (nonatomic) CGFloat height;
/// How many sides go around it.
@property (nonatomic) NSInteger radialSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
@end

/// A cylinder along y with half a ball at each end.
__attribute__((visibility("default")))
@interface SCNCapsule : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)capsuleWithCapRadius:(CGFloat)capRadius height:(CGFloat)height;
/// The radius of the balls and the cylinder.
@property (nonatomic) CGFloat capRadius;
/// Its height, with the balls.
@property (nonatomic) CGFloat height;
/// How many sides go around it.
@property (nonatomic) NSInteger radialSegmentCount;
/// How many parts its height is in.
@property (nonatomic) NSInteger heightSegmentCount;
/// How many rings each half ball has.
@property (nonatomic) NSInteger capSegmentCount;
@end

/// A ring around y.
__attribute__((visibility("default")))
@interface SCNTorus : SCNGeometry
/// Makes one of a size.
+ (nonnull instancetype)torusWithRingRadius:(CGFloat)ringRadius pipeRadius:(CGFloat)pipeRadius;
/// The distance from the middle to the middle of the pipe.
@property (nonatomic) CGFloat ringRadius;
/// The radius of the pipe.
@property (nonatomic) CGFloat pipeRadius;
/// How many parts go around the ring.
@property (nonatomic) NSInteger ringSegmentCount;
/// How many sides the pipe has.
@property (nonatomic) NSInteger pipeSegmentCount;
@end

/// A level surface as wide as can be seen, which can mirror what is on it.
__attribute__((visibility("default")))
@interface SCNFloor : SCNGeometry
/// Makes one.
+ (nonnull instancetype)floor;
/// How much it mirrors, from 0 to 1.
@property (nonatomic) CGFloat reflectivity;
/// How far above the floor what it mirrors starts to fade.
@property (nonatomic) CGFloat reflectionFalloffStart;
/// How far above the floor nothing is mirrored; 0 for no end.
@property (nonatomic) CGFloat reflectionFalloffEnd;
/// The kinds of nodes it mirrors.
@property (nonatomic) NSUInteger reflectionCategoryBitMask API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How far it goes along x; 0 for no end.
@property (nonatomic) CGFloat width API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How far it goes along z; 0 for no end.
@property (nonatomic) CGFloat length API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How fine the mirrored picture is; 1 is as fine as the view.
@property (nonatomic) CGFloat reflectionResolutionScaleFactor API_AVAILABLE(macos(10.10));
@end

/// Letters with depth.
__attribute__((visibility("default")))
@interface SCNText : SCNGeometry
/// Makes one of a string.
+ (nonnull instancetype)textWithString:(nullable id)string extrusionDepth:(CGFloat)extrusionDepth;
/// How thick it is.
@property (nonatomic) CGFloat extrusionDepth;
/// What it says: a string, attributed if wanted.
@property (copy, nonatomic, nullable) id string;
/// The font, for a plain string.
@property (retain, nonatomic, null_resettable) NSFont *font;
/// Whether lines break at the frame's side.
@property (getter=isWrapped, nonatomic) BOOL wrapped;
/// The rectangle the text is laid out in; an empty one for none.
@property (nonatomic) CGRect containerFrame;
/// The size of the letters together.
@property (readonly, nonatomic) CGSize textSize;
/// How a line that is too long is cut.
@property (copy, nonatomic) NSString * _Nonnull truncationMode;
/// Where the lines go in the frame.
@property (copy, nonatomic) NSString * _Nonnull alignmentMode;
/// How round the edges are.
@property (nonatomic) CGFloat chamferRadius;
/// How many parts each round edge is in.
@property (nonatomic) NSInteger chamferSegmentCount API_DEPRECATED("No longer supported.", macos(10.8, 10.9)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// A path from (0, 1) to (1, 0) for the edges to follow; none for a quarter of a circle.
@property (copy, nonatomic, nullable) NSBezierPath *chamferProfile API_AVAILABLE(macos(10.9));
/// How far curves may be from the lines that stand for them.
@property (nonatomic) CGFloat flatness API_AVAILABLE(macos(10.9));
@end

enum __attribute__((enum_extensibility(open))) SCNChamferMode : NSInteger;
typedef enum SCNChamferMode SCNChamferMode;

/// Which edges are round.
enum API_AVAILABLE(macos(10.9)) SCNChamferMode : NSInteger {
    /// The front's and the back's.
    SCNChamferModeBoth,
    /// The front's.
    SCNChamferModeFront,
    /// The back's.
    SCNChamferModeBack
};

/// A path with depth.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNShape : SCNGeometry
/// Makes one of a path.
+ (nonnull instancetype)shapeWithPath:(nullable NSBezierPath *)path extrusionDepth:(CGFloat)extrusionDepth;
/// The path. It is filled by the even-odd rule.
@property (copy, nonatomic, nullable) NSBezierPath *path;
/// How thick it is.
@property (nonatomic) CGFloat extrusionDepth;
/// Which edges are round.
@property (nonatomic) SCNChamferMode chamferMode;
/// How round the edges are.
@property (nonatomic) CGFloat chamferRadius;
/// A path from (0, 1) to (1, 0) for the edges to follow; none for a quarter of a circle.
@property (copy, nonatomic, nullable) NSBezierPath *chamferProfile;
@end

#ifdef __cplusplus
}
#endif
