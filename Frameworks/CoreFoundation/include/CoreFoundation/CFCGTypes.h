#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFCGTYPES__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFAvailability.h>
#include <float.h>
#include <stdint.h>

#define CGFLOAT_TYPE double
#define CGFLOAT_IS_DOUBLE 1

typedef double CGFloat;

#define CGFLOAT_DEFINED 1

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_boxable)) CGPoint {
    CGFloat x;
    CGFloat y;
};
struct CGPoint;
typedef struct CGPoint CGPoint;

struct __attribute__((objc_boxable)) CGSize {
    CGFloat width;
    CGFloat height;
};
struct CGSize;
typedef struct CGSize CGSize;

#define CGVECTOR_DEFINED 1

struct __attribute__((objc_boxable)) CGVector {
    CGFloat dx;
    CGFloat dy;
};
struct CGVector;
typedef struct CGVector CGVector;

struct __attribute__((objc_boxable)) CGRect {
    CGPoint origin;
    CGSize size;
};
struct CGRect;
typedef struct CGRect CGRect;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(closed))) CGRectEdge : uint32_t;
typedef enum CGRectEdge CGRectEdge;

enum CGRectEdge : uint32_t {
    CGRectMinXEdge,
    CGRectMinYEdge,
    CGRectMaxXEdge,
    CGRectMaxYEdge
};
#else
typedef uint32_t CGRectEdge;

enum {
    CGRectMinXEdge,
    CGRectMinYEdge,
    CGRectMaxXEdge,
    CGRectMaxYEdge
};
#endif
struct CGAffineTransform;
typedef struct CGAffineTransform CGAffineTransform;

struct CGAffineTransform {
    CGFloat a;
    CGFloat b;
    CGFloat c;
    CGFloat d;
    CGFloat tx;
    CGFloat ty;
};
struct CGAffineTransformComponents;
typedef struct CGAffineTransformComponents CGAffineTransformComponents __attribute__((swift_name("CGAffineTransform.Components")));

struct CGAffineTransformComponents {
    CGSize scale;
    CGFloat horizontalShear;
    CGFloat rotation;
    CGVector translation;
};

#ifdef __cplusplus
}
#endif
