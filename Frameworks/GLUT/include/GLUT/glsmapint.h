#pragma once
#include <os/availability.h>
#include <GLUT/glsmap.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    X = 0,
    Y = 1,
    Z = 2
};

struct _STXY {
    GLfloat s;
    GLfloat t;
    GLfloat x;
    GLfloat y;
};
typedef struct _STXY STXY API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

struct _SphereMapMesh {
    int refcnt;
    int steps;
    int rings;
    int edgeExtend;
    STXY *face;
    STXY *back;
};
typedef struct _SphereMapMesh SphereMapMesh API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.9)) _SphereMap {
    SphereMapMesh *mesh;
    GLuint smapTexObj;
    GLuint viewTexObjs[6];
    GLuint viewTexObj;
    SphereMapFlags flags;
    int viewTexDim;
    int smapTexDim;
    int viewOrigin[2];
    int smapOrigin[2];
    GLfloat eye[3];
    GLfloat up[3];
    GLfloat obj[3];
    GLfloat viewNear;
    GLfloat viewFar;
    void (*positionLights)(int, void *);
    void (*drawView)(int, void *);
    void *context;
};
extern void __smapDrawSphereMapMeshSide(SphereMapMesh *mesh, int side) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void __smapDrawSphereMapMeshBack(SphereMapMesh *mesh) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void __smapValidateSphereMapMesh(SphereMapMesh *mesh) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
