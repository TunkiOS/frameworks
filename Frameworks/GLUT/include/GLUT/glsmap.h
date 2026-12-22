#pragma once
#include <os/availability.h>
#include <OpenGL/gl.h>
#include <OpenGL/OpenGLAvailability.h>

typedef enum {
    SMAP_CLEAR_SMAP_TEXTURE = 1,
    SMAP_GENERATE_VIEW_MIPMAPS = 2,
    SMAP_GENERATE_SMAP_MIPMAPS = 4,
    SMAP_GENERATE_MIPMAPS = 6
} SphereMapFlags API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
extern "C" {
#endif

enum {
    SMAP_FRONT = 0,
    SMAP_TOP = 1,
    SMAP_BOTTOM = 2,
    SMAP_LEFT = 3,
    SMAP_RIGHT = 4,
    SMAP_BACK = 5
};
struct _SphereMap;
typedef struct _SphereMap SphereMap API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern SphereMap *smapCreateSphereMap(SphereMap *shareSmap) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapDestroySphereMap(SphereMap *smap) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapConfigureSphereMapMesh(SphereMap *smap, int steps, int rings, int edgeExtend) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetSphereMapTexObj(SphereMap *smap, GLuint texobj) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetViewTexObj(SphereMap *smap, GLuint texobj) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetViewTexObjs(SphereMap *smap, GLuint texobjs[6]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetSphereMapTexObj(SphereMap *smap, GLuint *texobj) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetViewTexObj(SphereMap *smap, GLuint *texobj) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetViewTexObjs(SphereMap *smap, GLuint texobjs[6]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetFlags(SphereMap *smap, SphereMapFlags flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetFlags(SphereMap *smap, SphereMapFlags *flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetViewOrigin(SphereMap *smap, GLint x, GLint y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetSphereMapOrigin(SphereMap *smap, GLint x, GLint y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetViewOrigin(SphereMap *smap, GLint *x, GLint *y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetSphereMapOrigin(SphereMap *smap, GLint *x, GLint *y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetEye(SphereMap *smap, GLfloat eyex, GLfloat eyey, GLfloat eyez) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetEyeVector(SphereMap *smap, GLfloat *eye) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetUp(SphereMap *smap, GLfloat upx, GLfloat upy, GLfloat upz) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetUpVector(SphereMap *smap, GLfloat *up) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetObject(SphereMap *smap, GLfloat objx, GLfloat objy, GLfloat objz) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetObjectVector(SphereMap *smap, GLfloat *obj) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetEye(SphereMap *smap, GLfloat *eyex, GLfloat *eyey, GLfloat *eyez) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetEyeVector(SphereMap *smap, GLfloat *eye) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetUp(SphereMap *smap, GLfloat *upx, GLfloat *upy, GLfloat *upz) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetUpVector(SphereMap *smap, GLfloat *up) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetObject(SphereMap *smap, GLfloat *objx, GLfloat *objy, GLfloat *objz) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetObjectVector(SphereMap *smap, GLfloat *obj) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetNearFar(SphereMap *smap, GLfloat viewNear, GLfloat viewFar) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetNearFar(SphereMap *smap, GLfloat *viewNear, GLfloat *viewFar) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetSphereMapTexDim(SphereMap *smap, GLsizei texdim) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetViewTexDim(SphereMap *smap, GLsizei texdim) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetSphereMapTexDim(SphereMap *smap, GLsizei *texdim) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetViewTexDim(SphereMap *smap, GLsizei *texdim) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetContextData(SphereMap *smap, void *context) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetContextData(SphereMap *smap, void **context) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetPositionLightsFunc(SphereMap *smap, void (*positionLights)(int, void *)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapSetDrawViewFunc(SphereMap *smap, void (*drawView)(int, void *)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetPositionLightsFunc(SphereMap *smap, void (**positionLights)(int, void *)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGetDrawViewFunc(SphereMap *smap, void (**drawView)(int, void *)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGenViewTex(SphereMap *smap, int view) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGenViewTexs(SphereMap *smap) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGenSphereMapFromViewTexs(SphereMap *smap) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGenSphereMap(SphereMap *smap) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapGenSphereMapWithOneViewTex(SphereMap *smap) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int smapRvecToSt(float rvec[3], float st[2]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void smapStToRvec(float *st, float *rvec) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
