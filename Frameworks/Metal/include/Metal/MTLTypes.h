#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

typedef struct {
    NSUInteger x;
    NSUInteger y;
    NSUInteger z;
} MTLOrigin;
NS_INLINE MTLOrigin MTLOriginMake(NSUInteger x, NSUInteger y, NSUInteger z) { return (MTLOrigin){.x = x, .y = y, .z = z}; }

typedef struct {
    NSUInteger width;
    NSUInteger height;
    NSUInteger depth;
} MTLSize;
NS_INLINE MTLSize MTLSizeMake(NSUInteger width, NSUInteger height, NSUInteger depth) { return (MTLSize){.width = width, .height = height, .depth = depth}; }

typedef struct {
    MTLOrigin origin;
    MTLSize size;
} MTLRegion;
NS_INLINE MTLRegion MTLRegionMake3D(NSUInteger x, NSUInteger y, NSUInteger z, NSUInteger width, NSUInteger height, NSUInteger depth) {
    return (MTLRegion){.origin = MTLOriginMake(x, y, z), .size = MTLSizeMake(width, height, depth)};
}
NS_INLINE MTLRegion MTLRegionMake2D(NSUInteger x, NSUInteger y, NSUInteger width, NSUInteger height) { return MTLRegionMake3D(x, y, 0, width, height, 1); }
NS_INLINE MTLRegion MTLRegionMake1D(NSUInteger x, NSUInteger width) { return MTLRegionMake3D(x, 0, 0, width, 1, 1); }

typedef struct {
    float x;
    float y;
} MTLSamplePosition;
NS_INLINE MTLSamplePosition MTLSamplePositionMake(float x, float y) { return (MTLSamplePosition){.x = x, .y = y}; }
typedef MTLSamplePosition MTLCoordinate2D;
NS_INLINE MTLCoordinate2D MTLCoordinate2DMake(float x, float y) { return (MTLCoordinate2D){.x = x, .y = y}; }

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLContentionRelief : NSInteger;
typedef enum MTLContentionRelief MTLContentionRelief;

enum API_AVAILABLE(macos(27.0), ios(27.0)) MTLContentionRelief : NSInteger {
    MTLContentionReliefAutomatic = 0,
    MTLContentionReliefNone = 1
};

struct MTLResourceID {
    uint64_t _impl;
};
typedef struct MTLResourceID MTLResourceID API_AVAILABLE(macos(13.0), ios(16.0));

#ifdef __cplusplus
}
#endif
