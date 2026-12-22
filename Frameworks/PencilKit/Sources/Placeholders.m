// Placeholder bodies for what PencilKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PencilKit/PencilKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PencilKit: %s is not implemented\n", name);
    abort();
}


@implementation PKConvertedBezierPoint
- (NSInteger)index { Stop(__func__); }
- (NSInteger)pointCount { Stop(__func__); }
- (CGPoint)location { Stop(__func__); }
- (NSInteger)bezierSegmentIndex { Stop(__func__); }
@end

@implementation PKDrawing
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithStrokes:(nonnull NSArray<PKStroke *> *)strokes { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull NSData *)dataRepresentation { Stop(__func__); }
- (NSArray<PKStroke *> *)strokes { Stop(__func__); }
- (CGRect)bounds { Stop(__func__); }
- (PKContentVersion)requiredContentVersion { Stop(__func__); }
- (nonnull NSImage *)imageFromRect:(CGRect)rect scale:(CGFloat)scale { Stop(__func__); }
- (nonnull PKDrawing *)drawingByApplyingTransform:(CGAffineTransform)transform { Stop(__func__); }
- (nonnull PKDrawing *)drawingByAppendingDrawing:(nonnull PKDrawing *)drawing { Stop(__func__); }
- (nonnull PKDrawing *)drawingByAppendingStrokes:(nonnull NSArray<PKStroke *> *)strokes { Stop(__func__); }
- (nonnull PKDrawing *)drawingByErasingStrokePath:(nonnull PKStrokePath *)eraserPath mask:(nullable NSBezierPath *)mask transform:(CGAffineTransform)transform { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PKEraserTool
- (PKEraserType)eraserType { Stop(__func__); }
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType { Stop(__func__); }
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType width:(CGFloat)width { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
+ (CGFloat)defaultWidthForEraserType:(PKEraserType)eraserType { Stop(__func__); }
+ (CGFloat)minimumWidthForEraserType:(PKEraserType)eraserType { Stop(__func__); }
+ (CGFloat)maximumWidthForEraserType:(PKEraserType)eraserType { Stop(__func__); }
@end

@implementation PKFloatRange
- (CGFloat)lowerBound { Stop(__func__); }
- (CGFloat)upperBound { Stop(__func__); }
- (nonnull instancetype)initWithLowerBound:(CGFloat)lowerBound upperBound:(CGFloat)upperBound { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PKInk
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color { Stop(__func__); }
- (PKInkType)inkType { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
- (PKContentVersion)requiredContentVersion { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PKInkingTool
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color width:(CGFloat)width { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color width:(CGFloat)width azimuth:(CGFloat)angle { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color { Stop(__func__); }
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink width:(CGFloat)width { Stop(__func__); }
+ (CGFloat)defaultWidthForInkType:(nonnull PKInkType)inkType { Stop(__func__); }
+ (CGFloat)minimumWidthForInkType:(nonnull PKInkType)inkType { Stop(__func__); }
+ (CGFloat)maximumWidthForInkType:(nonnull PKInkType)inkType { Stop(__func__); }
- (PKInkType)inkType { Stop(__func__); }
+ (nonnull CGColorRef)invertColor:(nonnull CGColorRef)color { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
- (CGFloat)azimuth { Stop(__func__); }
- (PKInk *)ink { Stop(__func__); }
- (PKContentVersion)requiredContentVersion { Stop(__func__); }
@end

@implementation PKLassoTool
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation PKStroke
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink strokePath:(nonnull PKStrokePath *)strokePath transform:(CGAffineTransform)transform mask:(nullable NSBezierPath *)mask { Stop(__func__); }
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink strokePath:(nonnull PKStrokePath *)strokePath transform:(CGAffineTransform)transform mask:(nullable NSBezierPath *)mask randomSeed:(uint32_t)randomSeed { Stop(__func__); }
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink strokePath:(nonnull PKStrokePath *)strokePath transform:(CGAffineTransform)transform mask:(nullable NSBezierPath *)mask randomSeed:(uint32_t)randomSeed strokeID:(nonnull NSUUID *)strokeID renderGroupID:(nullable NSUUID *)renderGroupID renderState:(nullable PKStrokeRenderState *)renderState { Stop(__func__); }
- (PKContentVersion)requiredContentVersion { Stop(__func__); }
- (PKInk *)ink { Stop(__func__); }
- (NSUUID *)strokeID { Stop(__func__); }
- (CGAffineTransform)transform { Stop(__func__); }
- (PKStrokePath *)path { Stop(__func__); }
- (NSBezierPath *)mask { Stop(__func__); }
- (CGRect)renderBounds { Stop(__func__); }
- (NSArray<PKFloatRange *> *)maskedPathRanges { Stop(__func__); }
- (uint32_t)randomSeed { Stop(__func__); }
- (NSUUID *)renderGroupID { Stop(__func__); }
- (PKStrokeRenderState *)renderState { Stop(__func__); }
- (nonnull PKStroke *)substrokeWithRange:(nonnull PKFloatRange *)range { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PKStrokePath
- (nonnull instancetype)initWithControlPoints:(nonnull NSArray<PKStrokePoint *> *)controlPoints creationDate:(nonnull NSDate *)creationDate { Stop(__func__); }
- (nonnull instancetype)initWithControlPoints:(nonnull NSArray<PKStrokePoint *> *)controlPoints creationDate:(nonnull NSDate *)creationDate strokePathID:(nonnull NSUUID *)strokePathID { Stop(__func__); }
- (nonnull instancetype)initWithBezierPath:(nonnull CGPathRef)bezierPath creationDate:(nonnull NSDate *)creationDate pointProvider:(nonnull PKStrokePoint * _Nonnull (^)(PKConvertedBezierPoint * _Nonnull))pointProvider { Stop(__func__); }
- (NSUUID *)strokePathID { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (CGPathRef)bezierRepresentation { Stop(__func__); }
- (nonnull PKStrokePath *)subpathWithRange:(nonnull PKFloatRange *)range { Stop(__func__); }
- (nonnull PKStrokePoint *)pointAtIndex:(NSUInteger)i { Stop(__func__); }
- (nonnull PKStrokePoint *)objectAtIndexedSubscript:(NSUInteger)i { Stop(__func__); }
- (CGPoint)interpolatedLocationAt:(CGFloat)parametricValue { Stop(__func__); }
- (nonnull PKStrokePoint *)interpolatedPointAt:(CGFloat)parametricValue { Stop(__func__); }
- (void)enumerateInterpolatedPointsInRange:(nonnull PKFloatRange *)range strideByDistance:(CGFloat)distanceStep usingBlock:(nonnull void (^)(PKStrokePoint * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateInterpolatedPointsInRange:(nonnull PKFloatRange *)range strideByTime:(NSTimeInterval)timeStep usingBlock:(nonnull void (^)(PKStrokePoint * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateInterpolatedPointsInRange:(nonnull PKFloatRange *)range strideByParametricStep:(CGFloat)parametricStep usingBlock:(nonnull void (^)(PKStrokePoint * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (CGFloat)parametricValue:(CGFloat)parametricValue offsetByDistance:(CGFloat)distanceStep { Stop(__func__); }
- (CGFloat)parametricValue:(CGFloat)parametricValue offsetByTime:(NSTimeInterval)timeStep { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PKStrokePoint
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude { Stop(__func__); }
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude secondaryScale:(CGFloat)secondaryScale { Stop(__func__); }
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude secondaryScale:(CGFloat)secondaryScale threshold:(CGFloat)threshold { Stop(__func__); }
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude secondaryScale:(CGFloat)secondaryScale threshold:(CGFloat)threshold lateralJitter:(CGFloat)lateralJitter { Stop(__func__); }
- (CGPoint)location { Stop(__func__); }
- (NSTimeInterval)timeOffset { Stop(__func__); }
- (CGSize)size { Stop(__func__); }
- (CGFloat)opacity { Stop(__func__); }
- (CGFloat)force { Stop(__func__); }
- (CGFloat)azimuth { Stop(__func__); }
- (CGFloat)altitude { Stop(__func__); }
- (CGFloat)secondaryScale { Stop(__func__); }
- (CGFloat)threshold { Stop(__func__); }
- (CGFloat)lateralJitter { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PKStrokeRenderState
- (CGPoint)grainOffset { Stop(__func__); }
- (void)setGrainOffset:(CGPoint)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PKTool
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PKToolPickerEraserItem
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType { Stop(__func__); }
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType width:(CGFloat)width { Stop(__func__); }
- (PKEraserTool *)eraserTool { Stop(__func__); }
@end

@implementation PKToolPickerInkingItem
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType width:(CGFloat)width { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color width:(CGFloat)width { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color width:(CGFloat)width identifier:(nullable NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color width:(CGFloat)width azimuth:(CGFloat)azimuth identifier:(nullable NSString *)identifier { Stop(__func__); }
- (PKInkingTool *)inkingTool { Stop(__func__); }
- (BOOL)allowsColorSelection { Stop(__func__); }
- (void)setAllowsColorSelection:(BOOL)value { Stop(__func__); }
@end

@implementation PKToolPickerItem
- (NSString *)identifier { Stop(__func__); }
- (PKTool *)tool { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
