// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/gluContext.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

void gluBeginCurve(GLUnurbs *nurb) { Stop(__func__); }
void gluBeginPolygon(GLUtesselator *tess) { Stop(__func__); }
void gluBeginSurface(GLUnurbs *nurb) { Stop(__func__); }
void gluBeginTrim(GLUnurbs *nurb) { Stop(__func__); }
GLint gluBuild1DMipmapLevels(GLenum target, GLint internalFormat, GLsizei width, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) { Stop(__func__); }
GLint gluBuild1DMipmaps(GLenum target, GLint internalFormat, GLsizei width, GLenum format, GLenum type, const void *data) { Stop(__func__); }
GLint gluBuild2DMipmapLevels(GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) { Stop(__func__); }
GLint gluBuild2DMipmaps(GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLenum format, GLenum type, const void *data) { Stop(__func__); }
GLint gluBuild3DMipmapLevels(GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) { Stop(__func__); }
GLint gluBuild3DMipmaps(GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, const void *data) { Stop(__func__); }
GLboolean gluCheckExtension(const GLubyte *extName, const GLubyte *extString) { Stop(__func__); }
void gluCylinder(GLUquadric *quad, GLdouble base, GLdouble top, GLdouble height, GLint slices, GLint stacks) { Stop(__func__); }
void gluDeleteNurbsRenderer(GLUnurbs *nurb) { Stop(__func__); }
void gluDeleteQuadric(GLUquadric *quad) { Stop(__func__); }
void gluDeleteTess(GLUtesselator *tess) { Stop(__func__); }
void gluDisk(GLUquadric *quad, GLdouble inner, GLdouble outer, GLint slices, GLint loops) { Stop(__func__); }
void gluEndCurve(GLUnurbs *nurb) { Stop(__func__); }
void gluEndPolygon(GLUtesselator *tess) { Stop(__func__); }
void gluEndSurface(GLUnurbs *nurb) { Stop(__func__); }
void gluEndTrim(GLUnurbs *nurb) { Stop(__func__); }
const GLubyte *gluErrorString(GLenum error) { Stop(__func__); }
void gluGetNurbsProperty(GLUnurbs *nurb, GLenum property, GLfloat *data) { Stop(__func__); }
const GLubyte *gluGetString(GLenum name) { Stop(__func__); }
void gluGetTessProperty(GLUtesselator *tess, GLenum which, GLdouble *data) { Stop(__func__); }
void gluLoadSamplingMatrices(GLUnurbs *nurb, const GLfloat *model, const GLfloat *perspective, const GLint *view) { Stop(__func__); }
void gluLookAt(GLdouble eyeX, GLdouble eyeY, GLdouble eyeZ, GLdouble centerX, GLdouble centerY, GLdouble centerZ, GLdouble upX, GLdouble upY, GLdouble upZ) { Stop(__func__); }
GLUnurbs *gluNewNurbsRenderer(void) { Stop(__func__); }
GLUquadric *gluNewQuadric(void) { Stop(__func__); }
GLUtesselator *gluNewTess(void) { Stop(__func__); }
void gluNextContour(GLUtesselator *tess, GLenum type) { Stop(__func__); }
void gluNurbsCallback(GLUnurbs *nurb, GLenum which, GLvoid (*CallBackFunc)()) { Stop(__func__); }
void gluNurbsCallbackData(GLUnurbs *nurb, GLvoid *userData) { Stop(__func__); }
void gluNurbsCallbackDataEXT(GLUnurbs *nurb, GLvoid *userData) { Stop(__func__); }
void gluNurbsCurve(GLUnurbs *nurb, GLint knotCount, GLfloat *knots, GLint stride, GLfloat *control, GLint order, GLenum type) { Stop(__func__); }
void gluNurbsProperty(GLUnurbs *nurb, GLenum property, GLfloat value) { Stop(__func__); }
void gluNurbsSurface(GLUnurbs *nurb, GLint sKnotCount, GLfloat *sKnots, GLint tKnotCount, GLfloat *tKnots, GLint sStride, GLint tStride, GLfloat *control, GLint sOrder, GLint tOrder, GLenum type) { Stop(__func__); }
void gluOrtho2D(GLdouble left, GLdouble right, GLdouble bottom, GLdouble top) { Stop(__func__); }
void gluPartialDisk(GLUquadric *quad, GLdouble inner, GLdouble outer, GLint slices, GLint loops, GLdouble start, GLdouble sweep) { Stop(__func__); }
void gluPerspective(GLdouble fovy, GLdouble aspect, GLdouble zNear, GLdouble zFar) { Stop(__func__); }
void gluPickMatrix(GLdouble x, GLdouble y, GLdouble delX, GLdouble delY, GLint *viewport) { Stop(__func__); }
GLint gluProject(GLdouble objX, GLdouble objY, GLdouble objZ, const GLdouble *model, const GLdouble *proj, const GLint *view, GLdouble *winX, GLdouble *winY, GLdouble *winZ) { Stop(__func__); }
void gluPwlCurve(GLUnurbs *nurb, GLint count, GLfloat *data, GLint stride, GLenum type) { Stop(__func__); }
void gluQuadricCallback(GLUquadric *quad, GLenum which, GLvoid (*CallBackFunc)()) { Stop(__func__); }
void gluQuadricDrawStyle(GLUquadric *quad, GLenum draw) { Stop(__func__); }
void gluQuadricNormals(GLUquadric *quad, GLenum normal) { Stop(__func__); }
void gluQuadricOrientation(GLUquadric *quad, GLenum orientation) { Stop(__func__); }
void gluQuadricTexture(GLUquadric *quad, GLboolean texture) { Stop(__func__); }
GLint gluScaleImage(GLenum format, GLsizei wIn, GLsizei hIn, GLenum typeIn, const void *dataIn, GLsizei wOut, GLsizei hOut, GLenum typeOut, GLvoid *dataOut) { Stop(__func__); }
void gluSphere(GLUquadric *quad, GLdouble radius, GLint slices, GLint stacks) { Stop(__func__); }
void gluTessBeginContour(GLUtesselator *tess) { Stop(__func__); }
void gluTessBeginPolygon(GLUtesselator *tess, GLvoid *data) { Stop(__func__); }
void gluTessCallback(GLUtesselator *tess, GLenum which, GLvoid (*CallBackFunc)()) { Stop(__func__); }
void gluTessEndContour(GLUtesselator *tess) { Stop(__func__); }
void gluTessEndPolygon(GLUtesselator *tess) { Stop(__func__); }
void gluTessNormal(GLUtesselator *tess, GLdouble valueX, GLdouble valueY, GLdouble valueZ) { Stop(__func__); }
void gluTessProperty(GLUtesselator *tess, GLenum which, GLdouble data) { Stop(__func__); }
void gluTessVertex(GLUtesselator *tess, GLdouble *location, GLvoid *data) { Stop(__func__); }
GLint gluUnProject(GLdouble winX, GLdouble winY, GLdouble winZ, const GLdouble *model, const GLdouble *proj, const GLint *view, GLdouble *objX, GLdouble *objY, GLdouble *objZ) { Stop(__func__); }
GLint gluUnProject4(GLdouble winX, GLdouble winY, GLdouble winZ, GLdouble clipW, const GLdouble *model, const GLdouble *proj, const GLint *view, GLdouble nearPlane, GLdouble farPlane, GLdouble *objX, GLdouble *objY, GLdouble *objZ, GLdouble *objW) { Stop(__func__); }
