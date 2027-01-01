// GetColor, whose place for the dialog is a Point passed by value, which
// Swift's C functions can't take as the processors' C conventions pass it.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stddef.h>
#include <stdint.h>

typedef struct { int16_t v, h; } Point;
typedef struct { uint16_t red, green, blue; } RGBColor;

// GetColor: false, as when the user cancels: there is no color picker to
// ask. The color given out is the one that came in, which is what the
// picker's output sample starts as.
unsigned char GetColor(Point where, const unsigned char *prompt, const RGBColor *inColor, RGBColor *outColor) {
    (void)where;
    (void)prompt;
    if (inColor != NULL && outColor != NULL) *outColor = *inColor;
    return 0;
}
#endif
