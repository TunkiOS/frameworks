#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>
#import <math.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeAlembic API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTType3dObject API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypePolygon API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeStereolithography API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeUniversalSceneDescription API_AVAILABLE(macos(10.12), ios(10.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull kUTTypeUniversalSceneDescriptionMobile API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
enum __attribute__((enum_extensibility(open))) MDLIndexBitDepth : NSUInteger;
typedef enum MDLIndexBitDepth MDLIndexBitDepth;

enum MDLIndexBitDepth : NSUInteger {
    MDLIndexBitDepthInvalid = 0,
    MDLIndexBitDepthUInt8 = 8,
    MDLIndexBitDepthUint8 = 8,
    MDLIndexBitDepthUInt16 = 16,
    MDLIndexBitDepthUint16 = 16,
    MDLIndexBitDepthUInt32 = 32,
    MDLIndexBitDepthUint32 = 32
};
enum __attribute__((enum_extensibility(open))) MDLGeometryType : NSInteger;
typedef enum MDLGeometryType MDLGeometryType;

enum MDLGeometryType : NSInteger {
    MDLGeometryTypePoints = 0,
    MDLGeometryTypeLines,
    MDLGeometryTypeTriangles,
    MDLGeometryTypeTriangleStrips,
    MDLGeometryTypeQuads,
    MDLGeometryTypeVariableTopology
};
enum __attribute__((enum_extensibility(open))) MDLProbePlacement : NSInteger;
typedef enum MDLProbePlacement MDLProbePlacement;

enum MDLProbePlacement : NSInteger {
    MDLProbePlacementUniformGrid = 0,
    MDLProbePlacementIrradianceDistribution
};
enum __attribute__((enum_extensibility(open))) MDLDataPrecision : NSUInteger;
typedef enum MDLDataPrecision MDLDataPrecision;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) MDLDataPrecision : NSUInteger {
    MDLDataPrecisionUndefined,
    MDLDataPrecisionFloat,
    MDLDataPrecisionDouble
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLNamed
@property (copy, nonatomic) NSString * _Nonnull name;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLComponent <NSObject>
@end

@class MDLObject;

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLObjectContainerComponent <MDLComponent, NSFastEnumeration>
- (void)addObject:(nonnull MDLObject *)object;
- (void)removeObject:(nonnull MDLObject *)object;
- (nonnull MDLObject *)objectAtIndexedSubscript:(NSUInteger)index API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@property (readonly) NSUInteger count API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@property (readonly, retain, nonatomic) NSArray<MDLObject *> * _Nonnull objects;
@end

typedef struct __attribute__((visibility("default"))) {
    vector_float3 maxBounds;
    vector_float3 minBounds;
} MDLAxisAlignedBoundingBox;

#ifdef __cplusplus
}
#endif
