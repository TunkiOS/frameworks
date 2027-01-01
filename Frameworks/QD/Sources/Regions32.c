// Regions as blocks of the Memory Manager. Graphite's QuickDraw has regions of
// its own making, and CarbonCore the handles a program sizes: QD's 32-bit
// library is where both are at hand.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>
#include <string.h>

typedef char **Handle;
// Two-byte aligned, as in Carbon's 32-bit headers: 10 bytes, then the
// scan lines of a region that isn't a rectangle.
typedef struct MacRegion { uint16_t rgnSize; int16_t rgnBBox[4]; } MacRegion;
typedef MacRegion **RgnHandle;

extern long GetHandleSize(Handle h);
extern void SetHandleSize(Handle h, long newSize);
extern void CopyRgn(RgnHandle srcRgn, RgnHandle dstRgn);

// The bytes of a region's record.
static long RegionSize(const MacRegion *region) {
    return region->rgnSize < sizeof(MacRegion) ? (long)sizeof(MacRegion) : region->rgnSize;
}

/// Makes a region the one whose record a handle holds. A handle too small for
/// the record leaves the region as it was.
void HandleToRgn(Handle oldRegion, RgnHandle region) {
    if (oldRegion == NULL || *oldRegion == NULL || region == NULL) return;
    long size = GetHandleSize(oldRegion);
    if (size < (long)sizeof(MacRegion) || size < RegionSize((const MacRegion *)*oldRegion)) return;
    CopyRgn((RgnHandle)oldRegion, region);
}

/// Puts a region's record in a handle, which takes its size.
void RgnToHandle(RgnHandle region, Handle flattenedRgnDataHdl) {
    if (region == NULL || *region == NULL || flattenedRgnDataHdl == NULL) return;
    long size = RegionSize(*region);
    SetHandleSize(flattenedRgnDataHdl, size);
    if (*flattenedRgnDataHdl == NULL || GetHandleSize(flattenedRgnDataHdl) != size) return;
    memcpy(*flattenedRgnDataHdl, *region, size);
}

#endif
