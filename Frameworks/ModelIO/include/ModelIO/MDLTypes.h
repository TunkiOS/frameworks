#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>
#import <math.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The type of Alembic files.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeAlembic API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
/// The type of Wavefront OBJ files.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTType3dObject API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
/// The type of PLY files.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypePolygon API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
/// The type of STL files.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeStereolithography API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
/// The type of USD files.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeUniversalSceneDescription API_AVAILABLE(macos(10.12), ios(10.0), tvos(9.0));
/// The type of USDZ files.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeUniversalSceneDescriptionMobile API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
enum __attribute__((enum_extensibility(open))) MDLIndexBitDepth : NSUInteger;
typedef enum MDLIndexBitDepth MDLIndexBitDepth;

/// How large the numbers of vertices are.
enum MDLIndexBitDepth : NSUInteger {
    /// Not valid.
    MDLIndexBitDepthInvalid = 0,
    /// 8 bits.
    MDLIndexBitDepthUInt8 = 8,
    /// 8 bits.
    MDLIndexBitDepthUint8 = 8,
    /// 16 bits.
    MDLIndexBitDepthUInt16 = 16,
    /// 16 bits.
    MDLIndexBitDepthUint16 = 16,
    /// 32 bits.
    MDLIndexBitDepthUInt32 = 32,
    /// 32 bits.
    MDLIndexBitDepthUint32 = 32
};
enum __attribute__((enum_extensibility(open))) MDLGeometryType : NSInteger;
typedef enum MDLGeometryType MDLGeometryType;

/// What vertices make.
enum MDLGeometryType : NSInteger {
    /// Points.
    MDLGeometryTypePoints = 0,
    /// Lines.
    MDLGeometryTypeLines,
    /// Triangles.
    MDLGeometryTypeTriangles,
    /// Triangles, each with two vertices of the one before.
    MDLGeometryTypeTriangleStrips,
    /// Faces with four corners.
    MDLGeometryTypeQuads,
    /// Faces with any number of corners.
    MDLGeometryTypeVariableTopology
};
enum __attribute__((enum_extensibility(open))) MDLProbePlacement : NSInteger;
typedef enum MDLProbePlacement MDLProbePlacement;

/// Where to put probes.
enum MDLProbePlacement : NSInteger {
    /// At the same distance from each other.
    MDLProbePlacementUniformGrid = 0,
    /// More where the light changes.
    MDLProbePlacementIrradianceDistribution
};
enum __attribute__((enum_extensibility(open))) MDLDataPrecision : NSUInteger;
typedef enum MDLDataPrecision MDLDataPrecision;

/// How exact values are.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) MDLDataPrecision : NSUInteger {
    /// It isn't known.
    MDLDataPrecisionUndefined,
    /// Single precision.
    MDLDataPrecisionFloat,
    /// Double precision.
    MDLDataPrecisionDouble
};

/// Something with a name.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLNamed
/// The name.
@property (copy, nonatomic) NSString * _Nonnull name;
@end

/// Something that can be said about an object.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLComponent <NSObject>
@end

@class MDLObject;

/// Holds objects.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLObjectContainerComponent <MDLComponent, NSFastEnumeration>
/// Adds an object.
- (void)addObject:(nonnull MDLObject *)object;
/// Removes an object.
- (void)removeObject:(nonnull MDLObject *)object;
/// The object at an index, for subscripts.
- (nonnull MDLObject *)objectAtIndexedSubscript:(NSUInteger)index API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// How many there are.
@property (readonly) NSUInteger count API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
/// The objects.
@property (readonly, retain, nonatomic) NSArray<MDLObject *> * _Nonnull objects;
@end

/// A box whose edges go along the axes.
typedef struct __attribute__((visibility("default"))) {
    /// Its highest corner.
    vector_float3 maxBounds;
    /// Its lowest corner.
    vector_float3 minBounds;
} MDLAxisAlignedBoundingBox;

#ifdef __cplusplus
}
#endif
