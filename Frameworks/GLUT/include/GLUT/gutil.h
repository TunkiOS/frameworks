#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>

#define gutDouble float

#ifdef __cplusplus
extern "C" {
#endif

extern void rot_axis_f(float omega, float axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void rot_about_axis_f(float angle, float axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void rot_omega_f(float axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void urot_axis_f(float m[4][4], float omega, float axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void urot_about_axis_f(float m[4][4], float angle, float axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void urot_omega_f(float m[4][4], float axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void rot_axis_d(double omega, double axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void rot_about_axis_d(double angle, double axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void rot_omega_d(double axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void urot_axis_d(double m[4][4], double omega, double axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void urot_about_axis_d(double m[4][4], double angle, double axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void urot_omega_d(double m[4][4], double axis[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void uview_direction_d(double m[4][4], double v21[3], double up[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void uview_direction_f(float m[4][4], float v21[3], float up[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void uviewpoint_d(double m[4][4], double v1[3], double v2[3], double up[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void uviewpoint_f(float m[4][4], float v1[3], float v2[3], float up[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
