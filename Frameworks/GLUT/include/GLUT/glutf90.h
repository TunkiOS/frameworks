#pragma once
#include <os/availability.h>
#include <GLUT/glut.h>

#define GLUT_FCB_DISPLAY 0
#define GLUT_FCB_RESHAPE 1
#define GLUT_FCB_MOUSE 2
#define GLUT_FCB_MOTION 3
#define GLUT_FCB_PASSIVE 4
#define GLUT_FCB_ENTRY 5
#define GLUT_FCB_KEYBOARD 6
#define GLUT_FCB_KEYBOARD_UP 7
#define GLUT_FCB_WINDOW_STATUS 8
#define GLUT_FCB_VISIBILITY 9
#define GLUT_FCB_SPECIAL 10
#define GLUT_FCB_SPECIAL_UP 11
#define GLUT_FCB_BUTTON_BOX 12
#define GLUT_FCB_DIALS 13
#define GLUT_FCB_SPACE_MOTION 14
#define GLUT_FCB_SPACE_ROTATE 15
#define GLUT_FCB_SPACE_BUTTON 16
#define GLUT_FCB_TABLET_MOTION 17
#define GLUT_FCB_TABLET_BUTTON 18
#define GLUT_FCB_JOYSTICK 19
#define GLUT_FCB_WMCLOSE 20
#define GLUT_FCB_OVERLAY_DISPLAY 100
#define GLUT_FCB_SELECT 101
#define GLUT_FCB_TIMER 102

typedef void (*GLUTdisplayFCB)(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTwmcloseFCB)(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTreshapeFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTkeyboardFCB)(int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTmouseFCB)(int *, int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTmotionFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTpassiveFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTentryFCB)(int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTwindowStatusFCB)(int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTvisibilityFCB)(int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTspecialFCB)(int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTbuttonBoxFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTdialsFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTspaceMotionFCB)(int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTspaceRotateFCB)(int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTspaceButtonFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTtabletMotionFCB)(int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTtabletButtonFCB)(int *, int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTjoystickFCB)(unsigned int *, int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTselectFCB)(int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTtimerFCB)(int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTmenuStateFCB)(int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTmenuStatusFCB)(int *, int *, int *) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void (*GLUTidleFCB)(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
extern "C" {
#endif

extern void *__glutGetFCB(int which) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void __glutSetFCB(int which, void *func) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
