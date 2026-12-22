#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>

#define GLE_API_VERSION 228

typedef double gleAffine[2][3] API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#define TUBE_JN_RAW 0x1
#define TUBE_JN_ANGLE 0x2
#define TUBE_JN_CUT 0x3
#define TUBE_JN_ROUND 0x4
#define TUBE_JN_MASK 0xf
#define TUBE_JN_CAP 0x10
#define TUBE_NORM_FACET 0x100
#define TUBE_NORM_EDGE 0x200
#define TUBE_NORM_PATH_EDGE 0x400
#define TUBE_NORM_MASK 0xf00
#define TUBE_CONTOUR_CLOSED 0x1000
#define GLE_TEXTURE_ENABLE 0x10000
#define GLE_TEXTURE_STYLE_MASK 0xff
#define GLE_TEXTURE_VERTEX_FLAT 1
#define GLE_TEXTURE_NORMAL_FLAT 2
#define GLE_TEXTURE_VERTEX_CYL 3
#define GLE_TEXTURE_NORMAL_CYL 4
#define GLE_TEXTURE_VERTEX_SPH 5
#define GLE_TEXTURE_NORMAL_SPH 6
#define GLE_TEXTURE_VERTEX_MODEL_FLAT 7
#define GLE_TEXTURE_NORMAL_MODEL_FLAT 8
#define GLE_TEXTURE_VERTEX_MODEL_CYL 9
#define GLE_TEXTURE_NORMAL_MODEL_CYL 10
#define GLE_TEXTURE_VERTEX_MODEL_SPH 11
#define GLE_TEXTURE_NORMAL_MODEL_SPH 12

#ifdef __cplusplus
extern "C" {
#endif

extern int gleGetJoinStyle(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleSetJoinStyle(int style) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int gleGetNumSlices(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleSetNumSlices(int slices) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glePolyCylinder(int npoints, double point_array[][3], float color_array[][3], double radius) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glePolyCone(int npoints, double point_array[][3], float color_array[][3], double radius_array[]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleExtrusion(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleTwistExtrusion(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double twist_array[]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleSuperExtrusion(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double xform_array[][2][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleSpiral(int ncp, double contour[][2], double cont_normal[][2], double up[3], double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleLathe(int ncp, double contour[][2], double cont_normal[][2], double up[3], double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleHelicoid(double rToroid, double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleToroid(double rToroid, double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleScrew(int ncp, double contour[][2], double cont_normal[][2], double up[3], double startz, double endz, double twist) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gleTextureMode(int mode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
