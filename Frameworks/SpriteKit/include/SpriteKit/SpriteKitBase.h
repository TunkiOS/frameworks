#pragma once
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

/// Nonzero where a view class for scenes exists.
#if TARGET_OS_OSX || (__has_include(<UIKit/UIView.h>) && !TARGET_OS_WATCH)
#define SKVIEW_AVAILABLE 1
#else
#define SKVIEW_AVAILABLE 0
#endif

/// Visibility of the framework's public classes and data.
#ifdef __cplusplus
#define SK_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define SK_EXPORT extern __attribute__((visibility("default")))
#endif

/// Availability spelling kept for old declarations.
#define SK_AVAILABLE __OSX_AVAILABLE_STARTING
/// Marks a symbol that may be absent at run time.
#define SK_WEAK_LINK __attribute__((weak_import))

/// The platform's color class: UIColor on iOS and NSColor on macOS.
#if TARGET_OS_IPHONE
#define SKColor UIColor
#else
#define SKColor NSColor
#endif

/// A vector of three floats, used for uniform values.
typedef float vector_float3 __attribute__((__ext_vector_type__(3)));

/// A two-dimensional vector.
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
