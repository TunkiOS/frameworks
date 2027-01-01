// The Icon Utilities that take a Point by value, which Swift can't spell for
// C: each hands the point's two numbers to Icons.swift.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>

typedef struct { int16_t v, h; } Point;
typedef struct { int16_t top, left, bottom, right; } Rect;
typedef unsigned char Boolean;

extern Boolean HIServicesPointInIconSuite(int16_t v, int16_t h, const Rect *iconRect, int16_t align, void *suite);
extern Boolean HIServicesPointInIconMethod(int16_t v, int16_t h, const Rect *iconRect, int16_t align, void *getter, void *data);
extern Boolean HIServicesPointInIconID(int16_t v, int16_t h, const Rect *iconRect, int16_t align, int16_t iconID);

Boolean PtInIconSuite(Point testPt, const Rect *iconRect, int16_t align, void *theIconSuite) {
    return HIServicesPointInIconSuite(testPt.v, testPt.h, iconRect, align, theIconSuite);
}

Boolean PtInIconMethod(Point testPt, const Rect *iconRect, int16_t align, void *theMethod, void *yourDataPtr) {
    return HIServicesPointInIconMethod(testPt.v, testPt.h, iconRect, align, theMethod, yourDataPtr);
}

Boolean PtInIconID(Point testPt, const Rect *iconRect, int16_t align, int16_t iconID) {
    return HIServicesPointInIconID(testPt.v, testPt.h, iconRect, align, iconID);
}
#endif
