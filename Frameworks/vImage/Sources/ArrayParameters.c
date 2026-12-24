// Functions that take a pointer to arrays of floats, a type Swift has no way
// to declare for a C function. Each is here and passes its arrays on as plain
// floats.

#include <vImage/vImage.h>

vImage_Error vimage_perspective_map(const float *source, const float *destination, float *transform);
vImage_Error vimage_lookup_three_floats(const vImage_Buffer *src, const vImage_Buffer *dest, const float *table);

vImage_Error vImageGetPerspectiveWarp(const float srcPoints[4][2], const float destPoints[4][2], vImage_PerpsectiveTransform *transform,
                                      vImage_Flags flags) {
    return vimage_perspective_map((const float *)srcPoints, (const float *)destPoints, (float *)transform);
}

vImage_Error vImageLookupTable_Planar8toPlanar96(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_FFFF table[256],
                                                 vImage_Flags flags) {
    return vimage_lookup_three_floats(src, dest, (const float *)table);
}
