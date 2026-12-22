// Loads the 32-bit Linux HIToolbox and calls into it through the headers:
// every symbol the library needs resolves, a placeholder that returns a
// status returns unimpErr, and 32-bit-only data is exported.
#include <HIToolbox/HIToolbox.h>
#include <stdio.h>

int main(void) {
    int failures = 0;
    OSStatus status = RegisterAppearanceClient();
    if (status != -4) {
        printf("RegisterAppearanceClient: %d, expected unimpErr\n", (int)status);
        failures++;
    }
    if (kHIViewWindowZoomBoxID.signature != 0) {
        printf("kHIViewWindowZoomBoxID is not the placeholder value\n");
        failures++;
    }
    printf("%s\n", failures ? "FAIL" : "ok");
    return failures != 0;
}
