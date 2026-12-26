/* Core Graphics' plain structures, declared here so that Core Foundation and
 * Foundation can use them without it. See "Core Graphics Data Types" in
 * Apple's documentation. */
#ifndef _SYSROOT_CF_CGTYPES_H
#define _SYSROOT_CF_CGTYPES_H

#include <CoreFoundation/CFBase.h>
#include <float.h>

/* A coordinate or length: a double on every 64-bit processor. */
#if !defined(__LP64__)
#error "CFCGTypes.h is written for 64-bit processors"
#endif
#define CGFLOAT_TYPE double
#define CGFLOAT_IS_DOUBLE 1
#define CGFLOAT_MIN DBL_MIN
#define CGFLOAT_MAX DBL_MAX
#define CGFLOAT_EPSILON DBL_EPSILON
#define CGFLOAT_DEFINED 1
typedef CGFLOAT_TYPE CGFloat;

/* A structure that Objective-C can make an NSValue of with @(). */
#if defined(__OBJC__) && __has_attribute(objc_boxable)
#define CF_BOXABLE __attribute__((__objc_boxable__))
#else
#define CF_BOXABLE
#endif

/* A place, an extent, a displacement, and an area at a place. */
struct CF_BOXABLE CGPoint {
    CGFloat x;
    CGFloat y;
};
typedef struct CGPoint CGPoint;

struct CF_BOXABLE CGSize {
    CGFloat width;
    CGFloat height;
};
typedef struct CGSize CGSize;

#define CGVECTOR_DEFINED 1
struct CF_BOXABLE CGVector {
    CGFloat dx;
    CGFloat dy;
};
typedef struct CGVector CGVector;

struct CF_BOXABLE CGRect {
    CGPoint origin;
    CGSize size;
};
typedef struct CGRect CGRect;

/* A side of a rectangle. */
typedef CF_CLOSED_ENUM(uint32_t, CGRectEdge) {
    CGRectMinXEdge,
    CGRectMinYEdge,
    CGRectMaxXEdge,
    CGRectMaxYEdge
};

/* The first two columns of a 3 by 3 matrix. */
typedef struct CGAffineTransform CGAffineTransform;
struct CGAffineTransform {
    CGFloat a, b;
    CGFloat c, d;
    CGFloat tx, ty;
};

/* The same taken apart: a scale, a shear along x, a turn in radians, and
 * then a move. Core Graphics converts between the two. */
#define CF_DEFINES_CGAFFINETRANSFORMCOMPONENTS
typedef struct CGAffineTransformComponents CGAffineTransformComponents;
struct CGAffineTransformComponents {
    CGSize scale;
    CGFloat horizontalShear;
    CGFloat rotation;
    CGVector translation;
};

#endif
