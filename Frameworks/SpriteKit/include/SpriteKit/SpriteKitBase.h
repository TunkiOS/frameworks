#pragma once
/// A configuration flag, defined to 1 unless the program defines it first. Kept because the SDK's headers define it; nothing here depends on it.
#ifndef PHYSICSKIT_MINUS_GL_IMPORTS
#define PHYSICSKIT_MINUS_GL_IMPORTS 1
#endif
#import <Availability.h>
#import <TargetConditionals.h>
#import <CoreGraphics/CGGeometry.h>
#import <Foundation/Foundation.h>
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <AppKit/AppKit.h>
#endif

/// 1 on platforms that have SKView and SKRenderer (macOS, and UIKit platforms other than watchOS), 0 elsewhere.
#if TARGET_OS_OSX || (__has_include(<UIKit/UIView.h>) && !TARGET_OS_WATCH)
#define SKVIEW_AVAILABLE 1
#else
#define SKVIEW_AVAILABLE 0
#endif

/// Marks a class, function or constant as exported from the framework, with C linkage under C++.
#ifdef __cplusplus
#define SK_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define SK_EXPORT extern __attribute__((visibility("default")))
#endif

/// An older way to state the first macOS version with a declaration; the same as `__OSX_AVAILABLE_STARTING`.
#define SK_AVAILABLE __OSX_AVAILABLE_STARTING
/// Links a symbol weakly, so a program still loads on systems where it is missing; its address is then NULL.
#define SK_WEAK_LINK __attribute__((weak_import))

/// The color class the framework takes and returns: UIColor on UIKit platforms, NSColor on macOS.
#if TARGET_OS_IPHONE
#define SKColor UIColor
#else
#define SKColor NSColor
#endif

/// Three 32-bit floats as a clang vector, the same type simd names `vector_float3`; used for field forces, directions and 3D points.
typedef float vector_float3 __attribute__((__ext_vector_type__(3)));

/// A direction and length in two dimensions, as x and y components; physics uses it for gravity, forces, impulses and velocities.
#ifndef CGVECTOR_DEFINED
#define CGVECTOR_DEFINED 1
struct CGVector {
    CGFloat dx;
    CGFloat dy;
};
typedef struct CGVector CGVector;
CG_INLINE CGVector CGVectorMake(CGFloat dx, CGFloat dy) {
    CGVector vector; vector.dx = dx; vector.dy = dy; return vector;
}
#endif
