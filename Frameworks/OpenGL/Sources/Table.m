// The functions that programs call through a context (CGLMacro.h): those of the framework, with that context current meanwhile.
#include "Calls.h"
#include <OpenGL/CGLContext.h>

#pragma clang diagnostic ignored "-Wincompatible-pointer-types-discards-qualifiers"

static inline GLObject *Enter(GLIContext context) {
    GLObject *before = GLCurrentObject();
    if (before != (GLObject *)context) GLSetCurrentObject((GLObject *)context);
    return before;
}
static inline void Leave(GLIContext context, GLObject *before) { if (before != (GLObject *)context) GLSetCurrentObject(before); }

#define DO(call) GLObject *before = Enter(context); call; Leave(context, before);
#define GIVE(call) GLObject *before = Enter(context); __typeof__(call) result = call; Leave(context, before); return result;

/// For those that no public header declares.
static intptr_t Nothing(void) { return 0; }

static void t_accum(GLIContext context, GLenum a, GLfloat b) { DO(glAccum(a, b)) }
static void t_alpha_func(GLIContext context, GLenum a, GLclampf b) { DO(glAlphaFunc(a, b)) }
static GLboolean t_are_textures_resident(GLIContext context, GLsizei a, const GLuint *b, GLboolean *c) { GIVE(glAreTexturesResident(a, b, c)) }
static void t_array_element(GLIContext context, GLint a) { DO(glArrayElement(a)) }
static void t_begin(GLIContext context, GLenum a) { DO(glBegin(a)) }
static void t_bind_texture(GLIContext context, GLenum a, GLuint b) { DO(glBindTexture(a, b)) }
static void t_bitmap(GLIContext context, GLsizei a, GLsizei b, GLfloat c, GLfloat d, GLfloat e, GLfloat f, const GLubyte *g) { DO(glBitmap(a, b, c, d, e, f, g)) }
static void t_blend_func(GLIContext context, GLenum a, GLenum b) { DO(glBlendFunc(a, b)) }
static void t_call_list(GLIContext context, GLuint a) { DO(glCallList(a)) }
static void t_call_lists(GLIContext context, GLsizei a, GLenum b, const GLvoid *c) { DO(glCallLists(a, b, c)) }
static void t_clear(GLIContext context, GLbitfield a) { DO(glClear(a)) }
static void t_clear_accum(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glClearAccum(a, b, c, d)) }
static void t_clear_color(GLIContext context, GLclampf a, GLclampf b, GLclampf c, GLclampf d) { DO(glClearColor(a, b, c, d)) }
static void t_clear_depth(GLIContext context, GLclampd a) { DO(glClearDepth(a)) }
static void t_clear_index(GLIContext context, GLfloat a) { DO(glClearIndex(a)) }
static void t_clear_stencil(GLIContext context, GLint a) { DO(glClearStencil(a)) }
static void t_clip_plane(GLIContext context, GLenum a, const GLdouble *b) { DO(glClipPlane(a, b)) }
static void t_color3b(GLIContext context, GLbyte a, GLbyte b, GLbyte c) { DO(glColor3b(a, b, c)) }
static void t_color3bv(GLIContext context, const GLbyte *a) { DO(glColor3bv(a)) }
static void t_color3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glColor3d(a, b, c)) }
static void t_color3dv(GLIContext context, const GLdouble *a) { DO(glColor3dv(a)) }
static void t_color3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glColor3f(a, b, c)) }
static void t_color3fv(GLIContext context, const GLfloat *a) { DO(glColor3fv(a)) }
static void t_color3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glColor3i(a, b, c)) }
static void t_color3iv(GLIContext context, const GLint *a) { DO(glColor3iv(a)) }
static void t_color3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glColor3s(a, b, c)) }
static void t_color3sv(GLIContext context, const GLshort *a) { DO(glColor3sv(a)) }
static void t_color3ub(GLIContext context, GLubyte a, GLubyte b, GLubyte c) { DO(glColor3ub(a, b, c)) }
static void t_color3ubv(GLIContext context, const GLubyte *a) { DO(glColor3ubv(a)) }
static void t_color3ui(GLIContext context, GLuint a, GLuint b, GLuint c) { DO(glColor3ui(a, b, c)) }
static void t_color3uiv(GLIContext context, const GLuint *a) { DO(glColor3uiv(a)) }
static void t_color3us(GLIContext context, GLushort a, GLushort b, GLushort c) { DO(glColor3us(a, b, c)) }
static void t_color3usv(GLIContext context, const GLushort *a) { DO(glColor3usv(a)) }
static void t_color4b(GLIContext context, GLbyte a, GLbyte b, GLbyte c, GLbyte d) { DO(glColor4b(a, b, c, d)) }
static void t_color4bv(GLIContext context, const GLbyte *a) { DO(glColor4bv(a)) }
static void t_color4d(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d) { DO(glColor4d(a, b, c, d)) }
static void t_color4dv(GLIContext context, const GLdouble *a) { DO(glColor4dv(a)) }
static void t_color4f(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glColor4f(a, b, c, d)) }
static void t_color4fv(GLIContext context, const GLfloat *a) { DO(glColor4fv(a)) }
static void t_color4i(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glColor4i(a, b, c, d)) }
static void t_color4iv(GLIContext context, const GLint *a) { DO(glColor4iv(a)) }
static void t_color4s(GLIContext context, GLshort a, GLshort b, GLshort c, GLshort d) { DO(glColor4s(a, b, c, d)) }
static void t_color4sv(GLIContext context, const GLshort *a) { DO(glColor4sv(a)) }
static void t_color4ub(GLIContext context, GLubyte a, GLubyte b, GLubyte c, GLubyte d) { DO(glColor4ub(a, b, c, d)) }
static void t_color4ubv(GLIContext context, const GLubyte *a) { DO(glColor4ubv(a)) }
static void t_color4ui(GLIContext context, GLuint a, GLuint b, GLuint c, GLuint d) { DO(glColor4ui(a, b, c, d)) }
static void t_color4uiv(GLIContext context, const GLuint *a) { DO(glColor4uiv(a)) }
static void t_color4us(GLIContext context, GLushort a, GLushort b, GLushort c, GLushort d) { DO(glColor4us(a, b, c, d)) }
static void t_color4usv(GLIContext context, const GLushort *a) { DO(glColor4usv(a)) }
static void t_color_mask(GLIContext context, GLboolean a, GLboolean b, GLboolean c, GLboolean d) { DO(glColorMask(a, b, c, d)) }
static void t_color_material(GLIContext context, GLenum a, GLenum b) { DO(glColorMaterial(a, b)) }
static void t_color_pointer(GLIContext context, GLint a, GLenum b, GLsizei c, const GLvoid *d) { DO(glColorPointer(a, b, c, d)) }
static void t_copy_pixels(GLIContext context, GLint a, GLint b, GLsizei c, GLsizei d, GLenum e) { DO(glCopyPixels(a, b, c, d, e)) }
static void t_copy_tex_image1D(GLIContext context, GLenum a, GLint b, GLenum c, GLint d, GLint e, GLsizei f, GLint g) { DO(glCopyTexImage1D(a, b, c, d, e, f, g)) }
static void t_copy_tex_image2D(GLIContext context, GLenum a, GLint b, GLenum c, GLint d, GLint e, GLsizei f, GLsizei g, GLint h) { DO(glCopyTexImage2D(a, b, c, d, e, f, g, h)) }
static void t_copy_tex_sub_image1D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e, GLsizei f) { DO(glCopyTexSubImage1D(a, b, c, d, e, f)) }
static void t_copy_tex_sub_image2D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e, GLint f, GLsizei g, GLsizei h) { DO(glCopyTexSubImage2D(a, b, c, d, e, f, g, h)) }
static void t_cull_face(GLIContext context, GLenum a) { DO(glCullFace(a)) }
static void t_delete_lists(GLIContext context, GLuint a, GLsizei b) { DO(glDeleteLists(a, b)) }
static void t_delete_textures(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteTextures(a, b)) }
static void t_depth_func(GLIContext context, GLenum a) { DO(glDepthFunc(a)) }
static void t_depth_mask(GLIContext context, GLboolean a) { DO(glDepthMask(a)) }
static void t_depth_range(GLIContext context, GLclampd a, GLclampd b) { DO(glDepthRange(a, b)) }
static void t_disable(GLIContext context, GLenum a) { DO(glDisable(a)) }
static void t_disable_client_state(GLIContext context, GLenum a) { DO(glDisableClientState(a)) }
static void t_draw_arrays(GLIContext context, GLenum a, GLint b, GLsizei c) { DO(glDrawArrays(a, b, c)) }
static void t_draw_buffer(GLIContext context, GLenum a) { DO(glDrawBuffer(a)) }
static void t_draw_elements(GLIContext context, GLenum a, GLsizei b, GLenum c, const GLvoid *d) { DO(glDrawElements(a, b, c, d)) }
static void t_draw_pixels(GLIContext context, GLsizei a, GLsizei b, GLenum c, GLenum d, const GLvoid *e) { DO(glDrawPixels(a, b, c, d, e)) }
static void t_edge_flag(GLIContext context, GLboolean a) { DO(glEdgeFlag(a)) }
static void t_edge_flag_pointer(GLIContext context, GLsizei a, const GLvoid *b) { DO(glEdgeFlagPointer(a, b)) }
static void t_edge_flagv(GLIContext context, const GLboolean *a) { DO(glEdgeFlagv(a)) }
static void t_enable(GLIContext context, GLenum a) { DO(glEnable(a)) }
static void t_enable_client_state(GLIContext context, GLenum a) { DO(glEnableClientState(a)) }
static void t_end(GLIContext context) { DO(glEnd()) }
static void t_end_list(GLIContext context) { DO(glEndList()) }
static void t_eval_coord1d(GLIContext context, GLdouble a) { DO(glEvalCoord1d(a)) }
static void t_eval_coord1dv(GLIContext context, const GLdouble *a) { DO(glEvalCoord1dv(a)) }
static void t_eval_coord1f(GLIContext context, GLfloat a) { DO(glEvalCoord1f(a)) }
static void t_eval_coord1fv(GLIContext context, const GLfloat *a) { DO(glEvalCoord1fv(a)) }
static void t_eval_coord2d(GLIContext context, GLdouble a, GLdouble b) { DO(glEvalCoord2d(a, b)) }
static void t_eval_coord2dv(GLIContext context, const GLdouble *a) { DO(glEvalCoord2dv(a)) }
static void t_eval_coord2f(GLIContext context, GLfloat a, GLfloat b) { DO(glEvalCoord2f(a, b)) }
static void t_eval_coord2fv(GLIContext context, const GLfloat *a) { DO(glEvalCoord2fv(a)) }
static void t_eval_mesh1(GLIContext context, GLenum a, GLint b, GLint c) { DO(glEvalMesh1(a, b, c)) }
static void t_eval_mesh2(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e) { DO(glEvalMesh2(a, b, c, d, e)) }
static void t_eval_point1(GLIContext context, GLint a) { DO(glEvalPoint1(a)) }
static void t_eval_point2(GLIContext context, GLint a, GLint b) { DO(glEvalPoint2(a, b)) }
static void t_feedback_buffer(GLIContext context, GLsizei a, GLenum b, GLfloat *c) { DO(glFeedbackBuffer(a, b, c)) }
static void t_finish(GLIContext context) { DO(glFinish()) }
static void t_flush(GLIContext context) { DO(glFlush()) }
static void t_fogf(GLIContext context, GLenum a, GLfloat b) { DO(glFogf(a, b)) }
static void t_fogfv(GLIContext context, GLenum a, const GLfloat *b) { DO(glFogfv(a, b)) }
static void t_fogi(GLIContext context, GLenum a, GLint b) { DO(glFogi(a, b)) }
static void t_fogiv(GLIContext context, GLenum a, const GLint *b) { DO(glFogiv(a, b)) }
static void t_front_face(GLIContext context, GLenum a) { DO(glFrontFace(a)) }
static void t_frustum(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d, GLdouble e, GLdouble f) { DO(glFrustum(a, b, c, d, e, f)) }
static GLuint t_gen_lists(GLIContext context, GLsizei a) { GIVE(glGenLists(a)) }
static void t_gen_textures(GLIContext context, GLsizei a, GLuint *b) { DO(glGenTextures(a, b)) }
static void t_get_booleanv(GLIContext context, GLenum a, GLboolean *b) { DO(glGetBooleanv(a, b)) }
static void t_get_clip_plane(GLIContext context, GLenum a, GLdouble *b) { DO(glGetClipPlane(a, b)) }
static void t_get_doublev(GLIContext context, GLenum a, GLdouble *b) { DO(glGetDoublev(a, b)) }
static GLenum t_get_error(GLIContext context) { GIVE(glGetError()) }
static void t_get_floatv(GLIContext context, GLenum a, GLfloat *b) { DO(glGetFloatv(a, b)) }
static void t_get_integerv(GLIContext context, GLenum a, GLint *b) { DO(glGetIntegerv(a, b)) }
static void t_get_lightfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetLightfv(a, b, c)) }
static void t_get_lightiv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetLightiv(a, b, c)) }
static void t_get_mapdv(GLIContext context, GLenum a, GLenum b, GLdouble *c) { DO(glGetMapdv(a, b, c)) }
static void t_get_mapfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetMapfv(a, b, c)) }
static void t_get_mapiv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetMapiv(a, b, c)) }
static void t_get_materialfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetMaterialfv(a, b, c)) }
static void t_get_materialiv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetMaterialiv(a, b, c)) }
static void t_get_pixel_mapfv(GLIContext context, GLenum a, GLfloat *b) { DO(glGetPixelMapfv(a, b)) }
static void t_get_pixel_mapuiv(GLIContext context, GLenum a, GLuint *b) { DO(glGetPixelMapuiv(a, b)) }
static void t_get_pixel_mapusv(GLIContext context, GLenum a, GLushort *b) { DO(glGetPixelMapusv(a, b)) }
static void t_get_pointerv(GLIContext context, GLenum a, GLvoid **b) { DO(glGetPointerv(a, b)) }
static void t_get_polygon_stipple(GLIContext context, GLubyte *a) { DO(glGetPolygonStipple(a)) }
static const GLubyte *t_get_string(GLIContext context, GLenum a) { GIVE(glGetString(a)) }
static void t_get_tex_envfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetTexEnvfv(a, b, c)) }
static void t_get_tex_enviv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetTexEnviv(a, b, c)) }
static void t_get_tex_gendv(GLIContext context, GLenum a, GLenum b, GLdouble *c) { DO(glGetTexGendv(a, b, c)) }
static void t_get_tex_genfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetTexGenfv(a, b, c)) }
static void t_get_tex_geniv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetTexGeniv(a, b, c)) }
static void t_get_tex_image(GLIContext context, GLenum a, GLint b, GLenum c, GLenum d, GLvoid *e) { DO(glGetTexImage(a, b, c, d, e)) }
static void t_get_tex_level_parameterfv(GLIContext context, GLenum a, GLint b, GLenum c, GLfloat *d) { DO(glGetTexLevelParameterfv(a, b, c, d)) }
static void t_get_tex_level_parameteriv(GLIContext context, GLenum a, GLint b, GLenum c, GLint *d) { DO(glGetTexLevelParameteriv(a, b, c, d)) }
static void t_get_tex_parameterfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetTexParameterfv(a, b, c)) }
static void t_get_tex_parameteriv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetTexParameteriv(a, b, c)) }
static void t_hint(GLIContext context, GLenum a, GLenum b) { DO(glHint(a, b)) }
static void t_index_mask(GLIContext context, GLuint a) { DO(glIndexMask(a)) }
static void t_index_pointer(GLIContext context, GLenum a, GLsizei b, const GLvoid *c) { DO(glIndexPointer(a, b, c)) }
static void t_indexd(GLIContext context, GLdouble a) { DO(glIndexd(a)) }
static void t_indexdv(GLIContext context, const GLdouble *a) { DO(glIndexdv(a)) }
static void t_indexf(GLIContext context, GLfloat a) { DO(glIndexf(a)) }
static void t_indexfv(GLIContext context, const GLfloat *a) { DO(glIndexfv(a)) }
static void t_indexi(GLIContext context, GLint a) { DO(glIndexi(a)) }
static void t_indexiv(GLIContext context, const GLint *a) { DO(glIndexiv(a)) }
static void t_indexs(GLIContext context, GLshort a) { DO(glIndexs(a)) }
static void t_indexsv(GLIContext context, const GLshort *a) { DO(glIndexsv(a)) }
static void t_indexub(GLIContext context, GLubyte a) { DO(glIndexub(a)) }
static void t_indexubv(GLIContext context, const GLubyte *a) { DO(glIndexubv(a)) }
static void t_init_names(GLIContext context) { DO(glInitNames()) }
static void t_interleaved_arrays(GLIContext context, GLenum a, GLsizei b, const GLvoid *c) { DO(glInterleavedArrays(a, b, c)) }
static GLboolean t_is_enabled(GLIContext context, GLenum a) { GIVE(glIsEnabled(a)) }
static GLboolean t_is_list(GLIContext context, GLuint a) { GIVE(glIsList(a)) }
static GLboolean t_is_texture(GLIContext context, GLuint a) { GIVE(glIsTexture(a)) }
static void t_light_modelf(GLIContext context, GLenum a, GLfloat b) { DO(glLightModelf(a, b)) }
static void t_light_modelfv(GLIContext context, GLenum a, const GLfloat *b) { DO(glLightModelfv(a, b)) }
static void t_light_modeli(GLIContext context, GLenum a, GLint b) { DO(glLightModeli(a, b)) }
static void t_light_modeliv(GLIContext context, GLenum a, const GLint *b) { DO(glLightModeliv(a, b)) }
static void t_lightf(GLIContext context, GLenum a, GLenum b, GLfloat c) { DO(glLightf(a, b, c)) }
static void t_lightfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glLightfv(a, b, c)) }
static void t_lighti(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glLighti(a, b, c)) }
static void t_lightiv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glLightiv(a, b, c)) }
static void t_line_stipple(GLIContext context, GLint a, GLushort b) { DO(glLineStipple(a, b)) }
static void t_line_width(GLIContext context, GLfloat a) { DO(glLineWidth(a)) }
static void t_list_base(GLIContext context, GLuint a) { DO(glListBase(a)) }
static void t_load_identity(GLIContext context) { DO(glLoadIdentity()) }
static void t_load_matrixd(GLIContext context, const GLdouble *a) { DO(glLoadMatrixd(a)) }
static void t_load_matrixf(GLIContext context, const GLfloat *a) { DO(glLoadMatrixf(a)) }
static void t_load_name(GLIContext context, GLuint a) { DO(glLoadName(a)) }
static void t_logic_op(GLIContext context, GLenum a) { DO(glLogicOp(a)) }
static void t_map1d(GLIContext context, GLenum a, GLdouble b, GLdouble c, GLint d, GLint e, const GLdouble *f) { DO(glMap1d(a, b, c, d, e, f)) }
static void t_map1f(GLIContext context, GLenum a, GLfloat b, GLfloat c, GLint d, GLint e, const GLfloat *f) { DO(glMap1f(a, b, c, d, e, f)) }
static void t_map2d(GLIContext context, GLenum a, GLdouble b, GLdouble c, GLint d, GLint e, GLdouble f, GLdouble g, GLint h, GLint i, const GLdouble *j) { DO(glMap2d(a, b, c, d, e, f, g, h, i, j)) }
static void t_map2f(GLIContext context, GLenum a, GLfloat b, GLfloat c, GLint d, GLint e, GLfloat f, GLfloat g, GLint h, GLint i, const GLfloat *j) { DO(glMap2f(a, b, c, d, e, f, g, h, i, j)) }
static void t_map_grid1d(GLIContext context, GLint a, GLdouble b, GLdouble c) { DO(glMapGrid1d(a, b, c)) }
static void t_map_grid1f(GLIContext context, GLint a, GLfloat b, GLfloat c) { DO(glMapGrid1f(a, b, c)) }
static void t_map_grid2d(GLIContext context, GLint a, GLdouble b, GLdouble c, GLint d, GLdouble e, GLdouble f) { DO(glMapGrid2d(a, b, c, d, e, f)) }
static void t_map_grid2f(GLIContext context, GLint a, GLfloat b, GLfloat c, GLint d, GLfloat e, GLfloat f) { DO(glMapGrid2f(a, b, c, d, e, f)) }
static void t_materialf(GLIContext context, GLenum a, GLenum b, GLfloat c) { DO(glMaterialf(a, b, c)) }
static void t_materialfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glMaterialfv(a, b, c)) }
static void t_materiali(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glMateriali(a, b, c)) }
static void t_materialiv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glMaterialiv(a, b, c)) }
static void t_matrix_mode(GLIContext context, GLenum a) { DO(glMatrixMode(a)) }
static void t_mult_matrixd(GLIContext context, const GLdouble *a) { DO(glMultMatrixd(a)) }
static void t_mult_matrixf(GLIContext context, const GLfloat *a) { DO(glMultMatrixf(a)) }
static void t_new_list(GLIContext context, GLuint a, GLenum b) { DO(glNewList(a, b)) }
static void t_normal3b(GLIContext context, GLbyte a, GLbyte b, GLbyte c) { DO(glNormal3b(a, b, c)) }
static void t_normal3bv(GLIContext context, const GLbyte *a) { DO(glNormal3bv(a)) }
static void t_normal3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glNormal3d(a, b, c)) }
static void t_normal3dv(GLIContext context, const GLdouble *a) { DO(glNormal3dv(a)) }
static void t_normal3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glNormal3f(a, b, c)) }
static void t_normal3fv(GLIContext context, const GLfloat *a) { DO(glNormal3fv(a)) }
static void t_normal3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glNormal3i(a, b, c)) }
static void t_normal3iv(GLIContext context, const GLint *a) { DO(glNormal3iv(a)) }
static void t_normal3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glNormal3s(a, b, c)) }
static void t_normal3sv(GLIContext context, const GLshort *a) { DO(glNormal3sv(a)) }
static void t_normal_pointer(GLIContext context, GLenum a, GLsizei b, const GLvoid *c) { DO(glNormalPointer(a, b, c)) }
static void t_ortho(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d, GLdouble e, GLdouble f) { DO(glOrtho(a, b, c, d, e, f)) }
static void t_pass_through(GLIContext context, GLfloat a) { DO(glPassThrough(a)) }
static void t_pixel_mapfv(GLIContext context, GLenum a, GLsizei b, const GLfloat *c) { DO(glPixelMapfv(a, b, c)) }
static void t_pixel_mapuiv(GLIContext context, GLenum a, GLsizei b, const GLuint *c) { DO(glPixelMapuiv(a, b, c)) }
static void t_pixel_mapusv(GLIContext context, GLenum a, GLsizei b, const GLushort *c) { DO(glPixelMapusv(a, b, c)) }
static void t_pixel_storef(GLIContext context, GLenum a, GLfloat b) { DO(glPixelStoref(a, b)) }
static void t_pixel_storei(GLIContext context, GLenum a, GLint b) { DO(glPixelStorei(a, b)) }
static void t_pixel_transferf(GLIContext context, GLenum a, GLfloat b) { DO(glPixelTransferf(a, b)) }
static void t_pixel_transferi(GLIContext context, GLenum a, GLint b) { DO(glPixelTransferi(a, b)) }
static void t_pixel_zoom(GLIContext context, GLfloat a, GLfloat b) { DO(glPixelZoom(a, b)) }
static void t_point_size(GLIContext context, GLfloat a) { DO(glPointSize(a)) }
static void t_polygon_mode(GLIContext context, GLenum a, GLenum b) { DO(glPolygonMode(a, b)) }
static void t_polygon_offset(GLIContext context, GLfloat a, GLfloat b) { DO(glPolygonOffset(a, b)) }
static void t_polygon_stipple(GLIContext context, const GLubyte *a) { DO(glPolygonStipple(a)) }
static void t_pop_attrib(GLIContext context) { DO(glPopAttrib()) }
static void t_pop_client_attrib(GLIContext context) { DO(glPopClientAttrib()) }
static void t_pop_matrix(GLIContext context) { DO(glPopMatrix()) }
static void t_pop_name(GLIContext context) { DO(glPopName()) }
static void t_prioritize_textures(GLIContext context, GLsizei a, const GLuint *b, const GLclampf *c) { DO(glPrioritizeTextures(a, b, c)) }
static void t_push_attrib(GLIContext context, GLbitfield a) { DO(glPushAttrib(a)) }
static void t_push_client_attrib(GLIContext context, GLbitfield a) { DO(glPushClientAttrib(a)) }
static void t_push_matrix(GLIContext context) { DO(glPushMatrix()) }
static void t_push_name(GLIContext context, GLuint a) { DO(glPushName(a)) }
static void t_raster_pos2d(GLIContext context, GLdouble a, GLdouble b) { DO(glRasterPos2d(a, b)) }
static void t_raster_pos2dv(GLIContext context, const GLdouble *a) { DO(glRasterPos2dv(a)) }
static void t_raster_pos2f(GLIContext context, GLfloat a, GLfloat b) { DO(glRasterPos2f(a, b)) }
static void t_raster_pos2fv(GLIContext context, const GLfloat *a) { DO(glRasterPos2fv(a)) }
static void t_raster_pos2i(GLIContext context, GLint a, GLint b) { DO(glRasterPos2i(a, b)) }
static void t_raster_pos2iv(GLIContext context, const GLint *a) { DO(glRasterPos2iv(a)) }
static void t_raster_pos2s(GLIContext context, GLshort a, GLshort b) { DO(glRasterPos2s(a, b)) }
static void t_raster_pos2sv(GLIContext context, const GLshort *a) { DO(glRasterPos2sv(a)) }
static void t_raster_pos3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glRasterPos3d(a, b, c)) }
static void t_raster_pos3dv(GLIContext context, const GLdouble *a) { DO(glRasterPos3dv(a)) }
static void t_raster_pos3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glRasterPos3f(a, b, c)) }
static void t_raster_pos3fv(GLIContext context, const GLfloat *a) { DO(glRasterPos3fv(a)) }
static void t_raster_pos3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glRasterPos3i(a, b, c)) }
static void t_raster_pos3iv(GLIContext context, const GLint *a) { DO(glRasterPos3iv(a)) }
static void t_raster_pos3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glRasterPos3s(a, b, c)) }
static void t_raster_pos3sv(GLIContext context, const GLshort *a) { DO(glRasterPos3sv(a)) }
static void t_raster_pos4d(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d) { DO(glRasterPos4d(a, b, c, d)) }
static void t_raster_pos4dv(GLIContext context, const GLdouble *a) { DO(glRasterPos4dv(a)) }
static void t_raster_pos4f(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glRasterPos4f(a, b, c, d)) }
static void t_raster_pos4fv(GLIContext context, const GLfloat *a) { DO(glRasterPos4fv(a)) }
static void t_raster_pos4i(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glRasterPos4i(a, b, c, d)) }
static void t_raster_pos4iv(GLIContext context, const GLint *a) { DO(glRasterPos4iv(a)) }
static void t_raster_pos4s(GLIContext context, GLshort a, GLshort b, GLshort c, GLshort d) { DO(glRasterPos4s(a, b, c, d)) }
static void t_raster_pos4sv(GLIContext context, const GLshort *a) { DO(glRasterPos4sv(a)) }
static void t_read_buffer(GLIContext context, GLenum a) { DO(glReadBuffer(a)) }
static void t_read_pixels(GLIContext context, GLint a, GLint b, GLsizei c, GLsizei d, GLenum e, GLenum f, GLvoid *g) { DO(glReadPixels(a, b, c, d, e, f, g)) }
static void t_rectd(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d) { DO(glRectd(a, b, c, d)) }
static void t_rectdv(GLIContext context, const GLdouble *a, const GLdouble *b) { DO(glRectdv(a, b)) }
static void t_rectf(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glRectf(a, b, c, d)) }
static void t_rectfv(GLIContext context, const GLfloat *a, const GLfloat *b) { DO(glRectfv(a, b)) }
static void t_recti(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glRecti(a, b, c, d)) }
static void t_rectiv(GLIContext context, const GLint *a, const GLint *b) { DO(glRectiv(a, b)) }
static void t_rects(GLIContext context, GLshort a, GLshort b, GLshort c, GLshort d) { DO(glRects(a, b, c, d)) }
static void t_rectsv(GLIContext context, const GLshort *a, const GLshort *b) { DO(glRectsv(a, b)) }
static GLint t_render_mode(GLIContext context, GLenum a) { GIVE(glRenderMode(a)) }
static void t_rotated(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d) { DO(glRotated(a, b, c, d)) }
static void t_rotatef(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glRotatef(a, b, c, d)) }
static void t_scaled(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glScaled(a, b, c)) }
static void t_scalef(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glScalef(a, b, c)) }
static void t_scissor(GLIContext context, GLint a, GLint b, GLsizei c, GLsizei d) { DO(glScissor(a, b, c, d)) }
static void t_select_buffer(GLIContext context, GLsizei a, GLuint *b) { DO(glSelectBuffer(a, b)) }
static void t_shade_model(GLIContext context, GLenum a) { DO(glShadeModel(a)) }
static void t_stencil_func(GLIContext context, GLenum a, GLint b, GLuint c) { DO(glStencilFunc(a, b, c)) }
static void t_stencil_mask(GLIContext context, GLuint a) { DO(glStencilMask(a)) }
static void t_stencil_op(GLIContext context, GLenum a, GLenum b, GLenum c) { DO(glStencilOp(a, b, c)) }
static void t_tex_coord1d(GLIContext context, GLdouble a) { DO(glTexCoord1d(a)) }
static void t_tex_coord1dv(GLIContext context, const GLdouble *a) { DO(glTexCoord1dv(a)) }
static void t_tex_coord1f(GLIContext context, GLfloat a) { DO(glTexCoord1f(a)) }
static void t_tex_coord1fv(GLIContext context, const GLfloat *a) { DO(glTexCoord1fv(a)) }
static void t_tex_coord1i(GLIContext context, GLint a) { DO(glTexCoord1i(a)) }
static void t_tex_coord1iv(GLIContext context, const GLint *a) { DO(glTexCoord1iv(a)) }
static void t_tex_coord1s(GLIContext context, GLshort a) { DO(glTexCoord1s(a)) }
static void t_tex_coord1sv(GLIContext context, const GLshort *a) { DO(glTexCoord1sv(a)) }
static void t_tex_coord2d(GLIContext context, GLdouble a, GLdouble b) { DO(glTexCoord2d(a, b)) }
static void t_tex_coord2dv(GLIContext context, const GLdouble *a) { DO(glTexCoord2dv(a)) }
static void t_tex_coord2f(GLIContext context, GLfloat a, GLfloat b) { DO(glTexCoord2f(a, b)) }
static void t_tex_coord2fv(GLIContext context, const GLfloat *a) { DO(glTexCoord2fv(a)) }
static void t_tex_coord2i(GLIContext context, GLint a, GLint b) { DO(glTexCoord2i(a, b)) }
static void t_tex_coord2iv(GLIContext context, const GLint *a) { DO(glTexCoord2iv(a)) }
static void t_tex_coord2s(GLIContext context, GLshort a, GLshort b) { DO(glTexCoord2s(a, b)) }
static void t_tex_coord2sv(GLIContext context, const GLshort *a) { DO(glTexCoord2sv(a)) }
static void t_tex_coord3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glTexCoord3d(a, b, c)) }
static void t_tex_coord3dv(GLIContext context, const GLdouble *a) { DO(glTexCoord3dv(a)) }
static void t_tex_coord3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glTexCoord3f(a, b, c)) }
static void t_tex_coord3fv(GLIContext context, const GLfloat *a) { DO(glTexCoord3fv(a)) }
static void t_tex_coord3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glTexCoord3i(a, b, c)) }
static void t_tex_coord3iv(GLIContext context, const GLint *a) { DO(glTexCoord3iv(a)) }
static void t_tex_coord3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glTexCoord3s(a, b, c)) }
static void t_tex_coord3sv(GLIContext context, const GLshort *a) { DO(glTexCoord3sv(a)) }
static void t_tex_coord4d(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d) { DO(glTexCoord4d(a, b, c, d)) }
static void t_tex_coord4dv(GLIContext context, const GLdouble *a) { DO(glTexCoord4dv(a)) }
static void t_tex_coord4f(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glTexCoord4f(a, b, c, d)) }
static void t_tex_coord4fv(GLIContext context, const GLfloat *a) { DO(glTexCoord4fv(a)) }
static void t_tex_coord4i(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glTexCoord4i(a, b, c, d)) }
static void t_tex_coord4iv(GLIContext context, const GLint *a) { DO(glTexCoord4iv(a)) }
static void t_tex_coord4s(GLIContext context, GLshort a, GLshort b, GLshort c, GLshort d) { DO(glTexCoord4s(a, b, c, d)) }
static void t_tex_coord4sv(GLIContext context, const GLshort *a) { DO(glTexCoord4sv(a)) }
static void t_tex_coord_pointer(GLIContext context, GLint a, GLenum b, GLsizei c, const GLvoid *d) { DO(glTexCoordPointer(a, b, c, d)) }
static void t_tex_envf(GLIContext context, GLenum a, GLenum b, GLfloat c) { DO(glTexEnvf(a, b, c)) }
static void t_tex_envfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glTexEnvfv(a, b, c)) }
static void t_tex_envi(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glTexEnvi(a, b, c)) }
static void t_tex_enviv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glTexEnviv(a, b, c)) }
static void t_tex_gend(GLIContext context, GLenum a, GLenum b, GLdouble c) { DO(glTexGend(a, b, c)) }
static void t_tex_gendv(GLIContext context, GLenum a, GLenum b, const GLdouble *c) { DO(glTexGendv(a, b, c)) }
static void t_tex_genf(GLIContext context, GLenum a, GLenum b, GLfloat c) { DO(glTexGenf(a, b, c)) }
static void t_tex_genfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glTexGenfv(a, b, c)) }
static void t_tex_geni(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glTexGeni(a, b, c)) }
static void t_tex_geniv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glTexGeniv(a, b, c)) }
static void t_tex_image1D(GLIContext context, GLenum a, GLint b, GLenum c, GLsizei d, GLint e, GLenum f, GLenum g, const GLvoid *h) { DO(glTexImage1D(a, b, c, d, e, f, g, h)) }
static void t_tex_image2D(GLIContext context, GLenum a, GLint b, GLenum c, GLsizei d, GLsizei e, GLint f, GLenum g, GLenum h, const GLvoid *i) { DO(glTexImage2D(a, b, c, d, e, f, g, h, i)) }
static void t_tex_parameterf(GLIContext context, GLenum a, GLenum b, GLfloat c) { DO(glTexParameterf(a, b, c)) }
static void t_tex_parameterfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glTexParameterfv(a, b, c)) }
static void t_tex_parameteri(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glTexParameteri(a, b, c)) }
static void t_tex_parameteriv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glTexParameteriv(a, b, c)) }
static void t_tex_sub_image1D(GLIContext context, GLenum a, GLint b, GLint c, GLsizei d, GLenum e, GLenum f, const GLvoid *g) { DO(glTexSubImage1D(a, b, c, d, e, f, g)) }
static void t_tex_sub_image2D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLsizei e, GLsizei f, GLenum g, GLenum h, const GLvoid *i) { DO(glTexSubImage2D(a, b, c, d, e, f, g, h, i)) }
static void t_translated(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glTranslated(a, b, c)) }
static void t_translatef(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glTranslatef(a, b, c)) }
static void t_vertex2d(GLIContext context, GLdouble a, GLdouble b) { DO(glVertex2d(a, b)) }
static void t_vertex2dv(GLIContext context, const GLdouble *a) { DO(glVertex2dv(a)) }
static void t_vertex2f(GLIContext context, GLfloat a, GLfloat b) { DO(glVertex2f(a, b)) }
static void t_vertex2fv(GLIContext context, const GLfloat *a) { DO(glVertex2fv(a)) }
static void t_vertex2i(GLIContext context, GLint a, GLint b) { DO(glVertex2i(a, b)) }
static void t_vertex2iv(GLIContext context, const GLint *a) { DO(glVertex2iv(a)) }
static void t_vertex2s(GLIContext context, GLshort a, GLshort b) { DO(glVertex2s(a, b)) }
static void t_vertex2sv(GLIContext context, const GLshort *a) { DO(glVertex2sv(a)) }
static void t_vertex3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glVertex3d(a, b, c)) }
static void t_vertex3dv(GLIContext context, const GLdouble *a) { DO(glVertex3dv(a)) }
static void t_vertex3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glVertex3f(a, b, c)) }
static void t_vertex3fv(GLIContext context, const GLfloat *a) { DO(glVertex3fv(a)) }
static void t_vertex3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glVertex3i(a, b, c)) }
static void t_vertex3iv(GLIContext context, const GLint *a) { DO(glVertex3iv(a)) }
static void t_vertex3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glVertex3s(a, b, c)) }
static void t_vertex3sv(GLIContext context, const GLshort *a) { DO(glVertex3sv(a)) }
static void t_vertex4d(GLIContext context, GLdouble a, GLdouble b, GLdouble c, GLdouble d) { DO(glVertex4d(a, b, c, d)) }
static void t_vertex4dv(GLIContext context, const GLdouble *a) { DO(glVertex4dv(a)) }
static void t_vertex4f(GLIContext context, GLfloat a, GLfloat b, GLfloat c, GLfloat d) { DO(glVertex4f(a, b, c, d)) }
static void t_vertex4fv(GLIContext context, const GLfloat *a) { DO(glVertex4fv(a)) }
static void t_vertex4i(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glVertex4i(a, b, c, d)) }
static void t_vertex4iv(GLIContext context, const GLint *a) { DO(glVertex4iv(a)) }
static void t_vertex4s(GLIContext context, GLshort a, GLshort b, GLshort c, GLshort d) { DO(glVertex4s(a, b, c, d)) }
static void t_vertex4sv(GLIContext context, const GLshort *a) { DO(glVertex4sv(a)) }
static void t_vertex_pointer(GLIContext context, GLint a, GLenum b, GLsizei c, const GLvoid *d) { DO(glVertexPointer(a, b, c, d)) }
static void t_viewport(GLIContext context, GLint a, GLint b, GLsizei c, GLsizei d) { DO(glViewport(a, b, c, d)) }
static void t_blend_func_separate(GLIContext context, GLenum a, GLenum b, GLenum c, GLenum d) { DO(glBlendFuncSeparate(a, b, c, d)) }
static void t_blend_color(GLIContext context, GLclampf a, GLclampf b, GLclampf c, GLclampf d) { DO(glBlendColor(a, b, c, d)) }
static void t_blend_equation(GLIContext context, GLenum a) { DO(glBlendEquation(a)) }
static void t_client_active_texture(GLIContext context, GLenum a) { DO(glClientActiveTexture(a)) }
static void t_active_texture(GLIContext context, GLenum a) { DO(glActiveTexture(a)) }
static void t_multi_tex_coord1d(GLIContext context, GLenum a, GLdouble b) { DO(glMultiTexCoord1d(a, b)) }
static void t_multi_tex_coord1dv(GLIContext context, GLenum a, const GLdouble *b) { DO(glMultiTexCoord1dv(a, b)) }
static void t_multi_tex_coord1f(GLIContext context, GLenum a, GLfloat b) { DO(glMultiTexCoord1f(a, b)) }
static void t_multi_tex_coord1fv(GLIContext context, GLenum a, const GLfloat *b) { DO(glMultiTexCoord1fv(a, b)) }
static void t_multi_tex_coord1i(GLIContext context, GLenum a, GLint b) { DO(glMultiTexCoord1i(a, b)) }
static void t_multi_tex_coord1iv(GLIContext context, GLenum a, const GLint *b) { DO(glMultiTexCoord1iv(a, b)) }
static void t_multi_tex_coord1s(GLIContext context, GLenum a, GLshort b) { DO(glMultiTexCoord1s(a, b)) }
static void t_multi_tex_coord1sv(GLIContext context, GLenum a, const GLshort *b) { DO(glMultiTexCoord1sv(a, b)) }
static void t_multi_tex_coord2d(GLIContext context, GLenum a, GLdouble b, GLdouble c) { DO(glMultiTexCoord2d(a, b, c)) }
static void t_multi_tex_coord2dv(GLIContext context, GLenum a, const GLdouble *b) { DO(glMultiTexCoord2dv(a, b)) }
static void t_multi_tex_coord2f(GLIContext context, GLenum a, GLfloat b, GLfloat c) { DO(glMultiTexCoord2f(a, b, c)) }
static void t_multi_tex_coord2fv(GLIContext context, GLenum a, const GLfloat *b) { DO(glMultiTexCoord2fv(a, b)) }
static void t_multi_tex_coord2i(GLIContext context, GLenum a, GLint b, GLint c) { DO(glMultiTexCoord2i(a, b, c)) }
static void t_multi_tex_coord2iv(GLIContext context, GLenum a, const GLint *b) { DO(glMultiTexCoord2iv(a, b)) }
static void t_multi_tex_coord2s(GLIContext context, GLenum a, GLshort b, GLshort c) { DO(glMultiTexCoord2s(a, b, c)) }
static void t_multi_tex_coord2sv(GLIContext context, GLenum a, const GLshort *b) { DO(glMultiTexCoord2sv(a, b)) }
static void t_multi_tex_coord3d(GLIContext context, GLenum a, GLdouble b, GLdouble c, GLdouble d) { DO(glMultiTexCoord3d(a, b, c, d)) }
static void t_multi_tex_coord3dv(GLIContext context, GLenum a, const GLdouble *b) { DO(glMultiTexCoord3dv(a, b)) }
static void t_multi_tex_coord3f(GLIContext context, GLenum a, GLfloat b, GLfloat c, GLfloat d) { DO(glMultiTexCoord3f(a, b, c, d)) }
static void t_multi_tex_coord3fv(GLIContext context, GLenum a, const GLfloat *b) { DO(glMultiTexCoord3fv(a, b)) }
static void t_multi_tex_coord3i(GLIContext context, GLenum a, GLint b, GLint c, GLint d) { DO(glMultiTexCoord3i(a, b, c, d)) }
static void t_multi_tex_coord3iv(GLIContext context, GLenum a, const GLint *b) { DO(glMultiTexCoord3iv(a, b)) }
static void t_multi_tex_coord3s(GLIContext context, GLenum a, GLshort b, GLshort c, GLshort d) { DO(glMultiTexCoord3s(a, b, c, d)) }
static void t_multi_tex_coord3sv(GLIContext context, GLenum a, const GLshort *b) { DO(glMultiTexCoord3sv(a, b)) }
static void t_multi_tex_coord4d(GLIContext context, GLenum a, GLdouble b, GLdouble c, GLdouble d, GLdouble e) { DO(glMultiTexCoord4d(a, b, c, d, e)) }
static void t_multi_tex_coord4dv(GLIContext context, GLenum a, const GLdouble *b) { DO(glMultiTexCoord4dv(a, b)) }
static void t_multi_tex_coord4f(GLIContext context, GLenum a, GLfloat b, GLfloat c, GLfloat d, GLfloat e) { DO(glMultiTexCoord4f(a, b, c, d, e)) }
static void t_multi_tex_coord4fv(GLIContext context, GLenum a, const GLfloat *b) { DO(glMultiTexCoord4fv(a, b)) }
static void t_multi_tex_coord4i(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e) { DO(glMultiTexCoord4i(a, b, c, d, e)) }
static void t_multi_tex_coord4iv(GLIContext context, GLenum a, const GLint *b) { DO(glMultiTexCoord4iv(a, b)) }
static void t_multi_tex_coord4s(GLIContext context, GLenum a, GLshort b, GLshort c, GLshort d, GLshort e) { DO(glMultiTexCoord4s(a, b, c, d, e)) }
static void t_multi_tex_coord4sv(GLIContext context, GLenum a, const GLshort *b) { DO(glMultiTexCoord4sv(a, b)) }
static void t_load_transpose_matrixd(GLIContext context, const GLdouble *a) { DO(glLoadTransposeMatrixd(a)) }
static void t_load_transpose_matrixf(GLIContext context, const GLfloat *a) { DO(glLoadTransposeMatrixf(a)) }
static void t_mult_transpose_matrixd(GLIContext context, const GLdouble *a) { DO(glMultTransposeMatrixd(a)) }
static void t_mult_transpose_matrixf(GLIContext context, const GLfloat *a) { DO(glMultTransposeMatrixf(a)) }
static void t_compressed_tex_image3D(GLIContext context, GLenum a, GLint b, GLenum c, GLsizei d, GLsizei e, GLsizei f, GLint g, GLsizei h, const GLvoid *i) { DO(glCompressedTexImage3D(a, b, c, d, e, f, g, h, i)) }
static void t_compressed_tex_image2D(GLIContext context, GLenum a, GLint b, GLenum c, GLsizei d, GLsizei e, GLint f, GLsizei g, const GLvoid *h) { DO(glCompressedTexImage2D(a, b, c, d, e, f, g, h)) }
static void t_compressed_tex_image1D(GLIContext context, GLenum a, GLint b, GLenum c, GLsizei d, GLint e, GLsizei f, const GLvoid *g) { DO(glCompressedTexImage1D(a, b, c, d, e, f, g)) }
static void t_compressed_tex_sub_image3D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e, GLsizei f, GLsizei g, GLsizei h, GLenum i, GLsizei j, const GLvoid *k) { DO(glCompressedTexSubImage3D(a, b, c, d, e, f, g, h, i, j, k)) }
static void t_compressed_tex_sub_image2D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLsizei e, GLsizei f, GLenum g, GLsizei h, const GLvoid *i) { DO(glCompressedTexSubImage2D(a, b, c, d, e, f, g, h, i)) }
static void t_compressed_tex_sub_image1D(GLIContext context, GLenum a, GLint b, GLint c, GLsizei d, GLenum e, GLsizei f, const GLvoid *g) { DO(glCompressedTexSubImage1D(a, b, c, d, e, f, g)) }
static void t_get_compressed_tex_image(GLIContext context, GLenum a, GLint b, GLvoid *c) { DO(glGetCompressedTexImage(a, b, c)) }
static void t_secondary_color3b(GLIContext context, GLbyte a, GLbyte b, GLbyte c) { DO(glSecondaryColor3b(a, b, c)) }
static void t_secondary_color3bv(GLIContext context, const GLbyte *a) { DO(glSecondaryColor3bv(a)) }
static void t_secondary_color3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glSecondaryColor3d(a, b, c)) }
static void t_secondary_color3dv(GLIContext context, const GLdouble *a) { DO(glSecondaryColor3dv(a)) }
static void t_secondary_color3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glSecondaryColor3f(a, b, c)) }
static void t_secondary_color3fv(GLIContext context, const GLfloat *a) { DO(glSecondaryColor3fv(a)) }
static void t_secondary_color3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glSecondaryColor3i(a, b, c)) }
static void t_secondary_color3iv(GLIContext context, const GLint *a) { DO(glSecondaryColor3iv(a)) }
static void t_secondary_color3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glSecondaryColor3s(a, b, c)) }
static void t_secondary_color3sv(GLIContext context, const GLshort *a) { DO(glSecondaryColor3sv(a)) }
static void t_secondary_color3ub(GLIContext context, GLubyte a, GLubyte b, GLubyte c) { DO(glSecondaryColor3ub(a, b, c)) }
static void t_secondary_color3ubv(GLIContext context, const GLubyte *a) { DO(glSecondaryColor3ubv(a)) }
static void t_secondary_color3ui(GLIContext context, GLuint a, GLuint b, GLuint c) { DO(glSecondaryColor3ui(a, b, c)) }
static void t_secondary_color3uiv(GLIContext context, const GLuint *a) { DO(glSecondaryColor3uiv(a)) }
static void t_secondary_color3us(GLIContext context, GLushort a, GLushort b, GLushort c) { DO(glSecondaryColor3us(a, b, c)) }
static void t_secondary_color3usv(GLIContext context, const GLushort *a) { DO(glSecondaryColor3usv(a)) }
static void t_secondary_color_pointer(GLIContext context, GLint a, GLenum b, GLsizei c, const GLvoid *d) { DO(glSecondaryColorPointer(a, b, c, d)) }
static void t_vertex_array_range_EXT(GLIContext context, GLsizei a, const GLvoid *b) { DO(glVertexArrayRangeAPPLE(a, b)) }
static void t_flush_vertex_array_range_EXT(GLIContext context, GLsizei a, const GLvoid *b) { DO(glFlushVertexArrayRangeAPPLE(a, b)) }
static void t_draw_range_elements(GLIContext context, GLenum a, GLuint b, GLuint c, GLsizei d, GLenum e, const GLvoid *f) { DO(glDrawRangeElements(a, b, c, d, e, f)) }
static void t_color_table(GLIContext context, GLenum a, GLenum b, GLsizei c, GLenum d, GLenum e, const GLvoid *f) { DO(glColorTable(a, b, c, d, e, f)) }
static void t_color_table_parameterfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glColorTableParameterfv(a, b, c)) }
static void t_color_table_parameteriv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glColorTableParameteriv(a, b, c)) }
static void t_copy_color_table(GLIContext context, GLenum a, GLenum b, GLint c, GLint d, GLsizei e) { DO(glCopyColorTable(a, b, c, d, e)) }
static void t_get_color_table(GLIContext context, GLenum a, GLenum b, GLenum c, GLvoid *d) { DO(glGetColorTable(a, b, c, d)) }
static void t_get_color_table_parameterfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetColorTableParameterfv(a, b, c)) }
static void t_get_color_table_parameteriv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetColorTableParameteriv(a, b, c)) }
static void t_color_sub_table(GLIContext context, GLenum a, GLsizei b, GLsizei c, GLenum d, GLenum e, const GLvoid *f) { DO(glColorSubTable(a, b, c, d, e, f)) }
static void t_copy_color_sub_table(GLIContext context, GLenum a, GLsizei b, GLint c, GLint d, GLsizei e) { DO(glCopyColorSubTable(a, b, c, d, e)) }
static void t_convolution_filter1D(GLIContext context, GLenum a, GLenum b, GLsizei c, GLenum d, GLenum e, const GLvoid *f) { DO(glConvolutionFilter1D(a, b, c, d, e, f)) }
static void t_convolution_filter2D(GLIContext context, GLenum a, GLenum b, GLsizei c, GLsizei d, GLenum e, GLenum f, const GLvoid *g) { DO(glConvolutionFilter2D(a, b, c, d, e, f, g)) }
static void t_convolution_parameterf(GLIContext context, GLenum a, GLenum b, GLfloat c) { DO(glConvolutionParameterf(a, b, c)) }
static void t_convolution_parameterfv(GLIContext context, GLenum a, GLenum b, const GLfloat *c) { DO(glConvolutionParameterfv(a, b, c)) }
static void t_convolution_parameteri(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glConvolutionParameteri(a, b, c)) }
static void t_convolution_parameteriv(GLIContext context, GLenum a, GLenum b, const GLint *c) { DO(glConvolutionParameteriv(a, b, c)) }
static void t_copy_convolution_filter1D(GLIContext context, GLenum a, GLenum b, GLint c, GLint d, GLsizei e) { DO(glCopyConvolutionFilter1D(a, b, c, d, e)) }
static void t_copy_convolution_filter2D(GLIContext context, GLenum a, GLenum b, GLint c, GLint d, GLsizei e, GLsizei f) { DO(glCopyConvolutionFilter2D(a, b, c, d, e, f)) }
static void t_get_convolution_filter(GLIContext context, GLenum a, GLenum b, GLenum c, GLvoid *d) { DO(glGetConvolutionFilter(a, b, c, d)) }
static void t_get_convolution_parameterfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetConvolutionParameterfv(a, b, c)) }
static void t_get_convolution_parameteriv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetConvolutionParameteriv(a, b, c)) }
static void t_get_separable_filter(GLIContext context, GLenum a, GLenum b, GLenum c, GLvoid *d, GLvoid *e, GLvoid *f) { DO(glGetSeparableFilter(a, b, c, d, e, f)) }
static void t_separable_filter2D(GLIContext context, GLenum a, GLenum b, GLsizei c, GLsizei d, GLenum e, GLenum f, const GLvoid *g, const GLvoid *h) { DO(glSeparableFilter2D(a, b, c, d, e, f, g, h)) }
static void t_get_histogram(GLIContext context, GLenum a, GLboolean b, GLenum c, GLenum d, GLvoid *e) { DO(glGetHistogram(a, b, c, d, e)) }
static void t_get_histogram_parameterfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetHistogramParameterfv(a, b, c)) }
static void t_get_histogram_parameteriv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetHistogramParameteriv(a, b, c)) }
static void t_get_minmax(GLIContext context, GLenum a, GLboolean b, GLenum c, GLenum d, GLvoid *e) { DO(glGetMinmax(a, b, c, d, e)) }
static void t_get_minmax_parameterfv(GLIContext context, GLenum a, GLenum b, GLfloat *c) { DO(glGetMinmaxParameterfv(a, b, c)) }
static void t_get_minmax_parameteriv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetMinmaxParameteriv(a, b, c)) }
static void t_histogram(GLIContext context, GLenum a, GLsizei b, GLenum c, GLboolean d) { DO(glHistogram(a, b, c, d)) }
static void t_minmax(GLIContext context, GLenum a, GLenum b, GLboolean c) { DO(glMinmax(a, b, c)) }
static void t_reset_histogram(GLIContext context, GLenum a) { DO(glResetHistogram(a)) }
static void t_reset_minmax(GLIContext context, GLenum a) { DO(glResetMinmax(a)) }
static void t_tex_image3D(GLIContext context, GLenum a, GLint b, GLenum c, GLsizei d, GLsizei e, GLsizei f, GLint g, GLenum h, GLenum i, const GLvoid *j) { DO(glTexImage3D(a, b, c, d, e, f, g, h, i, j)) }
static void t_tex_sub_image3D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e, GLsizei f, GLsizei g, GLsizei h, GLenum i, GLenum j, const GLvoid *k) { DO(glTexSubImage3D(a, b, c, d, e, f, g, h, i, j, k)) }
static void t_copy_tex_sub_image3D(GLIContext context, GLenum a, GLint b, GLint c, GLint d, GLint e, GLint f, GLint g, GLsizei h, GLsizei i) { DO(glCopyTexSubImage3D(a, b, c, d, e, f, g, h, i)) }
static void t_get_uniform_indices(GLIContext context, GLuint a, GLsizei b, const GLchar *const *c, GLuint *d) { DO(glGetUniformIndices(a, b, c, d)) }
static void t_get_active_uniformsiv(GLIContext context, GLuint a, GLsizei b, const GLuint *c, GLenum d, GLint *e) { DO(glGetActiveUniformsiv(a, b, c, d, e)) }
static void t_get_active_uniform_name(GLIContext context, GLuint a, GLuint b, GLsizei c, GLsizei *d, GLchar *e) { DO(glGetActiveUniformName(a, b, c, d, e)) }
static GLuint t_get_uniform_block_index(GLIContext context, GLuint a, const GLchar *b) { GIVE(glGetUniformBlockIndex(a, b)) }
static void t_get_active_uniform_blockiv(GLIContext context, GLuint a, GLuint b, GLenum c, GLint *d) { DO(glGetActiveUniformBlockiv(a, b, c, d)) }
static void t_get_active_uniform_block_name(GLIContext context, GLuint a, GLuint b, GLsizei c, GLsizei *d, GLchar *e) { DO(glGetActiveUniformBlockName(a, b, c, d, e)) }
static void t_uniform_block_binding(GLIContext context, GLuint a, GLuint b, GLuint c) { DO(glUniformBlockBinding(a, b, c)) }
static void t_texture_range_APPLE(GLIContext context, GLenum a, GLsizei b, const GLvoid *c) { DO(glTextureRangeAPPLE(a, b, c)) }
static void t_get_tex_parameter_pointerv_APPLE(GLIContext context, GLenum a, GLenum b, GLvoid **c) { DO(glGetTexParameterPointervAPPLE(a, b, c)) }
static void t_blend_equation_separate_EXT(GLIContext context, GLenum a, GLenum b) { DO(glBlendEquationSeparateEXT(a, b)) }
static void t_sample_coverage(GLIContext context, GLclampf a, GLboolean b) { DO(glSampleCoverage(a, b)) }
static void t_gen_fences_APPLE(GLIContext context, GLsizei a, GLuint *b) { DO(glGenFencesAPPLE(a, b)) }
static void t_delete_fences_APPLE(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteFencesAPPLE(a, b)) }
static void t_set_fence_APPLE(GLIContext context, GLuint a) { DO(glSetFenceAPPLE(a)) }
static GLboolean t_is_fence_APPLE(GLIContext context, GLuint a) { GIVE(glIsFenceAPPLE(a)) }
static GLboolean t_test_fence_APPLE(GLIContext context, GLuint a) { GIVE(glTestFenceAPPLE(a)) }
static void t_finish_fence_APPLE(GLIContext context, GLuint a) { DO(glFinishFenceAPPLE(a)) }
static GLboolean t_test_object_APPLE(GLIContext context, GLenum a, GLuint b) { GIVE(glTestObjectAPPLE(a, b)) }
static void t_finish_object_APPLE(GLIContext context, GLenum a, GLuint b) { DO(glFinishObjectAPPLE(a, b)) }
static void t_bind_program_ARB(GLIContext context, GLenum a, GLuint b) { DO(glBindProgramARB(a, b)) }
static void t_delete_programs_ARB(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteProgramsARB(a, b)) }
static void t_gen_programs_ARB(GLIContext context, GLsizei a, GLuint *b) { DO(glGenProgramsARB(a, b)) }
static GLboolean t_is_program_ARB(GLIContext context, GLuint a) { GIVE(glIsProgramARB(a)) }
static void t_vertex_attrib1s_ARB(GLIContext context, GLuint a, GLshort b) { DO(glVertexAttrib1sARB(a, b)) }
static void t_vertex_attrib1f_ARB(GLIContext context, GLuint a, GLfloat b) { DO(glVertexAttrib1fARB(a, b)) }
static void t_vertex_attrib1d_ARB(GLIContext context, GLuint a, GLdouble b) { DO(glVertexAttrib1dARB(a, b)) }
static void t_vertex_attrib2s_ARB(GLIContext context, GLuint a, GLshort b, GLshort c) { DO(glVertexAttrib2sARB(a, b, c)) }
static void t_vertex_attrib2f_ARB(GLIContext context, GLuint a, GLfloat b, GLfloat c) { DO(glVertexAttrib2fARB(a, b, c)) }
static void t_vertex_attrib2d_ARB(GLIContext context, GLuint a, GLdouble b, GLdouble c) { DO(glVertexAttrib2dARB(a, b, c)) }
static void t_vertex_attrib3s_ARB(GLIContext context, GLuint a, GLshort b, GLshort c, GLshort d) { DO(glVertexAttrib3sARB(a, b, c, d)) }
static void t_vertex_attrib3f_ARB(GLIContext context, GLuint a, GLfloat b, GLfloat c, GLfloat d) { DO(glVertexAttrib3fARB(a, b, c, d)) }
static void t_vertex_attrib3d_ARB(GLIContext context, GLuint a, GLdouble b, GLdouble c, GLdouble d) { DO(glVertexAttrib3dARB(a, b, c, d)) }
static void t_vertex_attrib4s_ARB(GLIContext context, GLuint a, GLshort b, GLshort c, GLshort d, GLshort e) { DO(glVertexAttrib4sARB(a, b, c, d, e)) }
static void t_vertex_attrib4f_ARB(GLIContext context, GLuint a, GLfloat b, GLfloat c, GLfloat d, GLfloat e) { DO(glVertexAttrib4fARB(a, b, c, d, e)) }
static void t_vertex_attrib4d_ARB(GLIContext context, GLuint a, GLdouble b, GLdouble c, GLdouble d, GLdouble e) { DO(glVertexAttrib4dARB(a, b, c, d, e)) }
static void t_vertex_attrib4Nub_ARB(GLIContext context, GLuint a, GLubyte b, GLubyte c, GLubyte d, GLubyte e) { DO(glVertexAttrib4NubARB(a, b, c, d, e)) }
static void t_vertex_attrib1sv_ARB(GLIContext context, GLuint a, const GLshort *b) { DO(glVertexAttrib1svARB(a, b)) }
static void t_vertex_attrib1fv_ARB(GLIContext context, GLuint a, const GLfloat *b) { DO(glVertexAttrib1fvARB(a, b)) }
static void t_vertex_attrib1dv_ARB(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttrib1dvARB(a, b)) }
static void t_vertex_attrib2sv_ARB(GLIContext context, GLuint a, const GLshort *b) { DO(glVertexAttrib2svARB(a, b)) }
static void t_vertex_attrib2fv_ARB(GLIContext context, GLuint a, const GLfloat *b) { DO(glVertexAttrib2fvARB(a, b)) }
static void t_vertex_attrib2dv_ARB(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttrib2dvARB(a, b)) }
static void t_vertex_attrib3sv_ARB(GLIContext context, GLuint a, const GLshort *b) { DO(glVertexAttrib3svARB(a, b)) }
static void t_vertex_attrib3fv_ARB(GLIContext context, GLuint a, const GLfloat *b) { DO(glVertexAttrib3fvARB(a, b)) }
static void t_vertex_attrib3dv_ARB(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttrib3dvARB(a, b)) }
static void t_vertex_attrib4bv_ARB(GLIContext context, GLuint a, const GLbyte *b) { DO(glVertexAttrib4bvARB(a, b)) }
static void t_vertex_attrib4sv_ARB(GLIContext context, GLuint a, const GLshort *b) { DO(glVertexAttrib4svARB(a, b)) }
static void t_vertex_attrib4iv_ARB(GLIContext context, GLuint a, const GLint *b) { DO(glVertexAttrib4ivARB(a, b)) }
static void t_vertex_attrib4ubv_ARB(GLIContext context, GLuint a, const GLubyte *b) { DO(glVertexAttrib4ubvARB(a, b)) }
static void t_vertex_attrib4usv_ARB(GLIContext context, GLuint a, const GLushort *b) { DO(glVertexAttrib4usvARB(a, b)) }
static void t_vertex_attrib4uiv_ARB(GLIContext context, GLuint a, const GLuint *b) { DO(glVertexAttrib4uivARB(a, b)) }
static void t_vertex_attrib4fv_ARB(GLIContext context, GLuint a, const GLfloat *b) { DO(glVertexAttrib4fvARB(a, b)) }
static void t_vertex_attrib4dv_ARB(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttrib4dvARB(a, b)) }
static void t_vertex_attrib4Nbv_ARB(GLIContext context, GLuint a, const GLbyte *b) { DO(glVertexAttrib4NbvARB(a, b)) }
static void t_vertex_attrib4Nsv_ARB(GLIContext context, GLuint a, const GLshort *b) { DO(glVertexAttrib4NsvARB(a, b)) }
static void t_vertex_attrib4Niv_ARB(GLIContext context, GLuint a, const GLint *b) { DO(glVertexAttrib4NivARB(a, b)) }
static void t_vertex_attrib4Nubv_ARB(GLIContext context, GLuint a, const GLubyte *b) { DO(glVertexAttrib4NubvARB(a, b)) }
static void t_vertex_attrib4Nusv_ARB(GLIContext context, GLuint a, const GLushort *b) { DO(glVertexAttrib4NusvARB(a, b)) }
static void t_vertex_attrib4Nuiv_ARB(GLIContext context, GLuint a, const GLuint *b) { DO(glVertexAttrib4NuivARB(a, b)) }
static void t_vertex_attrib_pointer_ARB(GLIContext context, GLuint a, GLint b, GLenum c, GLboolean d, GLsizei e, const GLvoid *f) { DO(glVertexAttribPointerARB(a, b, c, d, e, f)) }
static void t_enable_vertex_attrib_array_ARB(GLIContext context, GLuint a) { DO(glEnableVertexAttribArrayARB(a)) }
static void t_disable_vertex_attrib_array_ARB(GLIContext context, GLuint a) { DO(glDisableVertexAttribArrayARB(a)) }
static void t_get_vertex_attribdv_ARB(GLIContext context, GLuint a, GLenum b, GLdouble *c) { DO(glGetVertexAttribdvARB(a, b, c)) }
static void t_get_vertex_attribfv_ARB(GLIContext context, GLuint a, GLenum b, GLfloat *c) { DO(glGetVertexAttribfvARB(a, b, c)) }
static void t_get_vertex_attribiv_ARB(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetVertexAttribivARB(a, b, c)) }
static void t_get_vertex_attrib_pointerv_ARB(GLIContext context, GLuint a, GLenum b, GLvoid **c) { DO(glGetVertexAttribPointervARB(a, b, c)) }
static void t_program_env_parameter4d_ARB(GLIContext context, GLenum a, GLuint b, GLdouble c, GLdouble d, GLdouble e, GLdouble f) { DO(glProgramEnvParameter4dARB(a, b, c, d, e, f)) }
static void t_program_env_parameter4dv_ARB(GLIContext context, GLenum a, GLuint b, const GLdouble *c) { DO(glProgramEnvParameter4dvARB(a, b, c)) }
static void t_program_env_parameter4f_ARB(GLIContext context, GLenum a, GLuint b, GLfloat c, GLfloat d, GLfloat e, GLfloat f) { DO(glProgramEnvParameter4fARB(a, b, c, d, e, f)) }
static void t_program_env_parameter4fv_ARB(GLIContext context, GLenum a, GLuint b, const GLfloat *c) { DO(glProgramEnvParameter4fvARB(a, b, c)) }
static void t_program_local_parameter4d_ARB(GLIContext context, GLenum a, GLuint b, GLdouble c, GLdouble d, GLdouble e, GLdouble f) { DO(glProgramLocalParameter4dARB(a, b, c, d, e, f)) }
static void t_program_local_parameter4dv_ARB(GLIContext context, GLenum a, GLuint b, const GLdouble *c) { DO(glProgramLocalParameter4dvARB(a, b, c)) }
static void t_program_local_parameter4f_ARB(GLIContext context, GLenum a, GLuint b, GLfloat c, GLfloat d, GLfloat e, GLfloat f) { DO(glProgramLocalParameter4fARB(a, b, c, d, e, f)) }
static void t_program_local_parameter4fv_ARB(GLIContext context, GLenum a, GLuint b, const GLfloat *c) { DO(glProgramLocalParameter4fvARB(a, b, c)) }
static void t_get_program_env_parameterdv_ARB(GLIContext context, GLenum a, GLuint b, GLdouble *c) { DO(glGetProgramEnvParameterdvARB(a, b, c)) }
static void t_get_program_env_parameterfv_ARB(GLIContext context, GLenum a, GLuint b, GLfloat *c) { DO(glGetProgramEnvParameterfvARB(a, b, c)) }
static void t_get_program_local_parameterdv_ARB(GLIContext context, GLenum a, GLuint b, GLdouble *c) { DO(glGetProgramLocalParameterdvARB(a, b, c)) }
static void t_get_program_local_parameterfv_ARB(GLIContext context, GLenum a, GLuint b, GLfloat *c) { DO(glGetProgramLocalParameterfvARB(a, b, c)) }
static void t_program_string_ARB(GLIContext context, GLenum a, GLenum b, GLsizei c, const GLvoid *d) { DO(glProgramStringARB(a, b, c, d)) }
static void t_get_program_string_ARB(GLIContext context, GLenum a, GLenum b, GLvoid *c) { DO(glGetProgramStringARB(a, b, c)) }
static void t_get_programiv_ARB(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetProgramivARB(a, b, c)) }
static void t_enable_vertex_attrib_ARB(GLIContext context, GLuint a, GLenum b) { DO(glEnableVertexAttribAPPLE(a, b)) }
static void t_disable_vertex_attrib_ARB(GLIContext context, GLuint a, GLenum b) { DO(glDisableVertexAttribAPPLE(a, b)) }
static GLboolean t_is_vertex_attrib_enabled_ARB(GLIContext context, GLuint a, GLenum b) { GIVE(glIsVertexAttribEnabledAPPLE(a, b)) }
static void t_map_vertex_attrib1d_ARB(GLIContext context, GLuint a, GLuint b, GLdouble c, GLdouble d, GLint e, GLint f, const GLdouble *g) { DO(glMapVertexAttrib1dAPPLE(a, b, c, d, e, f, g)) }
static void t_map_vertex_attrib1f_ARB(GLIContext context, GLuint a, GLuint b, GLfloat c, GLfloat d, GLint e, GLint f, const GLfloat *g) { DO(glMapVertexAttrib1fAPPLE(a, b, c, d, e, f, g)) }
static void t_map_vertex_attrib2d_ARB(GLIContext context, GLuint a, GLuint b, GLdouble c, GLdouble d, GLint e, GLint f, GLdouble g, GLdouble h, GLint i, GLint j, const GLdouble *k) { DO(glMapVertexAttrib2dAPPLE(a, b, c, d, e, f, g, h, i, j, k)) }
static void t_map_vertex_attrib2f_ARB(GLIContext context, GLuint a, GLuint b, GLfloat c, GLfloat d, GLint e, GLint f, GLfloat g, GLfloat h, GLint i, GLint j, const GLfloat *k) { DO(glMapVertexAttrib2fAPPLE(a, b, c, d, e, f, g, h, i, j, k)) }
static void t_point_parameterf(GLIContext context, GLenum a, GLfloat b) { DO(glPointParameterf(a, b)) }
static void t_point_parameterfv(GLIContext context, GLenum a, const GLfloat *b) { DO(glPointParameterfv(a, b)) }
static void t_point_parameteri(GLIContext context, GLenum a, GLint b) { DO(glPointParameteri(a, b)) }
static void t_point_parameteriv(GLIContext context, GLenum a, const GLint *b) { DO(glPointParameteriv(a, b)) }
static void t_fog_coordf(GLIContext context, GLfloat a) { DO(glFogCoordf(a)) }
static void t_fog_coordfv(GLIContext context, const GLfloat *a) { DO(glFogCoordfv(a)) }
static void t_fog_coordd(GLIContext context, GLdouble a) { DO(glFogCoordd(a)) }
static void t_fog_coorddv(GLIContext context, const GLdouble *a) { DO(glFogCoorddv(a)) }
static void t_fog_coord_pointer(GLIContext context, GLenum a, GLsizei b, const GLvoid *c) { DO(glFogCoordPointer(a, b, c)) }
static void t_vertex_array_parameteri_EXT(GLIContext context, GLenum a, GLint b) { DO(glVertexArrayParameteriAPPLE(a, b)) }
static void t_bind_vertex_array_EXT(GLIContext context, GLuint a) { DO(glBindVertexArrayAPPLE(a)) }
static void t_delete_vertex_arrays_EXT(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteVertexArraysAPPLE(a, b)) }
static void t_gen_vertex_arrays_EXT(GLIContext context, GLsizei a, GLuint *b) { DO(glGenVertexArraysAPPLE(a, b)) }
static GLboolean t_is_vertex_array_EXT(GLIContext context, GLuint a) { GIVE(glIsVertexArrayAPPLE(a)) }
static void t_element_pointer_APPLE(GLIContext context, GLenum a, const GLvoid *b) { DO(glElementPointerAPPLE(a, b)) }
static void t_draw_element_array_APPLE(GLIContext context, GLenum a, GLint b, GLsizei c) { DO(glDrawElementArrayAPPLE(a, b, c)) }
static void t_draw_range_element_array_APPLE(GLIContext context, GLenum a, GLuint b, GLuint c, GLint d, GLsizei e) { DO(glDrawRangeElementArrayAPPLE(a, b, c, d, e)) }
static void t_weightbv_ARB(GLIContext context, GLint a, const GLbyte *b) { DO(glWeightbvARB(a, b)) }
static void t_weightsv_ARB(GLIContext context, GLint a, const GLshort *b) { DO(glWeightsvARB(a, b)) }
static void t_weightiv_ARB(GLIContext context, GLint a, const GLint *b) { DO(glWeightivARB(a, b)) }
static void t_weightfv_ARB(GLIContext context, GLint a, const GLfloat *b) { DO(glWeightfvARB(a, b)) }
static void t_weightdv_ARB(GLIContext context, GLint a, const GLdouble *b) { DO(glWeightdvARB(a, b)) }
static void t_weightubv_ARB(GLIContext context, GLint a, const GLubyte *b) { DO(glWeightubvARB(a, b)) }
static void t_weightusv_ARB(GLIContext context, GLint a, const GLushort *b) { DO(glWeightusvARB(a, b)) }
static void t_weightuiv_ARB(GLIContext context, GLint a, const GLuint *b) { DO(glWeightuivARB(a, b)) }
static void t_weight_pointer_ARB(GLIContext context, GLint a, GLenum b, GLsizei c, const GLvoid *d) { DO(glWeightPointerARB(a, b, c, d)) }
static void t_vertex_blend_ARB(GLIContext context, GLint a) { DO(glVertexBlendARB(a)) }
static void t_multi_draw_arrays(GLIContext context, GLenum a, const GLint *b, const GLsizei *c, GLsizei d) { DO(glMultiDrawArrays(a, b, c, d)) }
static void t_multi_draw_elements(GLIContext context, GLenum a, const GLsizei *b, GLenum c, const GLvoid *const *d, GLsizei e) { DO(glMultiDrawElements(a, b, c, d, e)) }
static void t_window_pos2d(GLIContext context, GLdouble a, GLdouble b) { DO(glWindowPos2d(a, b)) }
static void t_window_pos2dv(GLIContext context, const GLdouble *a) { DO(glWindowPos2dv(a)) }
static void t_window_pos2f(GLIContext context, GLfloat a, GLfloat b) { DO(glWindowPos2f(a, b)) }
static void t_window_pos2fv(GLIContext context, const GLfloat *a) { DO(glWindowPos2fv(a)) }
static void t_window_pos2i(GLIContext context, GLint a, GLint b) { DO(glWindowPos2i(a, b)) }
static void t_window_pos2iv(GLIContext context, const GLint *a) { DO(glWindowPos2iv(a)) }
static void t_window_pos2s(GLIContext context, GLshort a, GLshort b) { DO(glWindowPos2s(a, b)) }
static void t_window_pos2sv(GLIContext context, const GLshort *a) { DO(glWindowPos2sv(a)) }
static void t_window_pos3d(GLIContext context, GLdouble a, GLdouble b, GLdouble c) { DO(glWindowPos3d(a, b, c)) }
static void t_window_pos3dv(GLIContext context, const GLdouble *a) { DO(glWindowPos3dv(a)) }
static void t_window_pos3f(GLIContext context, GLfloat a, GLfloat b, GLfloat c) { DO(glWindowPos3f(a, b, c)) }
static void t_window_pos3fv(GLIContext context, const GLfloat *a) { DO(glWindowPos3fv(a)) }
static void t_window_pos3i(GLIContext context, GLint a, GLint b, GLint c) { DO(glWindowPos3i(a, b, c)) }
static void t_window_pos3iv(GLIContext context, const GLint *a) { DO(glWindowPos3iv(a)) }
static void t_window_pos3s(GLIContext context, GLshort a, GLshort b, GLshort c) { DO(glWindowPos3s(a, b, c)) }
static void t_window_pos3sv(GLIContext context, const GLshort *a) { DO(glWindowPos3sv(a)) }
static void t_active_stencil_face_EXT(GLIContext context, GLenum a) { DO(glActiveStencilFaceEXT(a)) }
static void t_stencil_op_separate_ATI(GLIContext context, GLenum a, GLenum b, GLenum c, GLenum d) { DO(glStencilOpSeparateATI(a, b, c, d)) }
static void t_stencil_func_separate_ATI(GLIContext context, GLenum a, GLenum b, GLint c, GLuint d) { DO(glStencilFuncSeparateATI(a, b, c, d)) }
static void t_flush_render_APPLE(GLIContext context) { DO(glFlushRenderAPPLE()) }
static void t_finish_render_APPLE(GLIContext context) { DO(glFinishRenderAPPLE()) }
static void t_swap_APPLE(GLIContext context) { DO(glSwapAPPLE()) }
static void t_delete_object_ARB(GLIContext context, GLhandleARB a) { DO(glDeleteObjectARB(a)) }
static GLhandleARB t_get_handle_ARB(GLIContext context, GLenum a) { GIVE(glGetHandleARB(a)) }
static void t_detach_object_ARB(GLIContext context, GLhandleARB a, GLhandleARB b) { DO(glDetachObjectARB(a, b)) }
static GLhandleARB t_create_shader_object_ARB(GLIContext context, GLenum a) { GIVE(glCreateShaderObjectARB(a)) }
static void t_shader_source_ARB(GLIContext context, GLhandleARB a, GLsizei b, const GLcharARB *const *c, const GLint *d) { DO(glShaderSourceARB(a, b, c, d)) }
static void t_compile_shader_ARB(GLIContext context, GLhandleARB a) { DO(glCompileShaderARB(a)) }
static GLhandleARB t_create_program_object_ARB(GLIContext context) { GIVE(glCreateProgramObjectARB()) }
static void t_attach_object_ARB(GLIContext context, GLhandleARB a, GLhandleARB b) { DO(glAttachObjectARB(a, b)) }
static void t_link_program_ARB(GLIContext context, GLhandleARB a) { DO(glLinkProgramARB(a)) }
static void t_use_program_object_ARB(GLIContext context, GLhandleARB a) { DO(glUseProgramObjectARB(a)) }
static void t_validate_program_ARB(GLIContext context, GLhandleARB a) { DO(glValidateProgramARB(a)) }
static void t_uniform1f_ARB(GLIContext context, GLint a, GLfloat b) { DO(glUniform1fARB(a, b)) }
static void t_uniform2f_ARB(GLIContext context, GLint a, GLfloat b, GLfloat c) { DO(glUniform2fARB(a, b, c)) }
static void t_uniform3f_ARB(GLIContext context, GLint a, GLfloat b, GLfloat c, GLfloat d) { DO(glUniform3fARB(a, b, c, d)) }
static void t_uniform4f_ARB(GLIContext context, GLint a, GLfloat b, GLfloat c, GLfloat d, GLfloat e) { DO(glUniform4fARB(a, b, c, d, e)) }
static void t_uniform1i_ARB(GLIContext context, GLint a, GLint b) { DO(glUniform1iARB(a, b)) }
static void t_uniform2i_ARB(GLIContext context, GLint a, GLint b, GLint c) { DO(glUniform2iARB(a, b, c)) }
static void t_uniform3i_ARB(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glUniform3iARB(a, b, c, d)) }
static void t_uniform4i_ARB(GLIContext context, GLint a, GLint b, GLint c, GLint d, GLint e) { DO(glUniform4iARB(a, b, c, d, e)) }
static void t_uniform1fv_ARB(GLIContext context, GLint a, GLsizei b, const GLfloat *c) { DO(glUniform1fvARB(a, b, c)) }
static void t_uniform2fv_ARB(GLIContext context, GLint a, GLsizei b, const GLfloat *c) { DO(glUniform2fvARB(a, b, c)) }
static void t_uniform3fv_ARB(GLIContext context, GLint a, GLsizei b, const GLfloat *c) { DO(glUniform3fvARB(a, b, c)) }
static void t_uniform4fv_ARB(GLIContext context, GLint a, GLsizei b, const GLfloat *c) { DO(glUniform4fvARB(a, b, c)) }
static void t_uniform1iv_ARB(GLIContext context, GLint a, GLsizei b, const GLint *c) { DO(glUniform1ivARB(a, b, c)) }
static void t_uniform2iv_ARB(GLIContext context, GLint a, GLsizei b, const GLint *c) { DO(glUniform2ivARB(a, b, c)) }
static void t_uniform3iv_ARB(GLIContext context, GLint a, GLsizei b, const GLint *c) { DO(glUniform3ivARB(a, b, c)) }
static void t_uniform4iv_ARB(GLIContext context, GLint a, GLsizei b, const GLint *c) { DO(glUniform4ivARB(a, b, c)) }
static void t_uniform_matrix2fv_ARB(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix2fvARB(a, b, c, d)) }
static void t_uniform_matrix3fv_ARB(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix3fvARB(a, b, c, d)) }
static void t_uniform_matrix4fv_ARB(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix4fvARB(a, b, c, d)) }
static void t_get_object_parameterfv_ARB(GLIContext context, GLhandleARB a, GLenum b, GLfloat *c) { DO(glGetObjectParameterfvARB(a, b, c)) }
static void t_get_object_parameteriv_ARB(GLIContext context, GLhandleARB a, GLenum b, GLint *c) { DO(glGetObjectParameterivARB(a, b, c)) }
static void t_get_info_log_ARB(GLIContext context, GLhandleARB a, GLsizei b, GLsizei *c, GLcharARB *d) { DO(glGetInfoLogARB(a, b, c, d)) }
static void t_get_attached_objects_ARB(GLIContext context, GLhandleARB a, GLsizei b, GLsizei *c, GLhandleARB *d) { DO(glGetAttachedObjectsARB(a, b, c, d)) }
static GLint t_get_uniform_location_ARB(GLIContext context, GLhandleARB a, const GLcharARB *b) { GIVE(glGetUniformLocationARB(a, b)) }
static void t_get_active_uniform_ARB(GLIContext context, GLhandleARB a, GLuint b, GLsizei c, GLsizei *d, GLint *e, GLenum *f, GLcharARB *g) { DO(glGetActiveUniformARB(a, b, c, d, e, f, g)) }
static void t_get_uniformfv_ARB(GLIContext context, GLhandleARB a, GLint b, GLfloat *c) { DO(glGetUniformfvARB(a, b, c)) }
static void t_get_uniformiv_ARB(GLIContext context, GLhandleARB a, GLint b, GLint *c) { DO(glGetUniformivARB(a, b, c)) }
static void t_get_shader_source_ARB(GLIContext context, GLhandleARB a, GLsizei b, GLsizei *c, GLcharARB *d) { DO(glGetShaderSourceARB(a, b, c, d)) }
static void t_bind_attrib_location_ARB(GLIContext context, GLhandleARB a, GLuint b, const GLcharARB *c) { DO(glBindAttribLocationARB(a, b, c)) }
static void t_get_active_attrib_ARB(GLIContext context, GLhandleARB a, GLuint b, GLsizei c, GLsizei *d, GLint *e, GLenum *f, GLcharARB *g) { DO(glGetActiveAttribARB(a, b, c, d, e, f, g)) }
static GLint t_get_attrib_location_ARB(GLIContext context, GLhandleARB a, const GLcharARB *b) { GIVE(glGetAttribLocationARB(a, b)) }
static void t_clamp_color_ARB(GLIContext context, GLenum a, GLenum b) { DO(glClampColorARB(a, b)) }
static void t_gen_queries(GLIContext context, GLsizei a, GLuint *b) { DO(glGenQueries(a, b)) }
static void t_delete_queries(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteQueries(a, b)) }
static GLboolean t_is_query(GLIContext context, GLuint a) { GIVE(glIsQuery(a)) }
static void t_begin_query(GLIContext context, GLenum a, GLuint b) { DO(glBeginQuery(a, b)) }
static void t_end_query(GLIContext context, GLenum a) { DO(glEndQuery(a)) }
static void t_get_queryiv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetQueryiv(a, b, c)) }
static void t_get_query_objectiv(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetQueryObjectiv(a, b, c)) }
static void t_get_query_objectuiv(GLIContext context, GLuint a, GLenum b, GLuint *c) { DO(glGetQueryObjectuiv(a, b, c)) }
static void t_bind_buffer(GLIContext context, GLenum a, GLuint b) { DO(glBindBuffer(a, b)) }
static void t_delete_buffers(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteBuffers(a, b)) }
static void t_gen_buffers(GLIContext context, GLsizei a, GLuint *b) { DO(glGenBuffers(a, b)) }
static GLboolean t_is_buffer(GLIContext context, GLuint a) { GIVE(glIsBuffer(a)) }
static void t_buffer_data(GLIContext context, GLenum a, GLsizeiptrARB b, const GLvoid *c, GLenum d) { DO(glBufferData(a, b, c, d)) }
static void t_buffer_sub_data(GLIContext context, GLenum a, GLintptrARB b, GLsizeiptrARB c, const GLvoid *d) { DO(glBufferSubData(a, b, c, d)) }
static void t_get_buffer_sub_data(GLIContext context, GLenum a, GLintptrARB b, GLsizeiptrARB c, GLvoid *d) { DO(glGetBufferSubData(a, b, c, d)) }
static GLvoid *t_map_buffer(GLIContext context, GLenum a, GLenum b) { GIVE(glMapBuffer(a, b)) }
static GLboolean t_unmap_buffer(GLIContext context, GLenum a) { GIVE(glUnmapBuffer(a)) }
static void t_get_buffer_parameteriv(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetBufferParameteriv(a, b, c)) }
static void t_get_buffer_pointerv(GLIContext context, GLenum a, GLenum b, GLvoid **c) { DO(glGetBufferPointerv(a, b, c)) }
static void t_depth_bounds_EXT(GLIContext context, GLclampd a, GLclampd b) { DO(glDepthBoundsEXT(a, b)) }
static void t_draw_buffers_ARB(GLIContext context, GLsizei a, const GLenum *b) { DO(glDrawBuffersARB(a, b)) }
static GLboolean t_is_shader(GLIContext context, GLuint a) { GIVE(glIsShader(a)) }
static GLboolean t_is_program(GLIContext context, GLuint a) { GIVE(glIsProgram(a)) }
static void t_get_shaderiv(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetShaderiv(a, b, c)) }
static void t_get_programiv(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetProgramiv(a, b, c)) }
static void t_get_shader_info_log(GLIContext context, GLuint a, GLsizei b, GLsizei *c, GLchar *d) { DO(glGetShaderInfoLog(a, b, c, d)) }
static void t_get_program_info_log(GLIContext context, GLuint a, GLsizei b, GLsizei *c, GLchar *d) { DO(glGetProgramInfoLog(a, b, c, d)) }
static void t_stencil_func_separate(GLIContext context, GLenum a, GLenum b, GLint c, GLuint d) { DO(glStencilFuncSeparate(a, b, c, d)) }
static void t_stencil_mask_separate(GLIContext context, GLenum a, GLuint b) { DO(glStencilMaskSeparate(a, b)) }
static void t_multi_draw_element_array_APPLE(GLIContext context, GLenum a, const GLint *b, const GLsizei *c, GLsizei d) { DO(glMultiDrawElementArrayAPPLE(a, b, c, d)) }
static void t_multi_draw_range_element_array_APPLE(GLIContext context, GLenum a, GLuint b, GLuint c, const GLint *d, const GLsizei *e, GLsizei f) { DO(glMultiDrawRangeElementArrayAPPLE(a, b, c, d, e, f)) }
static GLboolean t_is_renderbuffer_EXT(GLIContext context, GLuint a) { GIVE(glIsRenderbufferEXT(a)) }
static void t_bind_renderbuffer_EXT(GLIContext context, GLenum a, GLuint b) { DO(glBindRenderbufferEXT(a, b)) }
static void t_delete_renderbuffers_EXT(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteRenderbuffersEXT(a, b)) }
static void t_gen_renderbuffers_EXT(GLIContext context, GLsizei a, GLuint *b) { DO(glGenRenderbuffersEXT(a, b)) }
static void t_renderbuffer_storage_EXT(GLIContext context, GLenum a, GLenum b, GLsizei c, GLsizei d) { DO(glRenderbufferStorageEXT(a, b, c, d)) }
static void t_get_renderbuffer_parameteriv_EXT(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetRenderbufferParameterivEXT(a, b, c)) }
static GLboolean t_is_framebuffer_EXT(GLIContext context, GLuint a) { GIVE(glIsFramebufferEXT(a)) }
static void t_bind_framebuffer_EXT(GLIContext context, GLenum a, GLuint b) { DO(glBindFramebufferEXT(a, b)) }
static void t_delete_framebuffers_EXT(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteFramebuffersEXT(a, b)) }
static void t_gen_framebuffers_EXT(GLIContext context, GLsizei a, GLuint *b) { DO(glGenFramebuffersEXT(a, b)) }
static GLenum t_check_framebuffer_status_EXT(GLIContext context, GLenum a) { GIVE(glCheckFramebufferStatusEXT(a)) }
static void t_framebuffer_texture1D_EXT(GLIContext context, GLenum a, GLenum b, GLenum c, GLuint d, GLint e) { DO(glFramebufferTexture1DEXT(a, b, c, d, e)) }
static void t_framebuffer_texture2D_EXT(GLIContext context, GLenum a, GLenum b, GLenum c, GLuint d, GLint e) { DO(glFramebufferTexture2DEXT(a, b, c, d, e)) }
static void t_framebuffer_texture3D_EXT(GLIContext context, GLenum a, GLenum b, GLenum c, GLuint d, GLint e, GLint f) { DO(glFramebufferTexture3DEXT(a, b, c, d, e, f)) }
static void t_framebuffer_renderbuffer_EXT(GLIContext context, GLenum a, GLenum b, GLenum c, GLuint d) { DO(glFramebufferRenderbufferEXT(a, b, c, d)) }
static void t_get_framebuffer_attachment_parameteriv_EXT(GLIContext context, GLenum a, GLenum b, GLenum c, GLint *d) { DO(glGetFramebufferAttachmentParameterivEXT(a, b, c, d)) }
static void t_generate_mipmap_EXT(GLIContext context, GLenum a) { DO(glGenerateMipmapEXT(a)) }
static void t_buffer_parameteri_APPLE(GLIContext context, GLenum a, GLenum b, GLint c) { DO(glBufferParameteriAPPLE(a, b, c)) }
static void t_flush_mapped_buffer_range_APPLE(GLIContext context, GLenum a, GLintptr b, GLsizeiptr c) { DO(glFlushMappedBufferRangeAPPLE(a, b, c)) }
static void t_program_env_parameters4fv_EXT(GLIContext context, GLenum a, GLuint b, GLsizei c, const GLfloat *d) { DO(glProgramEnvParameters4fvEXT(a, b, c, d)) }
static void t_program_local_parameters4fv_EXT(GLIContext context, GLenum a, GLuint b, GLsizei c, const GLfloat *d) { DO(glProgramLocalParameters4fvEXT(a, b, c, d)) }
static GLenum t_object_purgeable_APPLE(GLIContext context, GLenum a, GLuint b, GLenum c) { GIVE(glObjectPurgeableAPPLE(a, b, c)) }
static GLenum t_object_unpurgeable_APPLE(GLIContext context, GLenum a, GLuint b, GLenum c) { GIVE(glObjectUnpurgeableAPPLE(a, b, c)) }
static void t_get_object_parameteriv_APPLE(GLIContext context, GLenum a, GLuint b, GLenum c, GLint *d) { DO(glGetObjectParameterivAPPLE(a, b, c, d)) }
static void t_program_parameteri_EXT(GLIContext context, GLuint a, GLenum b, GLint c) { DO(glProgramParameteriEXT(a, b, c)) }
static void t_framebuffer_texture_EXT(GLIContext context, GLenum a, GLenum b, GLuint c, GLint d) { DO(glFramebufferTextureEXT(a, b, c, d)) }
static void t_framebuffer_texture_layer_EXT(GLIContext context, GLenum a, GLenum b, GLuint c, GLint d, GLint e) { DO(glFramebufferTextureLayerEXT(a, b, c, d, e)) }
static void t_framebuffer_texture_face_EXT(GLIContext context, GLenum a, GLenum b, GLuint c, GLint d, GLenum e) { DO(glFramebufferTextureFaceEXT(a, b, c, d, e)) }
static void t_bind_buffer_range_EXT(GLIContext context, GLenum a, GLuint b, GLuint c, GLintptr d, GLsizeiptr e) { DO(glBindBufferRangeEXT(a, b, c, d, e)) }
static void t_bind_buffer_offset_EXT(GLIContext context, GLenum a, GLuint b, GLuint c, GLintptr d) { DO(glBindBufferOffsetEXT(a, b, c, d)) }
static void t_bind_buffer_base_EXT(GLIContext context, GLenum a, GLuint b, GLuint c) { DO(glBindBufferBaseEXT(a, b, c)) }
static void t_begin_transform_feedback_EXT(GLIContext context, GLenum a) { DO(glBeginTransformFeedbackEXT(a)) }
static void t_end_transform_feedback_EXT(GLIContext context) { DO(glEndTransformFeedbackEXT()) }
static void t_transform_feedback_varyings_EXT(GLIContext context, GLuint a, GLsizei b, const GLchar *const *c, GLenum d) { DO(glTransformFeedbackVaryingsEXT(a, b, c, d)) }
static void t_get_transform_feedback_varying_EXT(GLIContext context, GLuint a, GLuint b, GLsizei c, GLsizei *d, GLsizei *e, GLenum *f, GLchar *g) { DO(glGetTransformFeedbackVaryingEXT(a, b, c, d, e, f, g)) }
static void t_get_integer_indexedv_EXT(GLIContext context, GLenum a, GLuint b, GLint *c) { DO(glGetIntegerIndexedvEXT(a, b, c)) }
static void t_get_boolean_indexedv_EXT(GLIContext context, GLenum a, GLuint b, GLboolean *c) { DO(glGetBooleanIndexedvEXT(a, b, c)) }
static void t_uniform_buffer_EXT(GLIContext context, GLuint a, GLint b, GLuint c) { DO(glUniformBufferEXT(a, b, c)) }
static GLint t_get_uniform_buffer_size_EXT(GLIContext context, GLuint a, GLint b) { GIVE(glGetUniformBufferSizeEXT(a, b)) }
static void t_clear_colorIi_EXT(GLIContext context, GLint a, GLint b, GLint c, GLint d) { DO(glClearColorIiEXT(a, b, c, d)) }
static void t_clear_colorIui_EXT(GLIContext context, GLuint a, GLuint b, GLuint c, GLuint d) { DO(glClearColorIuiEXT(a, b, c, d)) }
static void t_tex_parameterIiv_EXT(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glTexParameterIivEXT(a, b, c)) }
static void t_tex_parameterIuiv_EXT(GLIContext context, GLenum a, GLenum b, GLuint *c) { DO(glTexParameterIuivEXT(a, b, c)) }
static void t_get_tex_parameterIiv_EXT(GLIContext context, GLenum a, GLenum b, GLint *c) { DO(glGetTexParameterIivEXT(a, b, c)) }
static void t_get_tex_parameterIuiv_EXT(GLIContext context, GLenum a, GLenum b, GLuint *c) { DO(glGetTexParameterIuivEXT(a, b, c)) }
static void t_vertex_attribI1i_EXT(GLIContext context, GLuint a, GLint b) { DO(glVertexAttribI1iEXT(a, b)) }
static void t_vertex_attribI2i_EXT(GLIContext context, GLuint a, GLint b, GLint c) { DO(glVertexAttribI2iEXT(a, b, c)) }
static void t_vertex_attribI3i_EXT(GLIContext context, GLuint a, GLint b, GLint c, GLint d) { DO(glVertexAttribI3iEXT(a, b, c, d)) }
static void t_vertex_attribI4i_EXT(GLIContext context, GLuint a, GLint b, GLint c, GLint d, GLint e) { DO(glVertexAttribI4iEXT(a, b, c, d, e)) }
static void t_vertex_attribI1ui_EXT(GLIContext context, GLuint a, GLuint b) { DO(glVertexAttribI1uiEXT(a, b)) }
static void t_vertex_attribI2ui_EXT(GLIContext context, GLuint a, GLuint b, GLuint c) { DO(glVertexAttribI2uiEXT(a, b, c)) }
static void t_vertex_attribI3ui_EXT(GLIContext context, GLuint a, GLuint b, GLuint c, GLuint d) { DO(glVertexAttribI3uiEXT(a, b, c, d)) }
static void t_vertex_attribI4ui_EXT(GLIContext context, GLuint a, GLuint b, GLuint c, GLuint d, GLuint e) { DO(glVertexAttribI4uiEXT(a, b, c, d, e)) }
static void t_vertex_attribI1iv_EXT(GLIContext context, GLuint a, const GLint *b) { DO(glVertexAttribI1ivEXT(a, b)) }
static void t_vertex_attribI2iv_EXT(GLIContext context, GLuint a, const GLint *b) { DO(glVertexAttribI2ivEXT(a, b)) }
static void t_vertex_attribI3iv_EXT(GLIContext context, GLuint a, const GLint *b) { DO(glVertexAttribI3ivEXT(a, b)) }
static void t_vertex_attribI4iv_EXT(GLIContext context, GLuint a, const GLint *b) { DO(glVertexAttribI4ivEXT(a, b)) }
static void t_vertex_attribI1uiv_EXT(GLIContext context, GLuint a, const GLuint *b) { DO(glVertexAttribI1uivEXT(a, b)) }
static void t_vertex_attribI2uiv_EXT(GLIContext context, GLuint a, const GLuint *b) { DO(glVertexAttribI2uivEXT(a, b)) }
static void t_vertex_attribI3uiv_EXT(GLIContext context, GLuint a, const GLuint *b) { DO(glVertexAttribI3uivEXT(a, b)) }
static void t_vertex_attribI4uiv_EXT(GLIContext context, GLuint a, const GLuint *b) { DO(glVertexAttribI4uivEXT(a, b)) }
static void t_vertex_attribI4bv_EXT(GLIContext context, GLuint a, const GLbyte *b) { DO(glVertexAttribI4bvEXT(a, b)) }
static void t_vertex_attribI4sv_EXT(GLIContext context, GLuint a, const GLshort *b) { DO(glVertexAttribI4svEXT(a, b)) }
static void t_vertex_attribI4ubv_EXT(GLIContext context, GLuint a, const GLubyte *b) { DO(glVertexAttribI4ubvEXT(a, b)) }
static void t_vertex_attribI4usv_EXT(GLIContext context, GLuint a, const GLushort *b) { DO(glVertexAttribI4usvEXT(a, b)) }
static void t_vertex_attribI_pointer_EXT(GLIContext context, GLuint a, GLint b, GLenum c, GLsizei d, const GLvoid *e) { DO(glVertexAttribIPointerEXT(a, b, c, d, e)) }
static void t_get_vertex_attribIiv_EXT(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetVertexAttribIivEXT(a, b, c)) }
static void t_get_vertex_attribIuiv_EXT(GLIContext context, GLuint a, GLenum b, GLuint *c) { DO(glGetVertexAttribIuivEXT(a, b, c)) }
static void t_uniform1ui_EXT(GLIContext context, GLint a, GLuint b) { DO(glUniform1uiEXT(a, b)) }
static void t_uniform2ui_EXT(GLIContext context, GLint a, GLuint b, GLuint c) { DO(glUniform2uiEXT(a, b, c)) }
static void t_uniform3ui_EXT(GLIContext context, GLint a, GLuint b, GLuint c, GLuint d) { DO(glUniform3uiEXT(a, b, c, d)) }
static void t_uniform4ui_EXT(GLIContext context, GLint a, GLuint b, GLuint c, GLuint d, GLuint e) { DO(glUniform4uiEXT(a, b, c, d, e)) }
static void t_uniform1uiv_EXT(GLIContext context, GLint a, GLsizei b, const GLuint *c) { DO(glUniform1uivEXT(a, b, c)) }
static void t_uniform2uiv_EXT(GLIContext context, GLint a, GLsizei b, const GLuint *c) { DO(glUniform2uivEXT(a, b, c)) }
static void t_uniform3uiv_EXT(GLIContext context, GLint a, GLsizei b, const GLuint *c) { DO(glUniform3uivEXT(a, b, c)) }
static void t_uniform4uiv_EXT(GLIContext context, GLint a, GLsizei b, const GLuint *c) { DO(glUniform4uivEXT(a, b, c)) }
static void t_get_uniformuiv_EXT(GLIContext context, GLuint a, GLint b, GLuint *c) { DO(glGetUniformuivEXT(a, b, c)) }
static void t_bind_frag_data_location_EXT(GLIContext context, GLuint a, GLuint b, const GLchar *c) { DO(glBindFragDataLocationEXT(a, b, c)) }
static GLint t_get_frag_data_location_EXT(GLIContext context, GLuint a, const GLchar *b) { GIVE(glGetFragDataLocationEXT(a, b)) }
static void t_color_mask_indexed_EXT(GLIContext context, GLuint a, GLboolean b, GLboolean c, GLboolean d, GLboolean e) { DO(glColorMaskIndexedEXT(a, b, c, d, e)) }
static void t_enable_indexed_EXT(GLIContext context, GLenum a, GLuint b) { DO(glEnableIndexedEXT(a, b)) }
static void t_disable_indexed_EXT(GLIContext context, GLenum a, GLuint b) { DO(glDisableIndexedEXT(a, b)) }
static GLboolean t_is_enabled_indexed_EXT(GLIContext context, GLenum a, GLuint b) { GIVE(glIsEnabledIndexedEXT(a, b)) }
static void t_uniform_matrix2x3fv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix2x3fv(a, b, c, d)) }
static void t_uniform_matrix3x2fv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix3x2fv(a, b, c, d)) }
static void t_uniform_matrix2x4fv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix2x4fv(a, b, c, d)) }
static void t_uniform_matrix4x2fv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix4x2fv(a, b, c, d)) }
static void t_uniform_matrix3x4fv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix3x4fv(a, b, c, d)) }
static void t_uniform_matrix4x3fv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLfloat *d) { DO(glUniformMatrix4x3fv(a, b, c, d)) }
static void t_blit_framebuffer_EXT(GLIContext context, GLint a, GLint b, GLint c, GLint d, GLint e, GLint f, GLint g, GLint h, GLbitfield i, GLenum j) { DO(glBlitFramebufferEXT(a, b, c, d, e, f, g, h, i, j)) }
static void t_renderbuffer_storage_multisample_EXT(GLIContext context, GLenum a, GLsizei b, GLenum c, GLsizei d, GLsizei e) { DO(glRenderbufferStorageMultisampleEXT(a, b, c, d, e)) }
static void t_begin_conditional_render_NV(GLIContext context, GLuint a, GLenum b) { DO(glBeginConditionalRenderNV(a, b)) }
static void t_end_conditional_render_NV(GLIContext context) { DO(glEndConditionalRenderNV()) }
static void t_get_attached_shaders(GLIContext context, GLuint a, GLsizei b, GLsizei *c, GLuint *d) { DO(glGetAttachedShaders(a, b, c, d)) }
static void t_provoking_vertex_EXT(GLIContext context, GLenum a) { DO(glProvokingVertexEXT(a)) }
static void t_vertex_attrib_divisor(GLIContext context, GLuint a, GLuint b) { DO(glVertexAttribDivisor(a, b)) }
static void t_draw_arrays_instanced(GLIContext context, GLenum a, GLint b, GLsizei c, GLsizei d) { DO(glDrawArraysInstanced(a, b, c, d)) }
static void t_draw_elements_instanced(GLIContext context, GLenum a, GLsizei b, GLenum c, const GLvoid *d, GLsizei e) { DO(glDrawElementsInstanced(a, b, c, d, e)) }
static void t_draw_elements_base_vertex(GLIContext context, GLenum a, GLsizei b, GLenum c, const GLvoid *d, GLint e) { DO(glDrawElementsBaseVertex(a, b, c, d, e)) }
static void t_draw_range_elements_base_vertex(GLIContext context, GLenum a, GLuint b, GLuint c, GLsizei d, GLenum e, const GLvoid *f, GLint g) { DO(glDrawRangeElementsBaseVertex(a, b, c, d, e, f, g)) }
static void t_draw_elements_instanced_base_vertex(GLIContext context, GLenum a, GLsizei b, GLenum c, const GLvoid *d, GLsizei e, GLint f) { DO(glDrawElementsInstancedBaseVertex(a, b, c, d, e, f)) }
static void t_multi_draw_elements_base_vertex(GLIContext context, GLenum a, const GLsizei *b, GLenum c, const GLvoid *const *d, GLsizei e, const GLint *f) { DO(glMultiDrawElementsBaseVertex(a, b, c, d, e, f)) }
static void t_bind_vertex_array_ARB(GLIContext context, GLuint a) { DO(glBindVertexArray(a)) }
static void t_delete_vertex_arrays_ARB(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteVertexArrays(a, b)) }
static void t_gen_vertex_arrays_ARB(GLIContext context, GLsizei a, GLuint *b) { DO(glGenVertexArrays(a, b)) }
static GLboolean t_is_vertex_array_ARB(GLIContext context, GLuint a) { GIVE(glIsVertexArray(a)) }
static void t_point_size_pointer(GLIContext context, GLenum a, GLsizei b, const GLvoid *c) { DO(glPointSizePointerAPPLE(a, b, c)) }
static void t_vertex_point_sizef_APPLE(GLIContext context, GLfloat a) { DO(glVertexPointSizefAPPLE(a)) }
static void t_clear_bufferiv(GLIContext context, GLenum a, GLint b, const GLint *c) { DO(glClearBufferiv(a, b, c)) }
static void t_clear_bufferuiv(GLIContext context, GLenum a, GLint b, const GLuint *c) { DO(glClearBufferuiv(a, b, c)) }
static void t_clear_bufferfv(GLIContext context, GLenum a, GLint b, const GLfloat *c) { DO(glClearBufferfv(a, b, c)) }
static void t_clear_bufferfi(GLIContext context, GLenum a, GLint b, GLfloat c, GLint d) { DO(glClearBufferfi(a, b, c, d)) }
static const GLubyte *t_get_stringi(GLIContext context, GLenum a, GLuint b) { GIVE(glGetStringi(a, b)) }
static GLsync t_fence_sync(GLIContext context, GLenum a, GLbitfield b) { GIVE(glFenceSync(a, b)) }
static GLboolean t_is_sync(GLIContext context, GLsync a) { GIVE(glIsSync(a)) }
static void t_delete_sync(GLIContext context, GLsync a) { DO(glDeleteSync(a)) }
static GLenum t_client_wait_sync(GLIContext context, GLsync a, GLbitfield b, GLuint64 c) { GIVE(glClientWaitSync(a, b, c)) }
static void t_wait_sync(GLIContext context, GLsync a, GLbitfield b, GLuint64 c) { DO(glWaitSync(a, b, c)) }
static void t_get_synciv(GLIContext context, GLsync a, GLenum b, GLsizei c, GLsizei *d, GLint *e) { DO(glGetSynciv(a, b, c, d, e)) }
static void t_tex_image2D_multisample(GLIContext context, GLenum a, GLsizei b, GLint c, GLsizei d, GLsizei e, GLboolean f) { DO(glTexImage2DMultisample(a, b, c, d, e, f)) }
static void t_tex_image3D_multisample(GLIContext context, GLenum a, GLsizei b, GLint c, GLsizei d, GLsizei e, GLsizei f, GLboolean g) { DO(glTexImage3DMultisample(a, b, c, d, e, f, g)) }
static void t_get_multisamplefv(GLIContext context, GLenum a, GLuint b, GLfloat *c) { DO(glGetMultisamplefv(a, b, c)) }
static void t_sample_maski(GLIContext context, GLuint a, GLbitfield b) { DO(glSampleMaski(a, b)) }
static void t_tex_buffer(GLIContext context, GLenum a, GLenum b, GLuint c) { DO(glTexBuffer(a, b, c)) }
static void t_copy_buffer_sub_data(GLIContext context, GLenum a, GLenum b, GLintptr c, GLintptr d, GLsizeiptr e) { DO(glCopyBufferSubData(a, b, c, d, e)) }
static void t_primitive_restart_index(GLIContext context, GLuint a) { DO(glPrimitiveRestartIndex(a)) }
static void t_get_query_objecti64v(GLIContext context, GLuint a, GLenum b, GLint64EXT *c) { DO(glGetQueryObjecti64v(a, b, c)) }
static void t_get_query_objectui64v(GLIContext context, GLuint a, GLenum b, GLuint64EXT *c) { DO(glGetQueryObjectui64v(a, b, c)) }
static GLvoid *t_map_buffer_range(GLIContext context, GLenum a, GLintptr b, GLsizeiptr c, GLenum d) { GIVE(glMapBufferRange(a, b, c, d)) }
static void t_flush_mapped_buffer_range(GLIContext context, GLenum a, GLintptr b, GLsizeiptr c) { DO(glFlushMappedBufferRange(a, b, c)) }
static void t_query_counter(GLIContext context, GLuint a, GLenum b) { DO(glQueryCounter(a, b)) }
static void t_get_integer64i_v(GLIContext context, GLenum a, GLuint b, GLint64 *c) { DO(glGetInteger64i_v(a, b, c)) }
static void t_get_buffer_parameteri64v(GLIContext context, GLenum a, GLenum b, GLint64 *c) { DO(glGetBufferParameteri64v(a, b, c)) }
static void t_gen_samplers(GLIContext context, GLsizei a, GLuint *b) { DO(glGenSamplers(a, b)) }
static void t_delete_samplers(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteSamplers(a, b)) }
static GLboolean t_is_sampler(GLIContext context, GLuint a) { GIVE(glIsSampler(a)) }
static void t_bind_sampler(GLIContext context, GLuint a, GLuint b) { DO(glBindSampler(a, b)) }
static void t_sampler_parameteri(GLIContext context, GLuint a, GLenum b, GLint c) { DO(glSamplerParameteri(a, b, c)) }
static void t_sampler_parameteriv(GLIContext context, GLuint a, GLenum b, const GLint *c) { DO(glSamplerParameteriv(a, b, c)) }
static void t_sampler_parameterf(GLIContext context, GLuint a, GLenum b, GLfloat c) { DO(glSamplerParameterf(a, b, c)) }
static void t_sampler_parameterfv(GLIContext context, GLuint a, GLenum b, const GLfloat *c) { DO(glSamplerParameterfv(a, b, c)) }
static void t_sampler_parameterIiv(GLIContext context, GLuint a, GLenum b, const GLint *c) { DO(glSamplerParameterIiv(a, b, c)) }
static void t_sampler_parameterIuiv(GLIContext context, GLuint a, GLenum b, const GLuint *c) { DO(glSamplerParameterIuiv(a, b, c)) }
static void t_get_sampler_parameteriv(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetSamplerParameteriv(a, b, c)) }
static void t_get_sampler_parameterfv(GLIContext context, GLuint a, GLenum b, GLfloat *c) { DO(glGetSamplerParameterfv(a, b, c)) }
static void t_get_sampler_parameterIiv(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetSamplerParameterIiv(a, b, c)) }
static void t_get_sampler_parameterIuiv(GLIContext context, GLuint a, GLenum b, GLuint *c) { DO(glGetSamplerParameterIuiv(a, b, c)) }
static void t_label_object_EXT(GLIContext context, GLenum a, GLuint b, GLsizei c, const GLchar *d) { DO(glLabelObjectEXT(a, b, c, d)) }
static void t_get_object_label_EXT(GLIContext context, GLenum a, GLuint b, GLsizei c, GLsizei *d, GLchar *e) { DO(glGetObjectLabelEXT(a, b, c, d, e)) }
static void t_insert_event_marker_EXT(GLIContext context, GLsizei a, const GLchar *b) { DO(glInsertEventMarkerEXT(a, b)) }
static void t_push_group_marker_EXT(GLIContext context, GLsizei a, const GLchar *b) { DO(glPushGroupMarkerEXT(a, b)) }
static void t_pop_group_marker_EXT(GLIContext context) { DO(glPopGroupMarkerEXT()) }
static void t_use_program_stages(GLIContext context, GLuint a, GLbitfield b, GLuint c) { DO(glUseProgramStages(a, b, c)) }
static void t_active_shader_program(GLIContext context, GLuint a, GLuint b) { DO(glActiveShaderProgram(a, b)) }
static GLuint t_create_shader_programv(GLIContext context, GLenum a, GLsizei b, const GLchar *const *c) { GIVE(glCreateShaderProgramv(a, b, c)) }
static void t_bind_program_pipeline(GLIContext context, GLuint a) { DO(glBindProgramPipeline(a)) }
static void t_delete_program_pipelines(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteProgramPipelines(a, b)) }
static void t_gen_program_pipelines(GLIContext context, GLsizei a, GLuint *b) { DO(glGenProgramPipelines(a, b)) }
static GLboolean t_is_program_pipeline(GLIContext context, GLuint a) { GIVE(glIsProgramPipeline(a)) }
static void t_get_program_pipelineiv(GLIContext context, GLuint a, GLenum b, GLint *c) { DO(glGetProgramPipelineiv(a, b, c)) }
static void t_validate_program_pipeline(GLIContext context, GLuint a) { DO(glValidateProgramPipeline(a)) }
static void t_get_program_pipeline_info_log(GLIContext context, GLuint a, GLsizei b, GLsizei *c, GLchar *d) { DO(glGetProgramPipelineInfoLog(a, b, c, d)) }
static void t_program_uniform1i(GLIContext context, GLuint a, GLint b, GLint c) { DO(glProgramUniform1i(a, b, c)) }
static void t_program_uniform2i(GLIContext context, GLuint a, GLint b, GLint c, GLint d) { DO(glProgramUniform2i(a, b, c, d)) }
static void t_program_uniform3i(GLIContext context, GLuint a, GLint b, GLint c, GLint d, GLint e) { DO(glProgramUniform3i(a, b, c, d, e)) }
static void t_program_uniform4i(GLIContext context, GLuint a, GLint b, GLint c, GLint d, GLint e, GLint f) { DO(glProgramUniform4i(a, b, c, d, e, f)) }
static void t_program_uniform1f(GLIContext context, GLuint a, GLint b, GLfloat c) { DO(glProgramUniform1f(a, b, c)) }
static void t_program_uniform2f(GLIContext context, GLuint a, GLint b, GLfloat c, GLfloat d) { DO(glProgramUniform2f(a, b, c, d)) }
static void t_program_uniform3f(GLIContext context, GLuint a, GLint b, GLfloat c, GLfloat d, GLfloat e) { DO(glProgramUniform3f(a, b, c, d, e)) }
static void t_program_uniform4f(GLIContext context, GLuint a, GLint b, GLfloat c, GLfloat d, GLfloat e, GLfloat f) { DO(glProgramUniform4f(a, b, c, d, e, f)) }
static void t_program_uniform1iv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLint *d) { DO(glProgramUniform1iv(a, b, c, d)) }
static void t_program_uniform2iv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLint *d) { DO(glProgramUniform2iv(a, b, c, d)) }
static void t_program_uniform3iv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLint *d) { DO(glProgramUniform3iv(a, b, c, d)) }
static void t_program_uniform4iv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLint *d) { DO(glProgramUniform4iv(a, b, c, d)) }
static void t_program_uniform1fv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLfloat *d) { DO(glProgramUniform1fv(a, b, c, d)) }
static void t_program_uniform2fv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLfloat *d) { DO(glProgramUniform2fv(a, b, c, d)) }
static void t_program_uniform3fv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLfloat *d) { DO(glProgramUniform3fv(a, b, c, d)) }
static void t_program_uniform4fv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLfloat *d) { DO(glProgramUniform4fv(a, b, c, d)) }
static void t_program_uniform_matrix2fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix2fv(a, b, c, d, e)) }
static void t_program_uniform_matrix3fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix3fv(a, b, c, d, e)) }
static void t_program_uniform_matrix4fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix4fv(a, b, c, d, e)) }
static void t_program_uniform1ui(GLIContext context, GLuint a, GLint b, GLuint c) { DO(glProgramUniform1ui(a, b, c)) }
static void t_program_uniform2ui(GLIContext context, GLuint a, GLint b, GLuint c, GLuint d) { DO(glProgramUniform2ui(a, b, c, d)) }
static void t_program_uniform3ui(GLIContext context, GLuint a, GLint b, GLuint c, GLuint d, GLuint e) { DO(glProgramUniform3ui(a, b, c, d, e)) }
static void t_program_uniform4ui(GLIContext context, GLuint a, GLint b, GLuint c, GLuint d, GLuint e, GLuint f) { DO(glProgramUniform4ui(a, b, c, d, e, f)) }
static void t_program_uniform1uiv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLuint *d) { DO(glProgramUniform1uiv(a, b, c, d)) }
static void t_program_uniform2uiv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLuint *d) { DO(glProgramUniform2uiv(a, b, c, d)) }
static void t_program_uniform3uiv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLuint *d) { DO(glProgramUniform3uiv(a, b, c, d)) }
static void t_program_uniform4uiv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLuint *d) { DO(glProgramUniform4uiv(a, b, c, d)) }
static void t_program_uniform_matrix2x3fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix2x3fv(a, b, c, d, e)) }
static void t_program_uniform_matrix3x2fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix3x2fv(a, b, c, d, e)) }
static void t_program_uniform_matrix2x4fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix2x4fv(a, b, c, d, e)) }
static void t_program_uniform_matrix4x2fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix4x2fv(a, b, c, d, e)) }
static void t_program_uniform_matrix3x4fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix3x4fv(a, b, c, d, e)) }
static void t_program_uniform_matrix4x3fv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLfloat *e) { DO(glProgramUniformMatrix4x3fv(a, b, c, d, e)) }
static void t_bind_frag_data_location_indexed(GLIContext context, GLuint a, GLuint b, GLuint c, const GLchar *d) { DO(glBindFragDataLocationIndexed(a, b, c, d)) }
static GLint t_get_frag_data_index(GLIContext context, GLuint a, const GLchar *b) { GIVE(glGetFragDataIndex(a, b)) }
static void t_blend_func_i(GLIContext context, GLuint a, GLenum b, GLenum c) { DO(glBlendFunci(a, b, c)) }
static void t_blend_func_separate_i(GLIContext context, GLuint a, GLenum b, GLenum c, GLenum d, GLenum e) { DO(glBlendFuncSeparatei(a, b, c, d, e)) }
static void t_blend_equation_i(GLIContext context, GLuint a, GLenum b) { DO(glBlendEquationi(a, b)) }
static void t_blend_equation_separate_i(GLIContext context, GLuint a, GLenum b, GLenum c) { DO(glBlendEquationSeparatei(a, b, c)) }
static void t_named_string_ARB(GLIContext context, GLenum a, GLint b, const GLchar *c, GLint d, const GLchar *e) { DO(glNamedStringARB(a, b, c, d, e)) }
static void t_delete_named_string_ARB(GLIContext context, GLint a, const GLchar *b) { DO(glDeleteNamedStringARB(a, b)) }
static void t_compile_shader_include_ARB(GLIContext context, GLuint a, GLsizei b, const GLchar *const *c, const GLint *d) { DO(glCompileShaderIncludeARB(a, b, c, d)) }
static GLboolean t_is_named_string_ARB(GLIContext context, GLint a, const GLchar *b) { GIVE(glIsNamedStringARB(a, b)) }
static void t_get_named_string_ARB(GLIContext context, GLint a, const GLchar *b, GLsizei c, GLint *d, GLchar *e) { DO(glGetNamedStringARB(a, b, c, d, e)) }
static void t_get_named_string_iv_ARB(GLIContext context, GLint a, const GLchar *b, GLenum c, GLint *d) { DO(glGetNamedStringivARB(a, b, c, d)) }
static void t_release_shader_compiler(GLIContext context) { DO(glReleaseShaderCompiler()) }
static void t_shader_binary(GLIContext context, GLint a, GLuint *b, GLenum c, const GLvoid *d, GLint e) { DO(glShaderBinary(a, b, c, d, e)) }
static void t_get_shader_precision_format(GLIContext context, GLenum a, GLenum b, GLint *c, GLint *d) { DO(glGetShaderPrecisionFormat(a, b, c, d)) }
static void t_depth_rangef(GLIContext context, GLclampf a, GLclampf b) { DO(glDepthRangef(a, b)) }
static void t_clear_depthf(GLIContext context, GLclampf a) { DO(glClearDepthf(a)) }
static void t_vertex_attribP1ui(GLIContext context, GLuint a, GLenum b, GLboolean c, GLuint d) { DO(glVertexAttribP1ui(a, b, c, d)) }
static void t_vertex_attribP2ui(GLIContext context, GLuint a, GLenum b, GLboolean c, GLuint d) { DO(glVertexAttribP2ui(a, b, c, d)) }
static void t_vertex_attribP3ui(GLIContext context, GLuint a, GLenum b, GLboolean c, GLuint d) { DO(glVertexAttribP3ui(a, b, c, d)) }
static void t_vertex_attribP4ui(GLIContext context, GLuint a, GLenum b, GLboolean c, GLuint d) { DO(glVertexAttribP4ui(a, b, c, d)) }
static void t_vertex_attribP1uiv(GLIContext context, GLuint a, GLenum b, GLboolean c, const GLuint *d) { DO(glVertexAttribP1uiv(a, b, c, d)) }
static void t_vertex_attribP2uiv(GLIContext context, GLuint a, GLenum b, GLboolean c, const GLuint *d) { DO(glVertexAttribP2uiv(a, b, c, d)) }
static void t_vertex_attribP3uiv(GLIContext context, GLuint a, GLenum b, GLboolean c, const GLuint *d) { DO(glVertexAttribP3uiv(a, b, c, d)) }
static void t_vertex_attribP4uiv(GLIContext context, GLuint a, GLenum b, GLboolean c, const GLuint *d) { DO(glVertexAttribP4uiv(a, b, c, d)) }
static void t_get_program_binary(GLIContext context, GLuint a, GLsizei b, GLsizei *c, GLenum *d, GLvoid *e) { DO(glGetProgramBinary(a, b, c, d, e)) }
static void t_program_binary(GLIContext context, GLuint a, GLenum b, const GLvoid *c, GLsizei d) { DO(glProgramBinary(a, b, c, d)) }
static void t_min_sample_shading(GLIContext context, GLclampf a) { DO(glMinSampleShading(a)) }
static void t_viewport_arrayv(GLIContext context, GLuint a, GLsizei b, const GLfloat *c) { DO(glViewportArrayv(a, b, c)) }
static void t_viewport_indexedf(GLIContext context, GLuint a, GLfloat b, GLfloat c, GLfloat d, GLfloat e) { DO(glViewportIndexedf(a, b, c, d, e)) }
static void t_viewport_indexedfv(GLIContext context, GLuint a, const GLfloat *b) { DO(glViewportIndexedfv(a, b)) }
static void t_scissor_arrayv(GLIContext context, GLuint a, GLsizei b, const GLint *c) { DO(glScissorArrayv(a, b, c)) }
static void t_scissor_indexed(GLIContext context, GLuint a, GLint b, GLint c, GLsizei d, GLsizei e) { DO(glScissorIndexed(a, b, c, d, e)) }
static void t_scissor_indexedv(GLIContext context, GLuint a, const GLint *b) { DO(glScissorIndexedv(a, b)) }
static void t_depth_range_arrayv(GLIContext context, GLuint a, GLsizei b, const GLclampd *c) { DO(glDepthRangeArrayv(a, b, c)) }
static void t_depth_range_indexed(GLIContext context, GLuint a, GLclampd b, GLclampd c) { DO(glDepthRangeIndexed(a, b, c)) }
static void t_get_floati_v(GLIContext context, GLenum a, GLuint b, GLfloat *c) { DO(glGetFloati_v(a, b, c)) }
static void t_get_doublei_v(GLIContext context, GLenum a, GLuint b, GLdouble *c) { DO(glGetDoublei_v(a, b, c)) }
static void t_draw_arrays_indirect(GLIContext context, GLenum a, const GLvoid *b) { DO(glDrawArraysIndirect(a, b)) }
static void t_draw_elements_indirect(GLIContext context, GLenum a, GLenum b, const GLvoid *c) { DO(glDrawElementsIndirect(a, b, c)) }
static void t_patch_parameteri(GLIContext context, GLenum a, GLint b) { DO(glPatchParameteri(a, b)) }
static void t_patch_parameterfv(GLIContext context, GLenum a, const GLfloat *b) { DO(glPatchParameterfv(a, b)) }
static void t_bind_transform_feedback(GLIContext context, GLenum a, GLuint b) { DO(glBindTransformFeedback(a, b)) }
static void t_gen_transform_feedbacks(GLIContext context, GLsizei a, GLuint *b) { DO(glGenTransformFeedbacks(a, b)) }
static void t_delete_transform_feedbacks(GLIContext context, GLsizei a, const GLuint *b) { DO(glDeleteTransformFeedbacks(a, b)) }
static void t_pause_transform_feedback(GLIContext context) { DO(glPauseTransformFeedback()) }
static void t_resume_transform_feedback(GLIContext context) { DO(glResumeTransformFeedback()) }
static GLboolean t_is_transform_feedback(GLIContext context, GLuint a) { GIVE(glIsTransformFeedback(a)) }
static void t_draw_transform_feedback(GLIContext context, GLenum a, GLuint b) { DO(glDrawTransformFeedback(a, b)) }
static void t_begin_query_indexed(GLIContext context, GLenum a, GLuint b, GLuint c) { DO(glBeginQueryIndexed(a, b, c)) }
static void t_end_query_indexed(GLIContext context, GLenum a, GLuint b) { DO(glEndQueryIndexed(a, b)) }
static void t_get_query_indexediv(GLIContext context, GLenum a, GLuint b, GLenum c, GLint *d) { DO(glGetQueryIndexediv(a, b, c, d)) }
static void t_draw_transform_feedback_stream(GLIContext context, GLenum a, GLuint b, GLuint c) { DO(glDrawTransformFeedbackStream(a, b, c)) }
static void t_program_uniform1d(GLIContext context, GLuint a, GLint b, GLdouble c) { DO(glProgramUniform1d(a, b, c)) }
static void t_program_uniform2d(GLIContext context, GLuint a, GLint b, GLdouble c, GLdouble d) { DO(glProgramUniform2d(a, b, c, d)) }
static void t_program_uniform3d(GLIContext context, GLuint a, GLint b, GLdouble c, GLdouble d, GLdouble e) { DO(glProgramUniform3d(a, b, c, d, e)) }
static void t_program_uniform4d(GLIContext context, GLuint a, GLint b, GLdouble c, GLdouble d, GLdouble e, GLdouble f) { DO(glProgramUniform4d(a, b, c, d, e, f)) }
static void t_program_uniform1dv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLdouble *d) { DO(glProgramUniform1dv(a, b, c, d)) }
static void t_program_uniform2dv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLdouble *d) { DO(glProgramUniform2dv(a, b, c, d)) }
static void t_program_uniform3dv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLdouble *d) { DO(glProgramUniform3dv(a, b, c, d)) }
static void t_program_uniform4dv(GLIContext context, GLuint a, GLint b, GLsizei c, const GLdouble *d) { DO(glProgramUniform4dv(a, b, c, d)) }
static void t_program_uniform_matrix2dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix2dv(a, b, c, d, e)) }
static void t_program_uniform_matrix3dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix3dv(a, b, c, d, e)) }
static void t_program_uniform_matrix4dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix4dv(a, b, c, d, e)) }
static void t_program_uniform_matrix2x3dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix2x3dv(a, b, c, d, e)) }
static void t_program_uniform_matrix3x2dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix3x2dv(a, b, c, d, e)) }
static void t_program_uniform_matrix2x4dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix2x4dv(a, b, c, d, e)) }
static void t_program_uniform_matrix4x2dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix4x2dv(a, b, c, d, e)) }
static void t_program_uniform_matrix3x4dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix3x4dv(a, b, c, d, e)) }
static void t_program_uniform_matrix4x3dv(GLIContext context, GLuint a, GLint b, GLsizei c, GLboolean d, const GLdouble *e) { DO(glProgramUniformMatrix4x3dv(a, b, c, d, e)) }
static void t_uniform1d(GLIContext context, GLint a, GLdouble b) { DO(glUniform1d(a, b)) }
static void t_uniform2d(GLIContext context, GLint a, GLdouble b, GLdouble c) { DO(glUniform2d(a, b, c)) }
static void t_uniform3d(GLIContext context, GLint a, GLdouble b, GLdouble c, GLdouble d) { DO(glUniform3d(a, b, c, d)) }
static void t_uniform4d(GLIContext context, GLint a, GLdouble b, GLdouble c, GLdouble d, GLdouble e) { DO(glUniform4d(a, b, c, d, e)) }
static void t_uniform1dv(GLIContext context, GLint a, GLsizei b, const GLdouble *c) { DO(glUniform1dv(a, b, c)) }
static void t_uniform2dv(GLIContext context, GLint a, GLsizei b, const GLdouble *c) { DO(glUniform2dv(a, b, c)) }
static void t_uniform3dv(GLIContext context, GLint a, GLsizei b, const GLdouble *c) { DO(glUniform3dv(a, b, c)) }
static void t_uniform4dv(GLIContext context, GLint a, GLsizei b, const GLdouble *c) { DO(glUniform4dv(a, b, c)) }
static void t_uniform_matrix2dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix2dv(a, b, c, d)) }
static void t_uniform_matrix3dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix3dv(a, b, c, d)) }
static void t_uniform_matrix4dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix4dv(a, b, c, d)) }
static void t_uniform_matrix2x3dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix2x3dv(a, b, c, d)) }
static void t_uniform_matrix3x2dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix3x2dv(a, b, c, d)) }
static void t_uniform_matrix2x4dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix2x4dv(a, b, c, d)) }
static void t_uniform_matrix4x2dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix4x2dv(a, b, c, d)) }
static void t_uniform_matrix3x4dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix3x4dv(a, b, c, d)) }
static void t_uniform_matrix4x3dv(GLIContext context, GLint a, GLsizei b, GLboolean c, const GLdouble *d) { DO(glUniformMatrix4x3dv(a, b, c, d)) }
static void t_get_uniformdv(GLIContext context, GLuint a, GLint b, GLdouble *c) { DO(glGetUniformdv(a, b, c)) }
static void t_vertex_attribl1d(GLIContext context, GLuint a, GLdouble b) { DO(glVertexAttribL1d(a, b)) }
static void t_vertex_attribl2d(GLIContext context, GLuint a, GLdouble b, GLdouble c) { DO(glVertexAttribL2d(a, b, c)) }
static void t_vertex_attribl3d(GLIContext context, GLuint a, GLdouble b, GLdouble c, GLdouble d) { DO(glVertexAttribL3d(a, b, c, d)) }
static void t_vertex_attribl4d(GLIContext context, GLuint a, GLdouble b, GLdouble c, GLdouble d, GLdouble e) { DO(glVertexAttribL4d(a, b, c, d, e)) }
static void t_vertex_attribl1dv(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttribL1dv(a, b)) }
static void t_vertex_attribl2dv(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttribL2dv(a, b)) }
static void t_vertex_attribl3dv(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttribL3dv(a, b)) }
static void t_vertex_attribl4dv(GLIContext context, GLuint a, const GLdouble *b) { DO(glVertexAttribL4dv(a, b)) }
static void t_vertex_attrib_lpointer(GLIContext context, GLuint a, GLint b, GLenum c, GLsizei d, const void *e) { DO(glVertexAttribLPointer(a, b, c, d, e)) }
static void t_get_vertex_attrib_ldv(GLIContext context, GLuint a, GLenum b, GLdouble *c) { DO(glGetVertexAttribLdv(a, b, c)) }
static GLint t_get_subroutine_uniform_location(GLIContext context, GLuint a, GLenum b, const GLchar *c) { GIVE(glGetSubroutineUniformLocation(a, b, c)) }
static GLuint t_get_subroutine_index(GLIContext context, GLuint a, GLenum b, const GLchar *c) { GIVE(glGetSubroutineIndex(a, b, c)) }
static void t_get_active_subroutine_uniformiv(GLIContext context, GLuint a, GLenum b, GLuint c, GLenum d, GLint *e) { DO(glGetActiveSubroutineUniformiv(a, b, c, d, e)) }
static void t_get_active_subroutine_uniform_name(GLIContext context, GLuint a, GLenum b, GLuint c, GLsizei d, GLsizei *e, GLchar *f) { DO(glGetActiveSubroutineUniformName(a, b, c, d, e, f)) }
static void t_get_active_subroutine_name(GLIContext context, GLuint a, GLenum b, GLuint c, GLsizei d, GLsizei *e, GLchar *f) { DO(glGetActiveSubroutineName(a, b, c, d, e, f)) }
static void t_uniform_subroutinesuiv(GLIContext context, GLenum a, GLsizei b, const GLuint *c) { DO(glUniformSubroutinesuiv(a, b, c)) }
static void t_get_uniform_subroutineuiv(GLIContext context, GLenum a, GLint b, GLuint *c) { DO(glGetUniformSubroutineuiv(a, b, c)) }
static void t_get_program_stageiv(GLIContext context, GLuint a, GLenum b, GLenum c, GLint *d) { DO(glGetProgramStageiv(a, b, c, d)) }
static void t_get_internal_formativ(GLIContext context, GLenum a, GLenum b, GLenum c, GLsizei d, GLint *e) { DO(glGetInternalformativ(a, b, c, d, e)) }
static void t_tex_storage1D(GLIContext context, GLenum a, GLsizei b, GLenum c, GLsizei d) { DO(glTexStorage1D(a, b, c, d)) }
static void t_tex_storage2D(GLIContext context, GLenum a, GLsizei b, GLenum c, GLsizei d, GLsizei e) { DO(glTexStorage2D(a, b, c, d, e)) }
static void t_tex_storage3D(GLIContext context, GLenum a, GLsizei b, GLenum c, GLsizei d, GLsizei e, GLsizei f) { DO(glTexStorage3D(a, b, c, d, e, f)) }
static void t_texture_barrier_NV(GLIContext context) { DO(glTextureBarrierNV()) }

void GLFillTable(void *place) {
    GLIFunctionDispatch *table = place;
    table->accum = t_accum;
    table->alpha_func = t_alpha_func;
    table->are_textures_resident = t_are_textures_resident;
    table->array_element = t_array_element;
    table->begin = t_begin;
    table->bind_texture = t_bind_texture;
    table->bitmap = t_bitmap;
    table->blend_func = t_blend_func;
    table->call_list = t_call_list;
    table->call_lists = t_call_lists;
    table->clear = t_clear;
    table->clear_accum = t_clear_accum;
    table->clear_color = t_clear_color;
    table->clear_depth = t_clear_depth;
    table->clear_index = t_clear_index;
    table->clear_stencil = t_clear_stencil;
    table->clip_plane = t_clip_plane;
    table->color3b = t_color3b;
    table->color3bv = t_color3bv;
    table->color3d = t_color3d;
    table->color3dv = t_color3dv;
    table->color3f = t_color3f;
    table->color3fv = t_color3fv;
    table->color3i = t_color3i;
    table->color3iv = t_color3iv;
    table->color3s = t_color3s;
    table->color3sv = t_color3sv;
    table->color3ub = t_color3ub;
    table->color3ubv = t_color3ubv;
    table->color3ui = t_color3ui;
    table->color3uiv = t_color3uiv;
    table->color3us = t_color3us;
    table->color3usv = t_color3usv;
    table->color4b = t_color4b;
    table->color4bv = t_color4bv;
    table->color4d = t_color4d;
    table->color4dv = t_color4dv;
    table->color4f = t_color4f;
    table->color4fv = t_color4fv;
    table->color4i = t_color4i;
    table->color4iv = t_color4iv;
    table->color4s = t_color4s;
    table->color4sv = t_color4sv;
    table->color4ub = t_color4ub;
    table->color4ubv = t_color4ubv;
    table->color4ui = t_color4ui;
    table->color4uiv = t_color4uiv;
    table->color4us = t_color4us;
    table->color4usv = t_color4usv;
    table->color_mask = t_color_mask;
    table->color_material = t_color_material;
    table->color_pointer = t_color_pointer;
    table->copy_pixels = t_copy_pixels;
    table->copy_tex_image1D = t_copy_tex_image1D;
    table->copy_tex_image2D = t_copy_tex_image2D;
    table->copy_tex_sub_image1D = t_copy_tex_sub_image1D;
    table->copy_tex_sub_image2D = t_copy_tex_sub_image2D;
    table->cull_face = t_cull_face;
    table->delete_lists = t_delete_lists;
    table->delete_textures = t_delete_textures;
    table->depth_func = t_depth_func;
    table->depth_mask = t_depth_mask;
    table->depth_range = t_depth_range;
    table->disable = t_disable;
    table->disable_client_state = t_disable_client_state;
    table->draw_arrays = t_draw_arrays;
    table->draw_buffer = t_draw_buffer;
    table->draw_elements = t_draw_elements;
    table->draw_pixels = t_draw_pixels;
    table->edge_flag = t_edge_flag;
    table->edge_flag_pointer = t_edge_flag_pointer;
    table->edge_flagv = t_edge_flagv;
    table->enable = t_enable;
    table->enable_client_state = t_enable_client_state;
    table->end = t_end;
    table->end_list = t_end_list;
    table->eval_coord1d = t_eval_coord1d;
    table->eval_coord1dv = t_eval_coord1dv;
    table->eval_coord1f = t_eval_coord1f;
    table->eval_coord1fv = t_eval_coord1fv;
    table->eval_coord2d = t_eval_coord2d;
    table->eval_coord2dv = t_eval_coord2dv;
    table->eval_coord2f = t_eval_coord2f;
    table->eval_coord2fv = t_eval_coord2fv;
    table->eval_mesh1 = t_eval_mesh1;
    table->eval_mesh2 = t_eval_mesh2;
    table->eval_point1 = t_eval_point1;
    table->eval_point2 = t_eval_point2;
    table->feedback_buffer = t_feedback_buffer;
    table->finish = t_finish;
    table->flush = t_flush;
    table->fogf = t_fogf;
    table->fogfv = t_fogfv;
    table->fogi = t_fogi;
    table->fogiv = t_fogiv;
    table->front_face = t_front_face;
    table->frustum = t_frustum;
    table->gen_lists = t_gen_lists;
    table->gen_textures = t_gen_textures;
    table->get_booleanv = t_get_booleanv;
    table->get_clip_plane = t_get_clip_plane;
    table->get_doublev = t_get_doublev;
    table->get_error = t_get_error;
    table->get_floatv = t_get_floatv;
    table->get_integerv = t_get_integerv;
    table->get_lightfv = t_get_lightfv;
    table->get_lightiv = t_get_lightiv;
    table->get_mapdv = t_get_mapdv;
    table->get_mapfv = t_get_mapfv;
    table->get_mapiv = t_get_mapiv;
    table->get_materialfv = t_get_materialfv;
    table->get_materialiv = t_get_materialiv;
    table->get_pixel_mapfv = t_get_pixel_mapfv;
    table->get_pixel_mapuiv = t_get_pixel_mapuiv;
    table->get_pixel_mapusv = t_get_pixel_mapusv;
    table->get_pointerv = t_get_pointerv;
    table->get_polygon_stipple = t_get_polygon_stipple;
    table->get_string = t_get_string;
    table->get_tex_envfv = t_get_tex_envfv;
    table->get_tex_enviv = t_get_tex_enviv;
    table->get_tex_gendv = t_get_tex_gendv;
    table->get_tex_genfv = t_get_tex_genfv;
    table->get_tex_geniv = t_get_tex_geniv;
    table->get_tex_image = t_get_tex_image;
    table->get_tex_level_parameterfv = t_get_tex_level_parameterfv;
    table->get_tex_level_parameteriv = t_get_tex_level_parameteriv;
    table->get_tex_parameterfv = t_get_tex_parameterfv;
    table->get_tex_parameteriv = t_get_tex_parameteriv;
    table->hint = t_hint;
    table->index_mask = t_index_mask;
    table->index_pointer = t_index_pointer;
    table->indexd = t_indexd;
    table->indexdv = t_indexdv;
    table->indexf = t_indexf;
    table->indexfv = t_indexfv;
    table->indexi = t_indexi;
    table->indexiv = t_indexiv;
    table->indexs = t_indexs;
    table->indexsv = t_indexsv;
    table->indexub = t_indexub;
    table->indexubv = t_indexubv;
    table->init_names = t_init_names;
    table->interleaved_arrays = t_interleaved_arrays;
    table->is_enabled = t_is_enabled;
    table->is_list = t_is_list;
    table->is_texture = t_is_texture;
    table->light_modelf = t_light_modelf;
    table->light_modelfv = t_light_modelfv;
    table->light_modeli = t_light_modeli;
    table->light_modeliv = t_light_modeliv;
    table->lightf = t_lightf;
    table->lightfv = t_lightfv;
    table->lighti = t_lighti;
    table->lightiv = t_lightiv;
    table->line_stipple = t_line_stipple;
    table->line_width = t_line_width;
    table->list_base = t_list_base;
    table->load_identity = t_load_identity;
    table->load_matrixd = t_load_matrixd;
    table->load_matrixf = t_load_matrixf;
    table->load_name = t_load_name;
    table->logic_op = t_logic_op;
    table->map1d = t_map1d;
    table->map1f = t_map1f;
    table->map2d = t_map2d;
    table->map2f = t_map2f;
    table->map_grid1d = t_map_grid1d;
    table->map_grid1f = t_map_grid1f;
    table->map_grid2d = t_map_grid2d;
    table->map_grid2f = t_map_grid2f;
    table->materialf = t_materialf;
    table->materialfv = t_materialfv;
    table->materiali = t_materiali;
    table->materialiv = t_materialiv;
    table->matrix_mode = t_matrix_mode;
    table->mult_matrixd = t_mult_matrixd;
    table->mult_matrixf = t_mult_matrixf;
    table->new_list = t_new_list;
    table->normal3b = t_normal3b;
    table->normal3bv = t_normal3bv;
    table->normal3d = t_normal3d;
    table->normal3dv = t_normal3dv;
    table->normal3f = t_normal3f;
    table->normal3fv = t_normal3fv;
    table->normal3i = t_normal3i;
    table->normal3iv = t_normal3iv;
    table->normal3s = t_normal3s;
    table->normal3sv = t_normal3sv;
    table->normal_pointer = t_normal_pointer;
    table->ortho = t_ortho;
    table->pass_through = t_pass_through;
    table->pixel_mapfv = t_pixel_mapfv;
    table->pixel_mapuiv = t_pixel_mapuiv;
    table->pixel_mapusv = t_pixel_mapusv;
    table->pixel_storef = t_pixel_storef;
    table->pixel_storei = t_pixel_storei;
    table->pixel_transferf = t_pixel_transferf;
    table->pixel_transferi = t_pixel_transferi;
    table->pixel_zoom = t_pixel_zoom;
    table->point_size = t_point_size;
    table->polygon_mode = t_polygon_mode;
    table->polygon_offset = t_polygon_offset;
    table->polygon_stipple = t_polygon_stipple;
    table->pop_attrib = t_pop_attrib;
    table->pop_client_attrib = t_pop_client_attrib;
    table->pop_matrix = t_pop_matrix;
    table->pop_name = t_pop_name;
    table->prioritize_textures = t_prioritize_textures;
    table->push_attrib = t_push_attrib;
    table->push_client_attrib = t_push_client_attrib;
    table->push_matrix = t_push_matrix;
    table->push_name = t_push_name;
    table->raster_pos2d = t_raster_pos2d;
    table->raster_pos2dv = t_raster_pos2dv;
    table->raster_pos2f = t_raster_pos2f;
    table->raster_pos2fv = t_raster_pos2fv;
    table->raster_pos2i = t_raster_pos2i;
    table->raster_pos2iv = t_raster_pos2iv;
    table->raster_pos2s = t_raster_pos2s;
    table->raster_pos2sv = t_raster_pos2sv;
    table->raster_pos3d = t_raster_pos3d;
    table->raster_pos3dv = t_raster_pos3dv;
    table->raster_pos3f = t_raster_pos3f;
    table->raster_pos3fv = t_raster_pos3fv;
    table->raster_pos3i = t_raster_pos3i;
    table->raster_pos3iv = t_raster_pos3iv;
    table->raster_pos3s = t_raster_pos3s;
    table->raster_pos3sv = t_raster_pos3sv;
    table->raster_pos4d = t_raster_pos4d;
    table->raster_pos4dv = t_raster_pos4dv;
    table->raster_pos4f = t_raster_pos4f;
    table->raster_pos4fv = t_raster_pos4fv;
    table->raster_pos4i = t_raster_pos4i;
    table->raster_pos4iv = t_raster_pos4iv;
    table->raster_pos4s = t_raster_pos4s;
    table->raster_pos4sv = t_raster_pos4sv;
    table->read_buffer = t_read_buffer;
    table->read_pixels = t_read_pixels;
    table->rectd = t_rectd;
    table->rectdv = t_rectdv;
    table->rectf = t_rectf;
    table->rectfv = t_rectfv;
    table->recti = t_recti;
    table->rectiv = t_rectiv;
    table->rects = t_rects;
    table->rectsv = t_rectsv;
    table->render_mode = t_render_mode;
    table->rotated = t_rotated;
    table->rotatef = t_rotatef;
    table->scaled = t_scaled;
    table->scalef = t_scalef;
    table->scissor = t_scissor;
    table->select_buffer = t_select_buffer;
    table->shade_model = t_shade_model;
    table->stencil_func = t_stencil_func;
    table->stencil_mask = t_stencil_mask;
    table->stencil_op = t_stencil_op;
    table->tex_coord1d = t_tex_coord1d;
    table->tex_coord1dv = t_tex_coord1dv;
    table->tex_coord1f = t_tex_coord1f;
    table->tex_coord1fv = t_tex_coord1fv;
    table->tex_coord1i = t_tex_coord1i;
    table->tex_coord1iv = t_tex_coord1iv;
    table->tex_coord1s = t_tex_coord1s;
    table->tex_coord1sv = t_tex_coord1sv;
    table->tex_coord2d = t_tex_coord2d;
    table->tex_coord2dv = t_tex_coord2dv;
    table->tex_coord2f = t_tex_coord2f;
    table->tex_coord2fv = t_tex_coord2fv;
    table->tex_coord2i = t_tex_coord2i;
    table->tex_coord2iv = t_tex_coord2iv;
    table->tex_coord2s = t_tex_coord2s;
    table->tex_coord2sv = t_tex_coord2sv;
    table->tex_coord3d = t_tex_coord3d;
    table->tex_coord3dv = t_tex_coord3dv;
    table->tex_coord3f = t_tex_coord3f;
    table->tex_coord3fv = t_tex_coord3fv;
    table->tex_coord3i = t_tex_coord3i;
    table->tex_coord3iv = t_tex_coord3iv;
    table->tex_coord3s = t_tex_coord3s;
    table->tex_coord3sv = t_tex_coord3sv;
    table->tex_coord4d = t_tex_coord4d;
    table->tex_coord4dv = t_tex_coord4dv;
    table->tex_coord4f = t_tex_coord4f;
    table->tex_coord4fv = t_tex_coord4fv;
    table->tex_coord4i = t_tex_coord4i;
    table->tex_coord4iv = t_tex_coord4iv;
    table->tex_coord4s = t_tex_coord4s;
    table->tex_coord4sv = t_tex_coord4sv;
    table->tex_coord_pointer = t_tex_coord_pointer;
    table->tex_envf = t_tex_envf;
    table->tex_envfv = t_tex_envfv;
    table->tex_envi = t_tex_envi;
    table->tex_enviv = t_tex_enviv;
    table->tex_gend = t_tex_gend;
    table->tex_gendv = t_tex_gendv;
    table->tex_genf = t_tex_genf;
    table->tex_genfv = t_tex_genfv;
    table->tex_geni = t_tex_geni;
    table->tex_geniv = t_tex_geniv;
    table->tex_image1D = t_tex_image1D;
    table->tex_image2D = t_tex_image2D;
    table->tex_parameterf = t_tex_parameterf;
    table->tex_parameterfv = t_tex_parameterfv;
    table->tex_parameteri = t_tex_parameteri;
    table->tex_parameteriv = t_tex_parameteriv;
    table->tex_sub_image1D = t_tex_sub_image1D;
    table->tex_sub_image2D = t_tex_sub_image2D;
    table->translated = t_translated;
    table->translatef = t_translatef;
    table->vertex2d = t_vertex2d;
    table->vertex2dv = t_vertex2dv;
    table->vertex2f = t_vertex2f;
    table->vertex2fv = t_vertex2fv;
    table->vertex2i = t_vertex2i;
    table->vertex2iv = t_vertex2iv;
    table->vertex2s = t_vertex2s;
    table->vertex2sv = t_vertex2sv;
    table->vertex3d = t_vertex3d;
    table->vertex3dv = t_vertex3dv;
    table->vertex3f = t_vertex3f;
    table->vertex3fv = t_vertex3fv;
    table->vertex3i = t_vertex3i;
    table->vertex3iv = t_vertex3iv;
    table->vertex3s = t_vertex3s;
    table->vertex3sv = t_vertex3sv;
    table->vertex4d = t_vertex4d;
    table->vertex4dv = t_vertex4dv;
    table->vertex4f = t_vertex4f;
    table->vertex4fv = t_vertex4fv;
    table->vertex4i = t_vertex4i;
    table->vertex4iv = t_vertex4iv;
    table->vertex4s = t_vertex4s;
    table->vertex4sv = t_vertex4sv;
    table->vertex_pointer = t_vertex_pointer;
    table->viewport = t_viewport;
    table->blend_func_separate = t_blend_func_separate;
    table->blend_color = t_blend_color;
    table->blend_equation = t_blend_equation;
    *(void **)&table->lock_arrays_EXT = (void *)Nothing;
    *(void **)&table->unlock_arrays_EXT = (void *)Nothing;
    table->client_active_texture = t_client_active_texture;
    table->active_texture = t_active_texture;
    table->multi_tex_coord1d = t_multi_tex_coord1d;
    table->multi_tex_coord1dv = t_multi_tex_coord1dv;
    table->multi_tex_coord1f = t_multi_tex_coord1f;
    table->multi_tex_coord1fv = t_multi_tex_coord1fv;
    table->multi_tex_coord1i = t_multi_tex_coord1i;
    table->multi_tex_coord1iv = t_multi_tex_coord1iv;
    table->multi_tex_coord1s = t_multi_tex_coord1s;
    table->multi_tex_coord1sv = t_multi_tex_coord1sv;
    table->multi_tex_coord2d = t_multi_tex_coord2d;
    table->multi_tex_coord2dv = t_multi_tex_coord2dv;
    table->multi_tex_coord2f = t_multi_tex_coord2f;
    table->multi_tex_coord2fv = t_multi_tex_coord2fv;
    table->multi_tex_coord2i = t_multi_tex_coord2i;
    table->multi_tex_coord2iv = t_multi_tex_coord2iv;
    table->multi_tex_coord2s = t_multi_tex_coord2s;
    table->multi_tex_coord2sv = t_multi_tex_coord2sv;
    table->multi_tex_coord3d = t_multi_tex_coord3d;
    table->multi_tex_coord3dv = t_multi_tex_coord3dv;
    table->multi_tex_coord3f = t_multi_tex_coord3f;
    table->multi_tex_coord3fv = t_multi_tex_coord3fv;
    table->multi_tex_coord3i = t_multi_tex_coord3i;
    table->multi_tex_coord3iv = t_multi_tex_coord3iv;
    table->multi_tex_coord3s = t_multi_tex_coord3s;
    table->multi_tex_coord3sv = t_multi_tex_coord3sv;
    table->multi_tex_coord4d = t_multi_tex_coord4d;
    table->multi_tex_coord4dv = t_multi_tex_coord4dv;
    table->multi_tex_coord4f = t_multi_tex_coord4f;
    table->multi_tex_coord4fv = t_multi_tex_coord4fv;
    table->multi_tex_coord4i = t_multi_tex_coord4i;
    table->multi_tex_coord4iv = t_multi_tex_coord4iv;
    table->multi_tex_coord4s = t_multi_tex_coord4s;
    table->multi_tex_coord4sv = t_multi_tex_coord4sv;
    table->load_transpose_matrixd = t_load_transpose_matrixd;
    table->load_transpose_matrixf = t_load_transpose_matrixf;
    table->mult_transpose_matrixd = t_mult_transpose_matrixd;
    table->mult_transpose_matrixf = t_mult_transpose_matrixf;
    table->compressed_tex_image3D = t_compressed_tex_image3D;
    table->compressed_tex_image2D = t_compressed_tex_image2D;
    table->compressed_tex_image1D = t_compressed_tex_image1D;
    table->compressed_tex_sub_image3D = t_compressed_tex_sub_image3D;
    table->compressed_tex_sub_image2D = t_compressed_tex_sub_image2D;
    table->compressed_tex_sub_image1D = t_compressed_tex_sub_image1D;
    table->get_compressed_tex_image = t_get_compressed_tex_image;
    table->secondary_color3b = t_secondary_color3b;
    table->secondary_color3bv = t_secondary_color3bv;
    table->secondary_color3d = t_secondary_color3d;
    table->secondary_color3dv = t_secondary_color3dv;
    table->secondary_color3f = t_secondary_color3f;
    table->secondary_color3fv = t_secondary_color3fv;
    table->secondary_color3i = t_secondary_color3i;
    table->secondary_color3iv = t_secondary_color3iv;
    table->secondary_color3s = t_secondary_color3s;
    table->secondary_color3sv = t_secondary_color3sv;
    table->secondary_color3ub = t_secondary_color3ub;
    table->secondary_color3ubv = t_secondary_color3ubv;
    table->secondary_color3ui = t_secondary_color3ui;
    table->secondary_color3uiv = t_secondary_color3uiv;
    table->secondary_color3us = t_secondary_color3us;
    table->secondary_color3usv = t_secondary_color3usv;
    table->secondary_color_pointer = t_secondary_color_pointer;
    table->vertex_array_range_EXT = t_vertex_array_range_EXT;
    table->flush_vertex_array_range_EXT = t_flush_vertex_array_range_EXT;
    table->draw_range_elements = t_draw_range_elements;
    table->color_table = t_color_table;
    table->color_table_parameterfv = t_color_table_parameterfv;
    table->color_table_parameteriv = t_color_table_parameteriv;
    table->copy_color_table = t_copy_color_table;
    table->get_color_table = t_get_color_table;
    table->get_color_table_parameterfv = t_get_color_table_parameterfv;
    table->get_color_table_parameteriv = t_get_color_table_parameteriv;
    table->color_sub_table = t_color_sub_table;
    table->copy_color_sub_table = t_copy_color_sub_table;
    table->convolution_filter1D = t_convolution_filter1D;
    table->convolution_filter2D = t_convolution_filter2D;
    table->convolution_parameterf = t_convolution_parameterf;
    table->convolution_parameterfv = t_convolution_parameterfv;
    table->convolution_parameteri = t_convolution_parameteri;
    table->convolution_parameteriv = t_convolution_parameteriv;
    table->copy_convolution_filter1D = t_copy_convolution_filter1D;
    table->copy_convolution_filter2D = t_copy_convolution_filter2D;
    table->get_convolution_filter = t_get_convolution_filter;
    table->get_convolution_parameterfv = t_get_convolution_parameterfv;
    table->get_convolution_parameteriv = t_get_convolution_parameteriv;
    table->get_separable_filter = t_get_separable_filter;
    table->separable_filter2D = t_separable_filter2D;
    table->get_histogram = t_get_histogram;
    table->get_histogram_parameterfv = t_get_histogram_parameterfv;
    table->get_histogram_parameteriv = t_get_histogram_parameteriv;
    table->get_minmax = t_get_minmax;
    table->get_minmax_parameterfv = t_get_minmax_parameterfv;
    table->get_minmax_parameteriv = t_get_minmax_parameteriv;
    table->histogram = t_histogram;
    table->minmax = t_minmax;
    table->reset_histogram = t_reset_histogram;
    table->reset_minmax = t_reset_minmax;
    table->tex_image3D = t_tex_image3D;
    table->tex_sub_image3D = t_tex_sub_image3D;
    table->copy_tex_sub_image3D = t_copy_tex_sub_image3D;
    table->get_uniform_indices = t_get_uniform_indices;
    table->get_active_uniformsiv = t_get_active_uniformsiv;
    table->get_active_uniform_name = t_get_active_uniform_name;
    table->get_uniform_block_index = t_get_uniform_block_index;
    table->get_active_uniform_blockiv = t_get_active_uniform_blockiv;
    table->get_active_uniform_block_name = t_get_active_uniform_block_name;
    table->uniform_block_binding = t_uniform_block_binding;
    *(void **)&table->get_combiner_input_parameterfv_NV = (void *)Nothing;
    *(void **)&table->get_combiner_input_parameteriv_NV = (void *)Nothing;
    *(void **)&table->get_combiner_output_parameterfv_NV = (void *)Nothing;
    *(void **)&table->get_combiner_output_parameteriv_NV = (void *)Nothing;
    *(void **)&table->get_final_combiner_input_parameterfv_NV = (void *)Nothing;
    *(void **)&table->get_final_combiner_input_parameteriv_NV = (void *)Nothing;
    *(void **)&table->combiner_stage_parameterfv_NV = (void *)Nothing;
    *(void **)&table->get_combiner_stage_parameterfv_NV = (void *)Nothing;
    table->texture_range_APPLE = t_texture_range_APPLE;
    table->get_tex_parameter_pointerv_APPLE = t_get_tex_parameter_pointerv_APPLE;
    table->blend_equation_separate_EXT = t_blend_equation_separate_EXT;
    table->sample_coverage = t_sample_coverage;
    *(void **)&table->sample_pass = (void *)Nothing;
    *(void **)&table->pn_trianglesi_ATI = (void *)Nothing;
    *(void **)&table->pn_trianglesf_ATI = (void *)Nothing;
    table->gen_fences_APPLE = t_gen_fences_APPLE;
    table->delete_fences_APPLE = t_delete_fences_APPLE;
    table->set_fence_APPLE = t_set_fence_APPLE;
    table->is_fence_APPLE = t_is_fence_APPLE;
    table->test_fence_APPLE = t_test_fence_APPLE;
    table->finish_fence_APPLE = t_finish_fence_APPLE;
    table->test_object_APPLE = t_test_object_APPLE;
    table->finish_object_APPLE = t_finish_object_APPLE;
    table->bind_program_ARB = t_bind_program_ARB;
    table->delete_programs_ARB = t_delete_programs_ARB;
    table->gen_programs_ARB = t_gen_programs_ARB;
    table->is_program_ARB = t_is_program_ARB;
    table->vertex_attrib1s_ARB = t_vertex_attrib1s_ARB;
    table->vertex_attrib1f_ARB = t_vertex_attrib1f_ARB;
    table->vertex_attrib1d_ARB = t_vertex_attrib1d_ARB;
    table->vertex_attrib2s_ARB = t_vertex_attrib2s_ARB;
    table->vertex_attrib2f_ARB = t_vertex_attrib2f_ARB;
    table->vertex_attrib2d_ARB = t_vertex_attrib2d_ARB;
    table->vertex_attrib3s_ARB = t_vertex_attrib3s_ARB;
    table->vertex_attrib3f_ARB = t_vertex_attrib3f_ARB;
    table->vertex_attrib3d_ARB = t_vertex_attrib3d_ARB;
    table->vertex_attrib4s_ARB = t_vertex_attrib4s_ARB;
    table->vertex_attrib4f_ARB = t_vertex_attrib4f_ARB;
    table->vertex_attrib4d_ARB = t_vertex_attrib4d_ARB;
    table->vertex_attrib4Nub_ARB = t_vertex_attrib4Nub_ARB;
    table->vertex_attrib1sv_ARB = t_vertex_attrib1sv_ARB;
    table->vertex_attrib1fv_ARB = t_vertex_attrib1fv_ARB;
    table->vertex_attrib1dv_ARB = t_vertex_attrib1dv_ARB;
    table->vertex_attrib2sv_ARB = t_vertex_attrib2sv_ARB;
    table->vertex_attrib2fv_ARB = t_vertex_attrib2fv_ARB;
    table->vertex_attrib2dv_ARB = t_vertex_attrib2dv_ARB;
    table->vertex_attrib3sv_ARB = t_vertex_attrib3sv_ARB;
    table->vertex_attrib3fv_ARB = t_vertex_attrib3fv_ARB;
    table->vertex_attrib3dv_ARB = t_vertex_attrib3dv_ARB;
    table->vertex_attrib4bv_ARB = t_vertex_attrib4bv_ARB;
    table->vertex_attrib4sv_ARB = t_vertex_attrib4sv_ARB;
    table->vertex_attrib4iv_ARB = t_vertex_attrib4iv_ARB;
    table->vertex_attrib4ubv_ARB = t_vertex_attrib4ubv_ARB;
    table->vertex_attrib4usv_ARB = t_vertex_attrib4usv_ARB;
    table->vertex_attrib4uiv_ARB = t_vertex_attrib4uiv_ARB;
    table->vertex_attrib4fv_ARB = t_vertex_attrib4fv_ARB;
    table->vertex_attrib4dv_ARB = t_vertex_attrib4dv_ARB;
    table->vertex_attrib4Nbv_ARB = t_vertex_attrib4Nbv_ARB;
    table->vertex_attrib4Nsv_ARB = t_vertex_attrib4Nsv_ARB;
    table->vertex_attrib4Niv_ARB = t_vertex_attrib4Niv_ARB;
    table->vertex_attrib4Nubv_ARB = t_vertex_attrib4Nubv_ARB;
    table->vertex_attrib4Nusv_ARB = t_vertex_attrib4Nusv_ARB;
    table->vertex_attrib4Nuiv_ARB = t_vertex_attrib4Nuiv_ARB;
    table->vertex_attrib_pointer_ARB = t_vertex_attrib_pointer_ARB;
    table->enable_vertex_attrib_array_ARB = t_enable_vertex_attrib_array_ARB;
    table->disable_vertex_attrib_array_ARB = t_disable_vertex_attrib_array_ARB;
    table->get_vertex_attribdv_ARB = t_get_vertex_attribdv_ARB;
    table->get_vertex_attribfv_ARB = t_get_vertex_attribfv_ARB;
    table->get_vertex_attribiv_ARB = t_get_vertex_attribiv_ARB;
    table->get_vertex_attrib_pointerv_ARB = t_get_vertex_attrib_pointerv_ARB;
    table->program_env_parameter4d_ARB = t_program_env_parameter4d_ARB;
    table->program_env_parameter4dv_ARB = t_program_env_parameter4dv_ARB;
    table->program_env_parameter4f_ARB = t_program_env_parameter4f_ARB;
    table->program_env_parameter4fv_ARB = t_program_env_parameter4fv_ARB;
    table->program_local_parameter4d_ARB = t_program_local_parameter4d_ARB;
    table->program_local_parameter4dv_ARB = t_program_local_parameter4dv_ARB;
    table->program_local_parameter4f_ARB = t_program_local_parameter4f_ARB;
    table->program_local_parameter4fv_ARB = t_program_local_parameter4fv_ARB;
    table->get_program_env_parameterdv_ARB = t_get_program_env_parameterdv_ARB;
    table->get_program_env_parameterfv_ARB = t_get_program_env_parameterfv_ARB;
    table->get_program_local_parameterdv_ARB = t_get_program_local_parameterdv_ARB;
    table->get_program_local_parameterfv_ARB = t_get_program_local_parameterfv_ARB;
    table->program_string_ARB = t_program_string_ARB;
    table->get_program_string_ARB = t_get_program_string_ARB;
    table->get_programiv_ARB = t_get_programiv_ARB;
    table->enable_vertex_attrib_ARB = t_enable_vertex_attrib_ARB;
    table->disable_vertex_attrib_ARB = t_disable_vertex_attrib_ARB;
    table->is_vertex_attrib_enabled_ARB = t_is_vertex_attrib_enabled_ARB;
    table->map_vertex_attrib1d_ARB = t_map_vertex_attrib1d_ARB;
    table->map_vertex_attrib1f_ARB = t_map_vertex_attrib1f_ARB;
    table->map_vertex_attrib2d_ARB = t_map_vertex_attrib2d_ARB;
    table->map_vertex_attrib2f_ARB = t_map_vertex_attrib2f_ARB;
    table->point_parameterf = t_point_parameterf;
    table->point_parameterfv = t_point_parameterfv;
    table->point_parameteri = t_point_parameteri;
    table->point_parameteriv = t_point_parameteriv;
    table->fog_coordf = t_fog_coordf;
    table->fog_coordfv = t_fog_coordfv;
    table->fog_coordd = t_fog_coordd;
    table->fog_coorddv = t_fog_coorddv;
    table->fog_coord_pointer = t_fog_coord_pointer;
    table->vertex_array_parameteri_EXT = t_vertex_array_parameteri_EXT;
    table->bind_vertex_array_EXT = t_bind_vertex_array_EXT;
    table->delete_vertex_arrays_EXT = t_delete_vertex_arrays_EXT;
    table->gen_vertex_arrays_EXT = t_gen_vertex_arrays_EXT;
    table->is_vertex_array_EXT = t_is_vertex_array_EXT;
    table->element_pointer_APPLE = t_element_pointer_APPLE;
    table->draw_element_array_APPLE = t_draw_element_array_APPLE;
    table->draw_range_element_array_APPLE = t_draw_range_element_array_APPLE;
    table->weightbv_ARB = t_weightbv_ARB;
    table->weightsv_ARB = t_weightsv_ARB;
    table->weightiv_ARB = t_weightiv_ARB;
    table->weightfv_ARB = t_weightfv_ARB;
    table->weightdv_ARB = t_weightdv_ARB;
    table->weightubv_ARB = t_weightubv_ARB;
    table->weightusv_ARB = t_weightusv_ARB;
    table->weightuiv_ARB = t_weightuiv_ARB;
    table->weight_pointer_ARB = t_weight_pointer_ARB;
    table->vertex_blend_ARB = t_vertex_blend_ARB;
    table->multi_draw_arrays = t_multi_draw_arrays;
    table->multi_draw_elements = t_multi_draw_elements;
    table->window_pos2d = t_window_pos2d;
    table->window_pos2dv = t_window_pos2dv;
    table->window_pos2f = t_window_pos2f;
    table->window_pos2fv = t_window_pos2fv;
    table->window_pos2i = t_window_pos2i;
    table->window_pos2iv = t_window_pos2iv;
    table->window_pos2s = t_window_pos2s;
    table->window_pos2sv = t_window_pos2sv;
    table->window_pos3d = t_window_pos3d;
    table->window_pos3dv = t_window_pos3dv;
    table->window_pos3f = t_window_pos3f;
    table->window_pos3fv = t_window_pos3fv;
    table->window_pos3i = t_window_pos3i;
    table->window_pos3iv = t_window_pos3iv;
    table->window_pos3s = t_window_pos3s;
    table->window_pos3sv = t_window_pos3sv;
    table->active_stencil_face_EXT = t_active_stencil_face_EXT;
    table->stencil_op_separate_ATI = t_stencil_op_separate_ATI;
    table->stencil_func_separate_ATI = t_stencil_func_separate_ATI;
    table->flush_render_APPLE = t_flush_render_APPLE;
    table->finish_render_APPLE = t_finish_render_APPLE;
    table->swap_APPLE = t_swap_APPLE;
    table->delete_object_ARB = t_delete_object_ARB;
    table->get_handle_ARB = t_get_handle_ARB;
    table->detach_object_ARB = t_detach_object_ARB;
    table->create_shader_object_ARB = t_create_shader_object_ARB;
    table->shader_source_ARB = t_shader_source_ARB;
    table->compile_shader_ARB = t_compile_shader_ARB;
    table->create_program_object_ARB = t_create_program_object_ARB;
    table->attach_object_ARB = t_attach_object_ARB;
    table->link_program_ARB = t_link_program_ARB;
    table->use_program_object_ARB = t_use_program_object_ARB;
    table->validate_program_ARB = t_validate_program_ARB;
    table->uniform1f_ARB = t_uniform1f_ARB;
    table->uniform2f_ARB = t_uniform2f_ARB;
    table->uniform3f_ARB = t_uniform3f_ARB;
    table->uniform4f_ARB = t_uniform4f_ARB;
    table->uniform1i_ARB = t_uniform1i_ARB;
    table->uniform2i_ARB = t_uniform2i_ARB;
    table->uniform3i_ARB = t_uniform3i_ARB;
    table->uniform4i_ARB = t_uniform4i_ARB;
    table->uniform1fv_ARB = t_uniform1fv_ARB;
    table->uniform2fv_ARB = t_uniform2fv_ARB;
    table->uniform3fv_ARB = t_uniform3fv_ARB;
    table->uniform4fv_ARB = t_uniform4fv_ARB;
    table->uniform1iv_ARB = t_uniform1iv_ARB;
    table->uniform2iv_ARB = t_uniform2iv_ARB;
    table->uniform3iv_ARB = t_uniform3iv_ARB;
    table->uniform4iv_ARB = t_uniform4iv_ARB;
    table->uniform_matrix2fv_ARB = t_uniform_matrix2fv_ARB;
    table->uniform_matrix3fv_ARB = t_uniform_matrix3fv_ARB;
    table->uniform_matrix4fv_ARB = t_uniform_matrix4fv_ARB;
    table->get_object_parameterfv_ARB = t_get_object_parameterfv_ARB;
    table->get_object_parameteriv_ARB = t_get_object_parameteriv_ARB;
    table->get_info_log_ARB = t_get_info_log_ARB;
    table->get_attached_objects_ARB = t_get_attached_objects_ARB;
    table->get_uniform_location_ARB = t_get_uniform_location_ARB;
    table->get_active_uniform_ARB = t_get_active_uniform_ARB;
    table->get_uniformfv_ARB = t_get_uniformfv_ARB;
    table->get_uniformiv_ARB = t_get_uniformiv_ARB;
    table->get_shader_source_ARB = t_get_shader_source_ARB;
    table->bind_attrib_location_ARB = t_bind_attrib_location_ARB;
    table->get_active_attrib_ARB = t_get_active_attrib_ARB;
    table->get_attrib_location_ARB = t_get_attrib_location_ARB;
    table->clamp_color_ARB = t_clamp_color_ARB;
    table->gen_queries = t_gen_queries;
    table->delete_queries = t_delete_queries;
    table->is_query = t_is_query;
    table->begin_query = t_begin_query;
    table->end_query = t_end_query;
    table->get_queryiv = t_get_queryiv;
    table->get_query_objectiv = t_get_query_objectiv;
    table->get_query_objectuiv = t_get_query_objectuiv;
    table->bind_buffer = t_bind_buffer;
    table->delete_buffers = t_delete_buffers;
    table->gen_buffers = t_gen_buffers;
    table->is_buffer = t_is_buffer;
    table->buffer_data = t_buffer_data;
    table->buffer_sub_data = t_buffer_sub_data;
    table->get_buffer_sub_data = t_get_buffer_sub_data;
    table->map_buffer = t_map_buffer;
    table->unmap_buffer = t_unmap_buffer;
    table->get_buffer_parameteriv = t_get_buffer_parameteriv;
    table->get_buffer_pointerv = t_get_buffer_pointerv;
    table->depth_bounds_EXT = t_depth_bounds_EXT;
    table->draw_buffers_ARB = t_draw_buffers_ARB;
    table->is_shader = t_is_shader;
    table->is_program = t_is_program;
    table->get_shaderiv = t_get_shaderiv;
    table->get_programiv = t_get_programiv;
    table->get_shader_info_log = t_get_shader_info_log;
    table->get_program_info_log = t_get_program_info_log;
    table->stencil_func_separate = t_stencil_func_separate;
    table->stencil_mask_separate = t_stencil_mask_separate;
    table->multi_draw_element_array_APPLE = t_multi_draw_element_array_APPLE;
    table->multi_draw_range_element_array_APPLE = t_multi_draw_range_element_array_APPLE;
    table->is_renderbuffer_EXT = t_is_renderbuffer_EXT;
    table->bind_renderbuffer_EXT = t_bind_renderbuffer_EXT;
    table->delete_renderbuffers_EXT = t_delete_renderbuffers_EXT;
    table->gen_renderbuffers_EXT = t_gen_renderbuffers_EXT;
    table->renderbuffer_storage_EXT = t_renderbuffer_storage_EXT;
    table->get_renderbuffer_parameteriv_EXT = t_get_renderbuffer_parameteriv_EXT;
    table->is_framebuffer_EXT = t_is_framebuffer_EXT;
    table->bind_framebuffer_EXT = t_bind_framebuffer_EXT;
    table->delete_framebuffers_EXT = t_delete_framebuffers_EXT;
    table->gen_framebuffers_EXT = t_gen_framebuffers_EXT;
    table->check_framebuffer_status_EXT = t_check_framebuffer_status_EXT;
    table->framebuffer_texture1D_EXT = t_framebuffer_texture1D_EXT;
    table->framebuffer_texture2D_EXT = t_framebuffer_texture2D_EXT;
    table->framebuffer_texture3D_EXT = t_framebuffer_texture3D_EXT;
    table->framebuffer_renderbuffer_EXT = t_framebuffer_renderbuffer_EXT;
    table->get_framebuffer_attachment_parameteriv_EXT = t_get_framebuffer_attachment_parameteriv_EXT;
    table->generate_mipmap_EXT = t_generate_mipmap_EXT;
    table->buffer_parameteri_APPLE = t_buffer_parameteri_APPLE;
    table->flush_mapped_buffer_range_APPLE = t_flush_mapped_buffer_range_APPLE;
    table->program_env_parameters4fv_EXT = t_program_env_parameters4fv_EXT;
    table->program_local_parameters4fv_EXT = t_program_local_parameters4fv_EXT;
    table->object_purgeable_APPLE = t_object_purgeable_APPLE;
    table->object_unpurgeable_APPLE = t_object_unpurgeable_APPLE;
    table->get_object_parameteriv_APPLE = t_get_object_parameteriv_APPLE;
    table->program_parameteri_EXT = t_program_parameteri_EXT;
    table->framebuffer_texture_EXT = t_framebuffer_texture_EXT;
    table->framebuffer_texture_layer_EXT = t_framebuffer_texture_layer_EXT;
    table->framebuffer_texture_face_EXT = t_framebuffer_texture_face_EXT;
    table->bind_buffer_range_EXT = t_bind_buffer_range_EXT;
    table->bind_buffer_offset_EXT = t_bind_buffer_offset_EXT;
    table->bind_buffer_base_EXT = t_bind_buffer_base_EXT;
    table->begin_transform_feedback_EXT = t_begin_transform_feedback_EXT;
    table->end_transform_feedback_EXT = t_end_transform_feedback_EXT;
    table->transform_feedback_varyings_EXT = t_transform_feedback_varyings_EXT;
    table->get_transform_feedback_varying_EXT = t_get_transform_feedback_varying_EXT;
    table->get_integer_indexedv_EXT = t_get_integer_indexedv_EXT;
    table->get_boolean_indexedv_EXT = t_get_boolean_indexedv_EXT;
    table->uniform_buffer_EXT = t_uniform_buffer_EXT;
    table->get_uniform_buffer_size_EXT = t_get_uniform_buffer_size_EXT;
    *(void **)&table->get_uniform_buffer_offset_EXT = (void *)Nothing;
    table->clear_colorIi_EXT = t_clear_colorIi_EXT;
    table->clear_colorIui_EXT = t_clear_colorIui_EXT;
    table->tex_parameterIiv_EXT = t_tex_parameterIiv_EXT;
    table->tex_parameterIuiv_EXT = t_tex_parameterIuiv_EXT;
    table->get_tex_parameterIiv_EXT = t_get_tex_parameterIiv_EXT;
    table->get_tex_parameterIuiv_EXT = t_get_tex_parameterIuiv_EXT;
    table->vertex_attribI1i_EXT = t_vertex_attribI1i_EXT;
    table->vertex_attribI2i_EXT = t_vertex_attribI2i_EXT;
    table->vertex_attribI3i_EXT = t_vertex_attribI3i_EXT;
    table->vertex_attribI4i_EXT = t_vertex_attribI4i_EXT;
    table->vertex_attribI1ui_EXT = t_vertex_attribI1ui_EXT;
    table->vertex_attribI2ui_EXT = t_vertex_attribI2ui_EXT;
    table->vertex_attribI3ui_EXT = t_vertex_attribI3ui_EXT;
    table->vertex_attribI4ui_EXT = t_vertex_attribI4ui_EXT;
    table->vertex_attribI1iv_EXT = t_vertex_attribI1iv_EXT;
    table->vertex_attribI2iv_EXT = t_vertex_attribI2iv_EXT;
    table->vertex_attribI3iv_EXT = t_vertex_attribI3iv_EXT;
    table->vertex_attribI4iv_EXT = t_vertex_attribI4iv_EXT;
    table->vertex_attribI1uiv_EXT = t_vertex_attribI1uiv_EXT;
    table->vertex_attribI2uiv_EXT = t_vertex_attribI2uiv_EXT;
    table->vertex_attribI3uiv_EXT = t_vertex_attribI3uiv_EXT;
    table->vertex_attribI4uiv_EXT = t_vertex_attribI4uiv_EXT;
    table->vertex_attribI4bv_EXT = t_vertex_attribI4bv_EXT;
    table->vertex_attribI4sv_EXT = t_vertex_attribI4sv_EXT;
    table->vertex_attribI4ubv_EXT = t_vertex_attribI4ubv_EXT;
    table->vertex_attribI4usv_EXT = t_vertex_attribI4usv_EXT;
    table->vertex_attribI_pointer_EXT = t_vertex_attribI_pointer_EXT;
    table->get_vertex_attribIiv_EXT = t_get_vertex_attribIiv_EXT;
    table->get_vertex_attribIuiv_EXT = t_get_vertex_attribIuiv_EXT;
    table->uniform1ui_EXT = t_uniform1ui_EXT;
    table->uniform2ui_EXT = t_uniform2ui_EXT;
    table->uniform3ui_EXT = t_uniform3ui_EXT;
    table->uniform4ui_EXT = t_uniform4ui_EXT;
    table->uniform1uiv_EXT = t_uniform1uiv_EXT;
    table->uniform2uiv_EXT = t_uniform2uiv_EXT;
    table->uniform3uiv_EXT = t_uniform3uiv_EXT;
    table->uniform4uiv_EXT = t_uniform4uiv_EXT;
    table->get_uniformuiv_EXT = t_get_uniformuiv_EXT;
    table->bind_frag_data_location_EXT = t_bind_frag_data_location_EXT;
    table->get_frag_data_location_EXT = t_get_frag_data_location_EXT;
    table->color_mask_indexed_EXT = t_color_mask_indexed_EXT;
    table->enable_indexed_EXT = t_enable_indexed_EXT;
    table->disable_indexed_EXT = t_disable_indexed_EXT;
    table->is_enabled_indexed_EXT = t_is_enabled_indexed_EXT;
    table->uniform_matrix2x3fv = t_uniform_matrix2x3fv;
    table->uniform_matrix3x2fv = t_uniform_matrix3x2fv;
    table->uniform_matrix2x4fv = t_uniform_matrix2x4fv;
    table->uniform_matrix4x2fv = t_uniform_matrix4x2fv;
    table->uniform_matrix3x4fv = t_uniform_matrix3x4fv;
    table->uniform_matrix4x3fv = t_uniform_matrix4x3fv;
    table->blit_framebuffer_EXT = t_blit_framebuffer_EXT;
    table->renderbuffer_storage_multisample_EXT = t_renderbuffer_storage_multisample_EXT;
    table->begin_conditional_render_NV = t_begin_conditional_render_NV;
    table->end_conditional_render_NV = t_end_conditional_render_NV;
    table->get_attached_shaders = t_get_attached_shaders;
    table->provoking_vertex_EXT = t_provoking_vertex_EXT;
    table->vertex_attrib_divisor = t_vertex_attrib_divisor;
    table->draw_arrays_instanced = t_draw_arrays_instanced;
    table->draw_elements_instanced = t_draw_elements_instanced;
    table->draw_elements_base_vertex = t_draw_elements_base_vertex;
    table->draw_range_elements_base_vertex = t_draw_range_elements_base_vertex;
    table->draw_elements_instanced_base_vertex = t_draw_elements_instanced_base_vertex;
    table->multi_draw_elements_base_vertex = t_multi_draw_elements_base_vertex;
    table->bind_vertex_array_ARB = t_bind_vertex_array_ARB;
    table->delete_vertex_arrays_ARB = t_delete_vertex_arrays_ARB;
    table->gen_vertex_arrays_ARB = t_gen_vertex_arrays_ARB;
    table->is_vertex_array_ARB = t_is_vertex_array_ARB;
    table->point_size_pointer = t_point_size_pointer;
    table->vertex_point_sizef_APPLE = t_vertex_point_sizef_APPLE;
    table->clear_bufferiv = t_clear_bufferiv;
    table->clear_bufferuiv = t_clear_bufferuiv;
    table->clear_bufferfv = t_clear_bufferfv;
    table->clear_bufferfi = t_clear_bufferfi;
    table->get_stringi = t_get_stringi;
    table->fence_sync = t_fence_sync;
    table->is_sync = t_is_sync;
    table->delete_sync = t_delete_sync;
    table->client_wait_sync = t_client_wait_sync;
    table->wait_sync = t_wait_sync;
    *(void **)&table->get_integer64v_sync = (void *)Nothing;
    table->get_synciv = t_get_synciv;
    table->tex_image2D_multisample = t_tex_image2D_multisample;
    table->tex_image3D_multisample = t_tex_image3D_multisample;
    table->get_multisamplefv = t_get_multisamplefv;
    table->sample_maski = t_sample_maski;
    table->tex_buffer = t_tex_buffer;
    table->copy_buffer_sub_data = t_copy_buffer_sub_data;
    table->primitive_restart_index = t_primitive_restart_index;
    table->get_query_objecti64v = t_get_query_objecti64v;
    table->get_query_objectui64v = t_get_query_objectui64v;
    table->map_buffer_range = t_map_buffer_range;
    table->flush_mapped_buffer_range = t_flush_mapped_buffer_range;
    table->query_counter = t_query_counter;
    table->get_integer64i_v = t_get_integer64i_v;
    table->get_buffer_parameteri64v = t_get_buffer_parameteri64v;
    table->gen_samplers = t_gen_samplers;
    table->delete_samplers = t_delete_samplers;
    table->is_sampler = t_is_sampler;
    table->bind_sampler = t_bind_sampler;
    table->sampler_parameteri = t_sampler_parameteri;
    table->sampler_parameteriv = t_sampler_parameteriv;
    table->sampler_parameterf = t_sampler_parameterf;
    table->sampler_parameterfv = t_sampler_parameterfv;
    table->sampler_parameterIiv = t_sampler_parameterIiv;
    table->sampler_parameterIuiv = t_sampler_parameterIuiv;
    table->get_sampler_parameteriv = t_get_sampler_parameteriv;
    table->get_sampler_parameterfv = t_get_sampler_parameterfv;
    table->get_sampler_parameterIiv = t_get_sampler_parameterIiv;
    table->get_sampler_parameterIuiv = t_get_sampler_parameterIuiv;
    table->label_object_EXT = t_label_object_EXT;
    table->get_object_label_EXT = t_get_object_label_EXT;
    table->insert_event_marker_EXT = t_insert_event_marker_EXT;
    table->push_group_marker_EXT = t_push_group_marker_EXT;
    table->pop_group_marker_EXT = t_pop_group_marker_EXT;
    table->use_program_stages = t_use_program_stages;
    table->active_shader_program = t_active_shader_program;
    table->create_shader_programv = t_create_shader_programv;
    table->bind_program_pipeline = t_bind_program_pipeline;
    table->delete_program_pipelines = t_delete_program_pipelines;
    table->gen_program_pipelines = t_gen_program_pipelines;
    table->is_program_pipeline = t_is_program_pipeline;
    table->get_program_pipelineiv = t_get_program_pipelineiv;
    table->validate_program_pipeline = t_validate_program_pipeline;
    table->get_program_pipeline_info_log = t_get_program_pipeline_info_log;
    table->program_uniform1i = t_program_uniform1i;
    table->program_uniform2i = t_program_uniform2i;
    table->program_uniform3i = t_program_uniform3i;
    table->program_uniform4i = t_program_uniform4i;
    table->program_uniform1f = t_program_uniform1f;
    table->program_uniform2f = t_program_uniform2f;
    table->program_uniform3f = t_program_uniform3f;
    table->program_uniform4f = t_program_uniform4f;
    table->program_uniform1iv = t_program_uniform1iv;
    table->program_uniform2iv = t_program_uniform2iv;
    table->program_uniform3iv = t_program_uniform3iv;
    table->program_uniform4iv = t_program_uniform4iv;
    table->program_uniform1fv = t_program_uniform1fv;
    table->program_uniform2fv = t_program_uniform2fv;
    table->program_uniform3fv = t_program_uniform3fv;
    table->program_uniform4fv = t_program_uniform4fv;
    table->program_uniform_matrix2fv = t_program_uniform_matrix2fv;
    table->program_uniform_matrix3fv = t_program_uniform_matrix3fv;
    table->program_uniform_matrix4fv = t_program_uniform_matrix4fv;
    table->program_uniform1ui = t_program_uniform1ui;
    table->program_uniform2ui = t_program_uniform2ui;
    table->program_uniform3ui = t_program_uniform3ui;
    table->program_uniform4ui = t_program_uniform4ui;
    table->program_uniform1uiv = t_program_uniform1uiv;
    table->program_uniform2uiv = t_program_uniform2uiv;
    table->program_uniform3uiv = t_program_uniform3uiv;
    table->program_uniform4uiv = t_program_uniform4uiv;
    table->program_uniform_matrix2x3fv = t_program_uniform_matrix2x3fv;
    table->program_uniform_matrix3x2fv = t_program_uniform_matrix3x2fv;
    table->program_uniform_matrix2x4fv = t_program_uniform_matrix2x4fv;
    table->program_uniform_matrix4x2fv = t_program_uniform_matrix4x2fv;
    table->program_uniform_matrix3x4fv = t_program_uniform_matrix3x4fv;
    table->program_uniform_matrix4x3fv = t_program_uniform_matrix4x3fv;
    table->bind_frag_data_location_indexed = t_bind_frag_data_location_indexed;
    table->get_frag_data_index = t_get_frag_data_index;
    table->blend_func_i = t_blend_func_i;
    table->blend_func_separate_i = t_blend_func_separate_i;
    table->blend_equation_i = t_blend_equation_i;
    table->blend_equation_separate_i = t_blend_equation_separate_i;
    table->named_string_ARB = t_named_string_ARB;
    table->delete_named_string_ARB = t_delete_named_string_ARB;
    table->compile_shader_include_ARB = t_compile_shader_include_ARB;
    table->is_named_string_ARB = t_is_named_string_ARB;
    table->get_named_string_ARB = t_get_named_string_ARB;
    table->get_named_string_iv_ARB = t_get_named_string_iv_ARB;
    table->release_shader_compiler = t_release_shader_compiler;
    table->shader_binary = t_shader_binary;
    table->get_shader_precision_format = t_get_shader_precision_format;
    table->depth_rangef = t_depth_rangef;
    table->clear_depthf = t_clear_depthf;
    table->vertex_attribP1ui = t_vertex_attribP1ui;
    table->vertex_attribP2ui = t_vertex_attribP2ui;
    table->vertex_attribP3ui = t_vertex_attribP3ui;
    table->vertex_attribP4ui = t_vertex_attribP4ui;
    table->vertex_attribP1uiv = t_vertex_attribP1uiv;
    table->vertex_attribP2uiv = t_vertex_attribP2uiv;
    table->vertex_attribP3uiv = t_vertex_attribP3uiv;
    table->vertex_attribP4uiv = t_vertex_attribP4uiv;
    table->get_program_binary = t_get_program_binary;
    table->program_binary = t_program_binary;
    table->min_sample_shading = t_min_sample_shading;
    table->viewport_arrayv = t_viewport_arrayv;
    table->viewport_indexedf = t_viewport_indexedf;
    table->viewport_indexedfv = t_viewport_indexedfv;
    table->scissor_arrayv = t_scissor_arrayv;
    table->scissor_indexed = t_scissor_indexed;
    table->scissor_indexedv = t_scissor_indexedv;
    table->depth_range_arrayv = t_depth_range_arrayv;
    table->depth_range_indexed = t_depth_range_indexed;
    table->get_floati_v = t_get_floati_v;
    table->get_doublei_v = t_get_doublei_v;
    table->draw_arrays_indirect = t_draw_arrays_indirect;
    table->draw_elements_indirect = t_draw_elements_indirect;
    table->patch_parameteri = t_patch_parameteri;
    table->patch_parameterfv = t_patch_parameterfv;
    table->bind_transform_feedback = t_bind_transform_feedback;
    table->gen_transform_feedbacks = t_gen_transform_feedbacks;
    table->delete_transform_feedbacks = t_delete_transform_feedbacks;
    table->pause_transform_feedback = t_pause_transform_feedback;
    table->resume_transform_feedback = t_resume_transform_feedback;
    table->is_transform_feedback = t_is_transform_feedback;
    table->draw_transform_feedback = t_draw_transform_feedback;
    table->begin_query_indexed = t_begin_query_indexed;
    table->end_query_indexed = t_end_query_indexed;
    table->get_query_indexediv = t_get_query_indexediv;
    table->draw_transform_feedback_stream = t_draw_transform_feedback_stream;
    table->program_uniform1d = t_program_uniform1d;
    table->program_uniform2d = t_program_uniform2d;
    table->program_uniform3d = t_program_uniform3d;
    table->program_uniform4d = t_program_uniform4d;
    table->program_uniform1dv = t_program_uniform1dv;
    table->program_uniform2dv = t_program_uniform2dv;
    table->program_uniform3dv = t_program_uniform3dv;
    table->program_uniform4dv = t_program_uniform4dv;
    table->program_uniform_matrix2dv = t_program_uniform_matrix2dv;
    table->program_uniform_matrix3dv = t_program_uniform_matrix3dv;
    table->program_uniform_matrix4dv = t_program_uniform_matrix4dv;
    table->program_uniform_matrix2x3dv = t_program_uniform_matrix2x3dv;
    table->program_uniform_matrix3x2dv = t_program_uniform_matrix3x2dv;
    table->program_uniform_matrix2x4dv = t_program_uniform_matrix2x4dv;
    table->program_uniform_matrix4x2dv = t_program_uniform_matrix4x2dv;
    table->program_uniform_matrix3x4dv = t_program_uniform_matrix3x4dv;
    table->program_uniform_matrix4x3dv = t_program_uniform_matrix4x3dv;
    table->uniform1d = t_uniform1d;
    table->uniform2d = t_uniform2d;
    table->uniform3d = t_uniform3d;
    table->uniform4d = t_uniform4d;
    table->uniform1dv = t_uniform1dv;
    table->uniform2dv = t_uniform2dv;
    table->uniform3dv = t_uniform3dv;
    table->uniform4dv = t_uniform4dv;
    table->uniform_matrix2dv = t_uniform_matrix2dv;
    table->uniform_matrix3dv = t_uniform_matrix3dv;
    table->uniform_matrix4dv = t_uniform_matrix4dv;
    table->uniform_matrix2x3dv = t_uniform_matrix2x3dv;
    table->uniform_matrix3x2dv = t_uniform_matrix3x2dv;
    table->uniform_matrix2x4dv = t_uniform_matrix2x4dv;
    table->uniform_matrix4x2dv = t_uniform_matrix4x2dv;
    table->uniform_matrix3x4dv = t_uniform_matrix3x4dv;
    table->uniform_matrix4x3dv = t_uniform_matrix4x3dv;
    table->get_uniformdv = t_get_uniformdv;
    table->vertex_attribl1d = t_vertex_attribl1d;
    table->vertex_attribl2d = t_vertex_attribl2d;
    table->vertex_attribl3d = t_vertex_attribl3d;
    table->vertex_attribl4d = t_vertex_attribl4d;
    table->vertex_attribl1dv = t_vertex_attribl1dv;
    table->vertex_attribl2dv = t_vertex_attribl2dv;
    table->vertex_attribl3dv = t_vertex_attribl3dv;
    table->vertex_attribl4dv = t_vertex_attribl4dv;
    table->vertex_attrib_lpointer = t_vertex_attrib_lpointer;
    table->get_vertex_attrib_ldv = t_get_vertex_attrib_ldv;
    table->get_subroutine_uniform_location = t_get_subroutine_uniform_location;
    table->get_subroutine_index = t_get_subroutine_index;
    table->get_active_subroutine_uniformiv = t_get_active_subroutine_uniformiv;
    table->get_active_subroutine_uniform_name = t_get_active_subroutine_uniform_name;
    table->get_active_subroutine_name = t_get_active_subroutine_name;
    table->uniform_subroutinesuiv = t_uniform_subroutinesuiv;
    table->get_uniform_subroutineuiv = t_get_uniform_subroutineuiv;
    table->get_program_stageiv = t_get_program_stageiv;
    table->get_internal_formativ = t_get_internal_formativ;
    table->tex_storage1D = t_tex_storage1D;
    table->tex_storage2D = t_tex_storage2D;
    table->tex_storage3D = t_tex_storage3D;
    *(void **)&table->label_object_with_responsible_process_APPLE = (void *)Nothing;
    table->texture_barrier_NV = t_texture_barrier_NV;
    *(void **)&table->multi_draw_elements_indirect_APPLE = (void *)Nothing;
}
