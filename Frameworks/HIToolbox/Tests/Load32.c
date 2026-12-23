// Loads the 32-bit Linux HIToolbox and calls into it through the headers:
// every symbol the library needs resolves, a placeholder that returns a
// status returns unimpErr, and 32-bit-only data is exported. Built with
// HITOOLBOX_SWIFT, for the library that has the Swift target in it, it also
// calls functions the Swift sources export, over the real Core Foundation.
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
#ifdef HITOOLBOX_SWIFT
    // noErr and paramErr, which Carbon Core declares: Linux has no header for it.
    const OSStatus noError = 0, parameterError = -50;
    SInt32 width = 0;
    if (GetThemeMetric(kThemeMetricScrollBarWidth, NULL) != parameterError
        || GetThemeMetric(kThemeMetricScrollBarWidth, &width) != noError || width <= 0) {
        printf("GetThemeMetric: no scroll bar width\n");
        failures++;
    }
    // A point converted to its own space keeps its value: CGFloat is a
    // float here, and the Swift side must read and write it as one.
    HIPoint point = { 12.5f, -3.25f };
    HIPointConvert(&point, kHICoordSpace72DPIGlobal, NULL, kHICoordSpace72DPIGlobal, NULL);
    if (point.x != 12.5f || point.y != -3.25f) {
        printf("HIPointConvert: %g %g\n", (double)point.x, (double)point.y);
        failures++;
    }
    CFStringRef identifier = NULL;
    if (CopyThemeIdentifier(&identifier) != noError || identifier == NULL || CFStringGetLength(identifier) == 0) {
        printf("CopyThemeIdentifier: no identifier\n");
        failures++;
    }
    if (identifier != NULL) {
        CFRelease(identifier);
    }
#endif
    printf("%s\n", failures ? "FAIL" : "ok");
    return failures != 0;
}
