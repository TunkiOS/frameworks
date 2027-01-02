// QuickdrawText.h's StandardGlyphs, the bottleneck a color port had for
// drawing Unicode text. The reference says it does nothing in Mac OS X, so it
// draws nothing here, whatever the stream holds, and answers unimpErr. Which
// result Mac OS X gave isn't documented; the code is our choice.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>

/// Draws nothing and says it isn't implemented.
int32_t StandardGlyphs(void *dataStream, unsigned long size) {
    (void)dataStream;
    (void)size;
    return -4;
}
#endif
