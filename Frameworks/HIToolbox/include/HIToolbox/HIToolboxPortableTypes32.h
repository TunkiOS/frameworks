/// The 32-bit types of HIToolbox's lower frameworks (QuickDraw, Carbon Core,
/// ATS and others) that HIToolboxDeclared32.h names, for 32-bit builds
/// without Apple's SDK.
///
/// Written by Scripts/hitoolbox-placeholders.py: do not edit. Declarations
/// leave this file as they move, with comments, into the header they belong to.
#ifndef __HITOOLBOXPORTABLETYPES32__
#define __HITOOLBOXPORTABLETYPES32__

#if !defined(__APPLE__) && !defined(__LP64__)

#ifdef __cplusplus
extern "C" {
#endif

typedef SInt32 Fract;
typedef UInt8 *BytePtr;
typedef unsigned char Str31[32];
typedef SInt64 LongDateTime;
typedef SInt16 FMFontFamily;
typedef SInt16 FMFontStyle;
typedef uint32_t CGDirectDisplayID;
struct Picture {
    short picSize;
    Rect picFrame;
};
typedef struct Picture Picture;
typedef Picture *PicPtr;
typedef PicPtr *PicHandle;
typedef SInt16 IconTransformType;
struct OpaquePasteboardRef;
typedef struct OpaquePasteboardRef *PasteboardRef;
struct __AXUIElement;
typedef const struct __AXUIElement *AXUIElementRef;

#ifdef __cplusplus
}
#endif

#endif
#endif /* __HITOOLBOXPORTABLETYPES32__ */
