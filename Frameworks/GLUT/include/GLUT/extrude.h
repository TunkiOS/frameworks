#pragma once
#include <os/availability.h>
#include <GLUT/port.h>
#include <OpenGL/OpenGLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern void up_sanity_check(double up[3], int npoints, double point_array[][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_raw_style_end_cap(int ncp, double contour[][2], double zval, int frontwards) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_round_style_cap_callback(int iloop, double cap[][3], float face_color[3], double cut_vector[3], double bisect_vector[3], double norms[][3], int frontwards) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_angle_style_front_cap(int ncp, double bi[3], double point_array[][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void extrusion_raw_join(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double xform_array[][2][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void extrusion_round_or_cut_join(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double xform_array[][2][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void extrusion_angle_join(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double xform_array[][2][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
