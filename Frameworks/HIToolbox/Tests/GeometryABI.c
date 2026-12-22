// Coordinate conversion and menu tracking data through the C interface,
// against the system's Carbon and ours. With no window or view to place a
// space by, and no display scale, a value is left as it is; with no menu
// open, there is no tracking data.
#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>
#include <string.h>

int main(void) {
    for (HICoordinateSpace from = 0; from <= 5; ++from) {
        for (HICoordinateSpace to = 0; to <= 5; ++to) {
            HIPoint point = {10.5, 20.25};
            HISize size = {3, 4};
            HIRect rect = {{1, 2}, {3, 4}};
            HIPointConvert(&point, from, NULL, to, NULL);
            HISizeConvert(&size, from, NULL, to, NULL);
            HIRectConvert(&rect, from, NULL, to, NULL);
            assert(point.x == 10.5 && point.y == 20.25);
            assert(size.width == 3 && size.height == 4);
            assert(rect.origin.x == 1 && rect.origin.y == 2 && rect.size.width == 3 && rect.size.height == 4);
        }
    }
    HIPointConvert(NULL, kHICoordSpace72DPIGlobal, NULL, kHICoordSpaceScreenPixel, NULL);

    MenuTrackingData data;
    memset(&data, 0xAB, sizeof data);
    assert(GetMenuTrackingData(NULL, &data) == menuNotFoundErr);
    assert(data.virtualMenuTop == (SInt32)0xABABABAB);
    assert(GetMenuTrackingData((MenuRef)0x1234, NULL) == menuInvalidErr);
    puts("Geometry ABI passed");
    return 0;
}
