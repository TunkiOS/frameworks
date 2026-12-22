#pragma once
#include <os/availability.h>
#include <GLUT/tube.h>
#include <GLUT/port.h>

typedef float gleColor[3] API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef double gleTwoVec[2] API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

typedef struct {
    void (*bgn_gen_texture)(int, double);
    void (*n3f_gen_texture)(float *);
    void (*n3d_gen_texture)(double *);
    void (*v3f_gen_texture)(float *, int, int);
    void (*v3d_gen_texture)(double *, int, int);
    void (*end_gen_texture)(void);
    int join_style;
    int ncp;
    gleTwoVec *contour;
    gleTwoVec *cont_normal;
    double *up;
    int npoints;
    gleVector *point_array;
    gleColor *color_array;
    gleAffine *xform_array;
    int num_vert;
    int segment_number;
    double segment_length;
    double accum_seg_len;
    double prev_x;
    double prev_y;
    void (*save_bgn_gen_texture)(int, double);
    void (*save_n3f_gen_texture)(float *);
    void (*save_n3d_gen_texture)(double *);
    void (*save_v3f_gen_texture)(float *, int, int);
    void (*save_v3d_gen_texture)(double *, int, int);
    void (*save_end_gen_texture)(void);
} gleGC API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
extern "C" {
#endif

extern gleGC *_gle_gc API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern gleGC *gleCreateGC(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
