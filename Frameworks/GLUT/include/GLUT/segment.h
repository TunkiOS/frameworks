#pragma once
#include <os/availability.h>
#include <GLUT/tube.h>

#ifdef __cplusplus
extern "C" {
#endif

extern void draw_segment_plain(int ncp, double front_contour[][3], double back_contour[][3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_segment_color(int ncp, double front_contour[][3], double back_contour[][3], float color_last[3], float color_next[3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_segment_edge_n(int ncp, double front_contour[][3], double back_contour[][3], double norm_cont[][3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_segment_c_and_edge_n(int ncp, double front_contour[][3], double back_contour[][3], double norm_cont[][3], float color_last[3], float color_next[3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_segment_facet_n(int ncp, double front_contour[][3], double back_contour[][3], double norm_cont[][3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_segment_c_and_facet_n(int ncp, double front_contour[][3], double back_contour[][3], double norm_cont[][3], float color_last[3], float color_next[3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_binorm_segment_edge_n(int ncp, double front_contour[][3], double back_contour[][3], double front_norm[][3], double back_norm[][3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_binorm_segment_c_and_edge_n(int ncp, double front_contour[][3], double back_contour[][3], double front_norm[][3], double back_norm[][3], float color_last[3], float color_next[3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_binorm_segment_facet_n(int ncp, double front_contour[][3], double back_contour[][3], double front_norm[][3], double back_norm[][3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_binorm_segment_c_and_facet_n(int ncp, double front_contour[][3], double back_contour[][3], double front_norm[][3], double back_norm[][3], float color_last[3], float color_next[3], int inext, double len) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void draw_angle_style_back_cap(int ncp, double bi[3], double point_array[][3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
