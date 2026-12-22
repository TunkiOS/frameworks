// Placeholder bodies for what GLUT declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GLUT/copy.h>
#import <GLUT/extrude.h>
#import <GLUT/glsmap.h>
#import <GLUT/glsmapint.h>
#import <GLUT/glut.h>
#import <GLUT/glutbitmap.h>
#import <GLUT/glutf90.h>
#import <GLUT/glutstroke.h>
#import <GLUT/gutil.h>
#import <GLUT/intersect.h>
#import <GLUT/port.h>
#import <GLUT/rot.h>
#import <GLUT/segment.h>
#import <GLUT/tube.h>
#import <GLUT/tube_gc.h>
#import <GLUT/vvector.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GLUT: %s is not implemented\n", name);
    abort();
}

void *__glutGetFCB(int which) { Stop(__func__); }
void __glutSetFCB(int which, void *func) { Stop(__func__); }
gleGC *gleCreateGC(void) { Stop(__func__); }
void gleExtrusion(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3]) { Stop(__func__); }
int gleGetJoinStyle(void) { Stop(__func__); }
int gleGetNumSlices(void) { Stop(__func__); }
void gleHelicoid(double rToroid, double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) { Stop(__func__); }
void gleLathe(int ncp, double contour[][2], double cont_normal[][2], double up[3], double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) { Stop(__func__); }
void glePolyCone(int npoints, double point_array[][3], float color_array[][3], double radius_array[]) { Stop(__func__); }
void glePolyCylinder(int npoints, double point_array[][3], float color_array[][3], double radius) { Stop(__func__); }
void gleScrew(int ncp, double contour[][2], double cont_normal[][2], double up[3], double startz, double endz, double twist) { Stop(__func__); }
void gleSetJoinStyle(int style) { Stop(__func__); }
void gleSetNumSlices(int slices) { Stop(__func__); }
void gleSpiral(int ncp, double contour[][2], double cont_normal[][2], double up[3], double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) { Stop(__func__); }
void gleSuperExtrusion(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double xform_array[][2][3]) { Stop(__func__); }
void gleTextureMode(int mode) { Stop(__func__); }
void gleToroid(double rToroid, double startRadius, double drdTheta, double startZ, double dzdTheta, double startXform[2][3], double dXformdTheta[2][3], double startTheta, double sweepTheta) { Stop(__func__); }
void gleTwistExtrusion(int ncp, double contour[][2], double cont_normal[][2], double up[3], int npoints, double point_array[][3], float color_array[][3], double twist_array[]) { Stop(__func__); }
void glutAddMenuEntry(const char *label, int value) { Stop(__func__); }
void glutAddSubMenu(const char *label, int submenu) { Stop(__func__); }
void glutAttachMenu(int button) { Stop(__func__); }
void glutBitmapCharacter(void *font, int character) { Stop(__func__); }
int glutBitmapLength(void *font, const unsigned char *string) { Stop(__func__); }
int glutBitmapWidth(void *font, int character) { Stop(__func__); }
void glutButtonBoxFunc(void (*func)(int, int)) { Stop(__func__); }
void glutChangeToMenuEntry(int item, const char *label, int value) { Stop(__func__); }
void glutChangeToSubMenu(int item, const char *label, int submenu) { Stop(__func__); }
void glutCheckLoop(void) { Stop(__func__); }
void glutCopyColormap(int win) { Stop(__func__); }
int glutCreateMenu(void (* argument0)(int)) { Stop(__func__); }
int glutCreateSubWindow(int win, int x, int y, int width, int height) { Stop(__func__); }
int glutCreateWindow(const char *title) { Stop(__func__); }
void glutDestroyMenu(int menu) { Stop(__func__); }
void glutDestroyWindow(int win) { Stop(__func__); }
void glutDetachMenu(int button) { Stop(__func__); }
int glutDeviceGet(GLenum type) { Stop(__func__); }
void glutDialsFunc(void (*func)(int, int)) { Stop(__func__); }
void glutDisplayFunc(void (*func)(void)) { Stop(__func__); }
int glutEnterGameMode(void) { Stop(__func__); }
void glutEntryFunc(void (*func)(int)) { Stop(__func__); }
void glutEstablishOverlay(void) { Stop(__func__); }
int glutExtensionSupported(const char *name) { Stop(__func__); }
void glutForceJoystickFunc(void) { Stop(__func__); }
void glutFullScreen(void) { Stop(__func__); }
int glutGameModeGet(GLenum mode) { Stop(__func__); }
void glutGameModeString(const char *string) { Stop(__func__); }
int glutGet(GLenum type) { Stop(__func__); }
GLfloat glutGetColor(int ndx, int component) { Stop(__func__); }
int glutGetMenu(void) { Stop(__func__); }
int glutGetModifiers(void) { Stop(__func__); }
void *glutGetProcAddress(const char *procName) { Stop(__func__); }
int glutGetWindow(void) { Stop(__func__); }
void glutHideOverlay(void) { Stop(__func__); }
void glutHideWindow(void) { Stop(__func__); }
void glutIconifyWindow(void) { Stop(__func__); }
void glutIdleFunc(void (*func)(void)) { Stop(__func__); }
void glutIgnoreKeyRepeat(int ignore) { Stop(__func__); }
void glutInit(int *argcp, char **argv) { Stop(__func__); }
void glutInitDisplayMode(unsigned int mode) { Stop(__func__); }
void glutInitDisplayString(const char *string) { Stop(__func__); }
void glutInitWindowPosition(int x, int y) { Stop(__func__); }
void glutInitWindowSize(int width, int height) { Stop(__func__); }
void glutJoystickFunc(void (*func)(unsigned int, int, int, int), int pollInterval) { Stop(__func__); }
void glutKeyboardFunc(void (*func)(unsigned char, int, int)) { Stop(__func__); }
void glutKeyboardUpFunc(void (*func)(unsigned char, int, int)) { Stop(__func__); }
int glutLayerGet(GLenum type) { Stop(__func__); }
void glutLeaveGameMode(void) { Stop(__func__); }
void glutMainLoop(void) { Stop(__func__); }
void glutMenuStateFunc(void (*func)(int)) { Stop(__func__); }
void glutMenuStatusFunc(void (*func)(int, int, int)) { Stop(__func__); }
void glutMotionFunc(void (*func)(int, int)) { Stop(__func__); }
void glutMouseFunc(void (*func)(int, int, int, int)) { Stop(__func__); }
void glutOverlayDisplayFunc(void (*func)(void)) { Stop(__func__); }
void glutPassiveMotionFunc(void (*func)(int, int)) { Stop(__func__); }
void glutPopWindow(void) { Stop(__func__); }
void glutPositionWindow(int x, int y) { Stop(__func__); }
void glutPostOverlayRedisplay(void) { Stop(__func__); }
void glutPostRedisplay(void) { Stop(__func__); }
void glutPostWindowOverlayRedisplay(int win) { Stop(__func__); }
void glutPostWindowRedisplay(int win) { Stop(__func__); }
void glutPushWindow(void) { Stop(__func__); }
void glutRemoveMenuItem(int item) { Stop(__func__); }
void glutRemoveOverlay(void) { Stop(__func__); }
void glutReportErrors(void) { Stop(__func__); }
void glutReshapeFunc(void (*func)(int, int)) { Stop(__func__); }
void glutReshapeWindow(int width, int height) { Stop(__func__); }
void glutSetColor(int argument0, GLfloat red, GLfloat green, GLfloat blue) { Stop(__func__); }
void glutSetCursor(int cursor) { Stop(__func__); }
void glutSetIconTitle(const char *title) { Stop(__func__); }
void glutSetKeyRepeat(int repeatMode) { Stop(__func__); }
void glutSetMenu(int menu) { Stop(__func__); }
void glutSetWindow(int win) { Stop(__func__); }
void glutSetWindowTitle(const char *title) { Stop(__func__); }
void glutSetupVideoResizing(void) { Stop(__func__); }
void glutShowOverlay(void) { Stop(__func__); }
void glutShowWindow(void) { Stop(__func__); }
void glutSolidCone(GLdouble base, GLdouble height, GLint slices, GLint stacks) { Stop(__func__); }
void glutSolidCube(GLdouble size) { Stop(__func__); }
void glutSolidDodecahedron(void) { Stop(__func__); }
void glutSolidIcosahedron(void) { Stop(__func__); }
void glutSolidOctahedron(void) { Stop(__func__); }
void glutSolidSphere(GLdouble radius, GLint slices, GLint stacks) { Stop(__func__); }
void glutSolidTeapot(GLdouble size) { Stop(__func__); }
void glutSolidTetrahedron(void) { Stop(__func__); }
void glutSolidTorus(GLdouble innerRadius, GLdouble outerRadius, GLint sides, GLint rings) { Stop(__func__); }
void glutSpaceballButtonFunc(void (*func)(int, int)) { Stop(__func__); }
void glutSpaceballMotionFunc(void (*func)(int, int, int)) { Stop(__func__); }
void glutSpaceballRotateFunc(void (*func)(int, int, int)) { Stop(__func__); }
void glutSpecialFunc(void (*func)(int, int, int)) { Stop(__func__); }
void glutSpecialUpFunc(void (*func)(int, int, int)) { Stop(__func__); }
void glutStopVideoResizing(void) { Stop(__func__); }
void glutStrokeCharacter(void *font, int character) { Stop(__func__); }
int glutStrokeLength(void *font, const unsigned char *string) { Stop(__func__); }
int glutStrokeWidth(void *font, int character) { Stop(__func__); }
void glutSurfaceTexture(GLenum target, GLenum internalformat, int surfacewin) { Stop(__func__); }
void glutSwapBuffers(void) { Stop(__func__); }
void glutTabletButtonFunc(void (*func)(int, int, int, int)) { Stop(__func__); }
void glutTabletMotionFunc(void (*func)(int, int)) { Stop(__func__); }
void glutTimerFunc(unsigned int millis, void (*func)(int), int value) { Stop(__func__); }
void glutUseLayer(GLenum layer) { Stop(__func__); }
void glutVideoPan(int x, int y, int width, int height) { Stop(__func__); }
void glutVideoResize(int x, int y, int width, int height) { Stop(__func__); }
int glutVideoResizeGet(GLenum param) { Stop(__func__); }
void glutVisibilityFunc(void (*func)(int)) { Stop(__func__); }
void glutWMCloseFunc(void (*func)(void)) { Stop(__func__); }
void glutWarpPointer(int x, int y) { Stop(__func__); }
void glutWindowStatusFunc(void (*func)(int)) { Stop(__func__); }
void glutWireCone(GLdouble base, GLdouble height, GLint slices, GLint stacks) { Stop(__func__); }
void glutWireCube(GLdouble size) { Stop(__func__); }
void glutWireDodecahedron(void) { Stop(__func__); }
void glutWireIcosahedron(void) { Stop(__func__); }
void glutWireOctahedron(void) { Stop(__func__); }
void glutWireSphere(GLdouble radius, GLint slices, GLint stacks) { Stop(__func__); }
void glutWireTeapot(GLdouble size) { Stop(__func__); }
void glutWireTetrahedron(void) { Stop(__func__); }
void glutWireTorus(GLdouble innerRadius, GLdouble outerRadius, GLint sides, GLint rings) { Stop(__func__); }
void smapConfigureSphereMapMesh(SphereMap *smap, int steps, int rings, int edgeExtend) { Stop(__func__); }
SphereMap *smapCreateSphereMap(SphereMap *shareSmap) { Stop(__func__); }
void smapDestroySphereMap(SphereMap *smap) { Stop(__func__); }
void smapGenSphereMap(SphereMap *smap) { Stop(__func__); }
void smapGenSphereMapFromViewTexs(SphereMap *smap) { Stop(__func__); }
void smapGenSphereMapWithOneViewTex(SphereMap *smap) { Stop(__func__); }
void smapGenViewTex(SphereMap *smap, int view) { Stop(__func__); }
void smapGenViewTexs(SphereMap *smap) { Stop(__func__); }
void smapGetContextData(SphereMap *smap, void **context) { Stop(__func__); }
void smapGetDrawViewFunc(SphereMap *smap, void (**drawView)(int, void *)) { Stop(__func__); }
void smapGetEye(SphereMap *smap, GLfloat *eyex, GLfloat *eyey, GLfloat *eyez) { Stop(__func__); }
void smapGetEyeVector(SphereMap *smap, GLfloat *eye) { Stop(__func__); }
void smapGetFlags(SphereMap *smap, SphereMapFlags *flags) { Stop(__func__); }
void smapGetNearFar(SphereMap *smap, GLfloat *viewNear, GLfloat *viewFar) { Stop(__func__); }
void smapGetObject(SphereMap *smap, GLfloat *objx, GLfloat *objy, GLfloat *objz) { Stop(__func__); }
void smapGetObjectVector(SphereMap *smap, GLfloat *obj) { Stop(__func__); }
void smapGetPositionLightsFunc(SphereMap *smap, void (**positionLights)(int, void *)) { Stop(__func__); }
void smapGetSphereMapOrigin(SphereMap *smap, GLint *x, GLint *y) { Stop(__func__); }
void smapGetSphereMapTexDim(SphereMap *smap, GLsizei *texdim) { Stop(__func__); }
void smapGetSphereMapTexObj(SphereMap *smap, GLuint *texobj) { Stop(__func__); }
void smapGetUp(SphereMap *smap, GLfloat *upx, GLfloat *upy, GLfloat *upz) { Stop(__func__); }
void smapGetUpVector(SphereMap *smap, GLfloat *up) { Stop(__func__); }
void smapGetViewOrigin(SphereMap *smap, GLint *x, GLint *y) { Stop(__func__); }
void smapGetViewTexDim(SphereMap *smap, GLsizei *texdim) { Stop(__func__); }
void smapGetViewTexObj(SphereMap *smap, GLuint *texobj) { Stop(__func__); }
void smapGetViewTexObjs(SphereMap *smap, GLuint texobjs[6]) { Stop(__func__); }
int smapRvecToSt(float rvec[3], float st[2]) { Stop(__func__); }
void smapSetContextData(SphereMap *smap, void *context) { Stop(__func__); }
void smapSetDrawViewFunc(SphereMap *smap, void (*drawView)(int, void *)) { Stop(__func__); }
void smapSetEye(SphereMap *smap, GLfloat eyex, GLfloat eyey, GLfloat eyez) { Stop(__func__); }
void smapSetEyeVector(SphereMap *smap, GLfloat *eye) { Stop(__func__); }
void smapSetFlags(SphereMap *smap, SphereMapFlags flags) { Stop(__func__); }
void smapSetNearFar(SphereMap *smap, GLfloat viewNear, GLfloat viewFar) { Stop(__func__); }
void smapSetObject(SphereMap *smap, GLfloat objx, GLfloat objy, GLfloat objz) { Stop(__func__); }
void smapSetObjectVector(SphereMap *smap, GLfloat *obj) { Stop(__func__); }
void smapSetPositionLightsFunc(SphereMap *smap, void (*positionLights)(int, void *)) { Stop(__func__); }
void smapSetSphereMapOrigin(SphereMap *smap, GLint x, GLint y) { Stop(__func__); }
void smapSetSphereMapTexDim(SphereMap *smap, GLsizei texdim) { Stop(__func__); }
void smapSetSphereMapTexObj(SphereMap *smap, GLuint texobj) { Stop(__func__); }
void smapSetUp(SphereMap *smap, GLfloat upx, GLfloat upy, GLfloat upz) { Stop(__func__); }
void smapSetUpVector(SphereMap *smap, GLfloat *up) { Stop(__func__); }
void smapSetViewOrigin(SphereMap *smap, GLint x, GLint y) { Stop(__func__); }
void smapSetViewTexDim(SphereMap *smap, GLsizei texdim) { Stop(__func__); }
void smapSetViewTexObj(SphereMap *smap, GLuint texobj) { Stop(__func__); }
void smapSetViewTexObjs(SphereMap *smap, GLuint texobjs[6]) { Stop(__func__); }
void smapStToRvec(float *st, float *rvec) { Stop(__func__); }
