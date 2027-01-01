// SndRecord, whose corner is a Point passed by value, which Swift's C
// functions can't take as the processors' C conventions pass it.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>

typedef struct { int16_t v, h; } Point;

// SndRecord: siBadSoundInDevice: there is no sound input to record from, so
// no dialog is shown and the handle is left as it was.
int16_t SndRecord(void *filterProc, Point corner, uint32_t quality, void ***sndHandle) {
    (void)filterProc;
    (void)corner;
    (void)quality;
    (void)sndHandle;
    return -221;
}
#endif
