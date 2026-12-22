#pragma once
#include <os/availability.h>
#include <GLKit/GLKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

union _GLKMatrix2 {
    struct {
        float m00;
        float m01;
        float m10;
        float m11;
    };
    float m2[2][2];
    float m[4];
};
#else
union _GLKMatrix2;
#endif
typedef union _GLKMatrix2 GLKMatrix2;

union _GLKMatrix3 {
    struct {
        float m00;
        float m01;
        float m02;
        float m10;
        float m11;
        float m12;
        float m20;
        float m21;
        float m22;
    };
    float m[9];
};
typedef union _GLKMatrix3 GLKMatrix3;

union __attribute__((aligned(16))) _GLKMatrix4 {
    struct {
        float m00;
        float m01;
        float m02;
        float m03;
        float m10;
        float m11;
        float m12;
        float m13;
        float m20;
        float m21;
        float m22;
        float m23;
        float m30;
        float m31;
        float m32;
        float m33;
    };
    float m[16];
};
typedef union _GLKMatrix4 GLKMatrix4;

union __attribute__((aligned(8))) _GLKVector2 {
    struct {
        float x;
        float y;
    };
    struct {
        float s;
        float t;
    };
    float v[2];
};
typedef union _GLKVector2 GLKVector2;

union _GLKVector3 {
    struct {
        float x;
        float y;
        float z;
    };
    struct {
        float r;
        float g;
        float b;
    };
    struct {
        float s;
        float t;
        float p;
    };
    float v[3];
};
typedef union _GLKVector3 GLKVector3;

union __attribute__((aligned(16))) _GLKVector4 {
    struct {
        float x;
        float y;
        float z;
        float w;
    };
    struct {
        float r;
        float g;
        float b;
        float a;
    };
    struct {
        float s;
        float t;
        float p;
        float q;
    };
    float v[4];
};
typedef union _GLKVector4 GLKVector4;

union __attribute__((aligned(16))) _GLKQuaternion {
    struct {
        float x;
        float y;
        float z;
        float w;
    };
    struct {
        GLKVector3 v;
        float s;
    };
    float q[4];
};
typedef union _GLKQuaternion GLKQuaternion;

#ifdef __cplusplus
}
#endif
