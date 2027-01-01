// ATSUI's styles in blocks of the Memory Manager: Graphite has the bytes of a
// style, and CarbonCore the handles a program gives for them.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>
#include <string.h>

typedef char **Handle;
typedef struct OpaqueATSUStyle *ATSUStyle;

extern long GetHandleSize(Handle h);
extern void SetHandleSize(Handle h, long newSize);
extern int16_t MemError(void);
extern int32_t GraphiteATSUCopyStyleData(ATSUStyle style, void *buffer, unsigned long capacity, unsigned long *size);
extern int32_t GraphiteATSUPasteStyleData(ATSUStyle style, const void *data, unsigned long size);

/// Puts a style's settings in a handle, which takes their size.
int32_t ATSUCopyToHandle(ATSUStyle iStyle, Handle oStyleHandle) {
    if (oStyleHandle == NULL) return -50;
    unsigned long size = 0;
    int32_t status = GraphiteATSUCopyStyleData(iStyle, NULL, 0, &size);
    if (status != 0) return status;
    SetHandleSize(oStyleHandle, (long)size);
    if (*oStyleHandle == NULL || GetHandleSize(oStyleHandle) != (long)size) return MemError() != 0 ? MemError() : -108;
    return GraphiteATSUCopyStyleData(iStyle, *oStyleHandle, size, NULL);
}

/// Gives a style the settings a handle holds, in place of its own.
int32_t ATSUPasteFromHandle(ATSUStyle iStyle, Handle iStyleHandle) {
    if (iStyleHandle == NULL || *iStyleHandle == NULL) return -50;
    return GraphiteATSUPasteStyleData(iStyle, *iStyleHandle, (unsigned long)GetHandleSize(iStyleHandle));
}

#endif
