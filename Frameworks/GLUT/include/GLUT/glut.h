#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>
#include <OpenGL/gl.h>
#include <OpenGL/glu.h>

#define GLUT_API_VERSION 5
#define GLUT_XLIB_IMPLEMENTATION 15
#define GLUT_MACOSX_IMPLEMENTATION 4
#define GLUT_RGB 0
#define GLUT_RGBA GLUT_RGB
#define GLUT_INDEX 1
#define GLUT_SINGLE 0
#define GLUT_DOUBLE 2
#define GLUT_ACCUM 4
#define GLUT_ALPHA 8
#define GLUT_DEPTH 16
#define GLUT_STENCIL 32
#define GLUT_MULTISAMPLE 128
#define GLUT_STEREO 256
#define GLUT_LUMINANCE 512
#define GLUT_NO_RECOVERY 1024
#define GLUT_3_2_CORE_PROFILE 2048
#define GLUT_LEFT_BUTTON 0
#define GLUT_MIDDLE_BUTTON 1
#define GLUT_RIGHT_BUTTON 2
#define GLUT_DOWN 0
#define GLUT_UP 1
#define GLUT_KEY_F1 1
#define GLUT_KEY_F2 2
#define GLUT_KEY_F3 3
#define GLUT_KEY_F4 4
#define GLUT_KEY_F5 5
#define GLUT_KEY_F6 6
#define GLUT_KEY_F7 7
#define GLUT_KEY_F8 8
#define GLUT_KEY_F9 9
#define GLUT_KEY_F10 10
#define GLUT_KEY_F11 11
#define GLUT_KEY_F12 12
#define GLUT_KEY_LEFT 100
#define GLUT_KEY_UP 101
#define GLUT_KEY_RIGHT 102
#define GLUT_KEY_DOWN 103
#define GLUT_KEY_PAGE_UP 104
#define GLUT_KEY_PAGE_DOWN 105
#define GLUT_KEY_HOME 106
#define GLUT_KEY_END 107
#define GLUT_KEY_INSERT 108
#define GLUT_LEFT 0
#define GLUT_ENTERED 1
#define GLUT_MENU_NOT_IN_USE 0
#define GLUT_MENU_IN_USE 1
#define GLUT_NOT_VISIBLE 0
#define GLUT_VISIBLE 1
#define GLUT_HIDDEN 0
#define GLUT_FULLY_RETAINED 1
#define GLUT_PARTIALLY_RETAINED 2
#define GLUT_FULLY_COVERED 3
#define GLUT_RED 0
#define GLUT_GREEN 1
#define GLUT_BLUE 2
#define GLUT_NORMAL 0
#define GLUT_OVERLAY 1

#ifdef __cplusplus
extern "C" {
#endif

extern void *glutStrokeRoman;
extern void *glutStrokeMonoRoman;
extern void *glutBitmap9By15;
extern void *glutBitmap8By13;
extern void *glutBitmapTimesRoman10;
extern void *glutBitmapTimesRoman24;
extern void *glutBitmapHelvetica10;
extern void *glutBitmapHelvetica12;
extern void *glutBitmapHelvetica18;

#define GLUT_WINDOW_X 100
#define GLUT_WINDOW_Y 101
#define GLUT_WINDOW_WIDTH 102
#define GLUT_WINDOW_HEIGHT 103
#define GLUT_WINDOW_BUFFER_SIZE 104
#define GLUT_WINDOW_STENCIL_SIZE 105
#define GLUT_WINDOW_DEPTH_SIZE 106
#define GLUT_WINDOW_RED_SIZE 107
#define GLUT_WINDOW_GREEN_SIZE 108
#define GLUT_WINDOW_BLUE_SIZE 109
#define GLUT_WINDOW_ALPHA_SIZE 110
#define GLUT_WINDOW_ACCUM_RED_SIZE 111
#define GLUT_WINDOW_ACCUM_GREEN_SIZE 112
#define GLUT_WINDOW_ACCUM_BLUE_SIZE 113
#define GLUT_WINDOW_ACCUM_ALPHA_SIZE 114
#define GLUT_WINDOW_DOUBLEBUFFER 115
#define GLUT_WINDOW_RGBA 116
#define GLUT_WINDOW_PARENT 117
#define GLUT_WINDOW_NUM_CHILDREN 118
#define GLUT_WINDOW_COLORMAP_SIZE 119
#define GLUT_WINDOW_NUM_SAMPLES 120
#define GLUT_WINDOW_STEREO 121
#define GLUT_WINDOW_CURSOR 122
#define GLUT_SCREEN_WIDTH 200
#define GLUT_SCREEN_HEIGHT 201
#define GLUT_SCREEN_WIDTH_MM 202
#define GLUT_SCREEN_HEIGHT_MM 203
#define GLUT_MENU_NUM_ITEMS 300
#define GLUT_DISPLAY_MODE_POSSIBLE 400
#define GLUT_INIT_WINDOW_X 500
#define GLUT_INIT_WINDOW_Y 501
#define GLUT_INIT_WINDOW_WIDTH 502
#define GLUT_INIT_WINDOW_HEIGHT 503
#define GLUT_INIT_DISPLAY_MODE 504
#define GLUT_ELAPSED_TIME 700
#define GLUT_WINDOW_FORMAT_ID 123
#define GLUT_HAS_KEYBOARD 600
#define GLUT_HAS_MOUSE 601
#define GLUT_HAS_SPACEBALL 602
#define GLUT_HAS_DIAL_AND_BUTTON_BOX 603
#define GLUT_HAS_TABLET 604
#define GLUT_NUM_MOUSE_BUTTONS 605
#define GLUT_NUM_SPACEBALL_BUTTONS 606
#define GLUT_NUM_BUTTON_BOX_BUTTONS 607
#define GLUT_NUM_DIALS 608
#define GLUT_NUM_TABLET_BUTTONS 609
#define GLUT_DEVICE_IGNORE_KEY_REPEAT 610
#define GLUT_DEVICE_KEY_REPEAT 611
#define GLUT_HAS_JOYSTICK 612
#define GLUT_OWNS_JOYSTICK 613
#define GLUT_JOYSTICK_BUTTONS 614
#define GLUT_JOYSTICK_AXES 615
#define GLUT_JOYSTICK_POLL_RATE 616
#define GLUT_OVERLAY_POSSIBLE 800
#define GLUT_LAYER_IN_USE 801
#define GLUT_HAS_OVERLAY 802
#define GLUT_TRANSPARENT_INDEX 803
#define GLUT_NORMAL_DAMAGED 804
#define GLUT_OVERLAY_DAMAGED 805
#define GLUT_VIDEO_RESIZE_POSSIBLE 900
#define GLUT_VIDEO_RESIZE_IN_USE 901
#define GLUT_VIDEO_RESIZE_X_DELTA 902
#define GLUT_VIDEO_RESIZE_Y_DELTA 903
#define GLUT_VIDEO_RESIZE_WIDTH_DELTA 904
#define GLUT_VIDEO_RESIZE_HEIGHT_DELTA 905
#define GLUT_VIDEO_RESIZE_X 906
#define GLUT_VIDEO_RESIZE_Y 907
#define GLUT_VIDEO_RESIZE_WIDTH 908
#define GLUT_VIDEO_RESIZE_HEIGHT 909
#define GLUT_NORMAL 0
#define GLUT_OVERLAY 1
#define GLUT_ACTIVE_SHIFT 1
#define GLUT_ACTIVE_CTRL 2
#define GLUT_ACTIVE_ALT 4
#define GLUT_CURSOR_RIGHT_ARROW 0
#define GLUT_CURSOR_LEFT_ARROW 1
#define GLUT_CURSOR_INFO 2
#define GLUT_CURSOR_DESTROY 3
#define GLUT_CURSOR_HELP 4
#define GLUT_CURSOR_CYCLE 5
#define GLUT_CURSOR_SPRAY 6
#define GLUT_CURSOR_WAIT 7
#define GLUT_CURSOR_TEXT 8
#define GLUT_CURSOR_CROSSHAIR 9
#define GLUT_CURSOR_UP_DOWN 10
#define GLUT_CURSOR_LEFT_RIGHT 11
#define GLUT_CURSOR_TOP_SIDE 12
#define GLUT_CURSOR_BOTTOM_SIDE 13
#define GLUT_CURSOR_LEFT_SIDE 14
#define GLUT_CURSOR_RIGHT_SIDE 15
#define GLUT_CURSOR_TOP_LEFT_CORNER 16
#define GLUT_CURSOR_TOP_RIGHT_CORNER 17
#define GLUT_CURSOR_BOTTOM_RIGHT_CORNER 18
#define GLUT_CURSOR_BOTTOM_LEFT_CORNER 19
#define GLUT_CURSOR_INHERIT 100
#define GLUT_CURSOR_NONE 101
#define GLUT_CURSOR_FULL_CROSSHAIR 102

extern void glutInit(int *argcp, char **argv) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutInitDisplayMode(unsigned int mode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutInitDisplayString(const char *string) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutInitWindowPosition(int x, int y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutInitWindowSize(int width, int height) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutMainLoop(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutCreateWindow(const char *title) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutCreateSubWindow(int win, int x, int y, int width, int height) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutDestroyWindow(int win) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPostRedisplay(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPostWindowRedisplay(int win) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSwapBuffers(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutGetWindow(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetWindow(int win) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetWindowTitle(const char *title) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetIconTitle(const char *title) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPositionWindow(int x, int y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutReshapeWindow(int width, int height) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPopWindow(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPushWindow(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutIconifyWindow(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutShowWindow(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutHideWindow(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutFullScreen(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetCursor(int cursor) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWarpPointer(int x, int y) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSurfaceTexture(GLenum target, GLenum internalformat, int surfacewin) API_DEPRECATED("No longer supported.", macos(10.2, 10.5));
extern void glutWMCloseFunc(void (*func)(void)) API_DEPRECATED("No longer supported.", macos(10.3, 10.9));
extern void glutCheckLoop(void) API_DEPRECATED("No longer supported.", macos(10.3, 10.9));
extern void glutEstablishOverlay(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutRemoveOverlay(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutUseLayer(GLenum layer) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPostOverlayRedisplay(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPostWindowOverlayRedisplay(int win) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutShowOverlay(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutHideOverlay(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutCreateMenu(void (*)(int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutDestroyMenu(int menu) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutGetMenu(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetMenu(int menu) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutAddMenuEntry(const char *label, int value) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutAddSubMenu(const char *label, int submenu) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutChangeToMenuEntry(int item, const char *label, int value) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutChangeToSubMenu(int item, const char *label, int submenu) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutRemoveMenuItem(int item) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutAttachMenu(int button) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutDetachMenu(int button) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutDisplayFunc(void (*func)(void)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutReshapeFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutKeyboardFunc(void (*func)(unsigned char, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutMouseFunc(void (*func)(int, int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutMotionFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutPassiveMotionFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutEntryFunc(void (*func)(int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutVisibilityFunc(void (*func)(int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutIdleFunc(void (*func)(void)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutTimerFunc(unsigned int millis, void (*func)(int), int value) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutMenuStateFunc(void (*func)(int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSpecialFunc(void (*func)(int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSpaceballMotionFunc(void (*func)(int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSpaceballRotateFunc(void (*func)(int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSpaceballButtonFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutButtonBoxFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutDialsFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutTabletMotionFunc(void (*func)(int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutTabletButtonFunc(void (*func)(int, int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutMenuStatusFunc(void (*func)(int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutOverlayDisplayFunc(void (*func)(void)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWindowStatusFunc(void (*func)(int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutKeyboardUpFunc(void (*func)(unsigned char, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSpecialUpFunc(void (*func)(int, int, int)) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutJoystickFunc(void (*func)(unsigned int, int, int, int), int pollInterval) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetColor(int, GLfloat red, GLfloat green, GLfloat blue) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLfloat glutGetColor(int ndx, int component) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutCopyColormap(int win) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutGet(GLenum type) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutDeviceGet(GLenum type) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutExtensionSupported(const char *name) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutGetModifiers(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutLayerGet(GLenum type) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void *glutGetProcAddress(const char *procName) API_DEPRECATED("No longer supported.", macos(10.3, 10.9));
extern void glutBitmapCharacter(void *font, int character) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutBitmapWidth(void *font, int character) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutStrokeCharacter(void *font, int character) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutStrokeWidth(void *font, int character) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutBitmapLength(void *font, const unsigned char *string) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutStrokeLength(void *font, const unsigned char *string) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireSphere(GLdouble radius, GLint slices, GLint stacks) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidSphere(GLdouble radius, GLint slices, GLint stacks) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireCone(GLdouble base, GLdouble height, GLint slices, GLint stacks) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidCone(GLdouble base, GLdouble height, GLint slices, GLint stacks) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireCube(GLdouble size) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidCube(GLdouble size) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireTorus(GLdouble innerRadius, GLdouble outerRadius, GLint sides, GLint rings) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidTorus(GLdouble innerRadius, GLdouble outerRadius, GLint sides, GLint rings) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireDodecahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidDodecahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireTeapot(GLdouble size) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidTeapot(GLdouble size) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireOctahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidOctahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireTetrahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidTetrahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutWireIcosahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSolidIcosahedron(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutVideoResizeGet(GLenum param) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetupVideoResizing(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutStopVideoResizing(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutVideoResize(int x, int y, int width, int height) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutVideoPan(int x, int y, int width, int height) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutReportErrors(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#define GLUT_KEY_REPEAT_OFF 0
#define GLUT_KEY_REPEAT_ON 1
#define GLUT_KEY_REPEAT_DEFAULT 2
#define GLUT_JOYSTICK_BUTTON_A 1
#define GLUT_JOYSTICK_BUTTON_B 2
#define GLUT_JOYSTICK_BUTTON_C 4
#define GLUT_JOYSTICK_BUTTON_D 8

extern void glutIgnoreKeyRepeat(int ignore) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutSetKeyRepeat(int repeatMode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutForceJoystickFunc(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#define GLUT_GAME_MODE_ACTIVE 0
#define GLUT_GAME_MODE_POSSIBLE 1
#define GLUT_GAME_MODE_WIDTH 2
#define GLUT_GAME_MODE_HEIGHT 3
#define GLUT_GAME_MODE_PIXEL_DEPTH 4
#define GLUT_GAME_MODE_REFRESH_RATE 5
#define GLUT_GAME_MODE_DISPLAY_CHANGED 6

extern void glutGameModeString(const char *string) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutEnterGameMode(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void glutLeaveGameMode(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern int glutGameModeGet(GLenum mode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
