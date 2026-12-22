// HIThemeGetTextDimensions, printed so that the SDK's library and ours can
// be compared line by line.
#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>

int main(void) {
    const char *texts[] = {"Hello", "Wg", "", "A line of text long enough to wrap around a narrow box"};
    const ThemeFontID fonts[] = {kThemeSystemFont, kThemeSmallSystemFont, kThemeSmallEmphasizedSystemFont, kThemeViewsFont,
                                 kThemeEmphasizedSystemFont, kThemeLabelFont, kThemeMenuItemFont, kThemeMiniSystemFont,
                                 kThemeCurrentPortFont, 99};
    const CGFloat widths[] = {0, 80, 400};
    for (unsigned font = 0; font < sizeof fonts / sizeof fonts[0]; ++font) {
        for (unsigned text = 0; text < sizeof texts / sizeof texts[0]; ++text) {
            CFStringRef string = CFStringCreateWithCString(NULL, texts[text], kCFStringEncodingUTF8);
            for (unsigned width = 0; width < 3; ++width) {
                for (int truncate = 0; truncate < 2; ++truncate) {
                    HIThemeTextInfo info = {1, kThemeStateActive, fonts[font], kHIThemeTextHorizontalFlushLeft,
                                            kHIThemeTextVerticalFlushTop, 0,
                                            truncate ? kHIThemeTextTruncationEnd : kHIThemeTextTruncationNone, truncate ? 1 : 0, 0, 0, NULL};
                    CGFloat w = -1, h = -1, baseline = -1;
                    OSStatus status = HIThemeGetTextDimensions(string, widths[width], &info, &w, &h, &baseline);
                    printf("font %d text %u width %g truncate %d: %d %g %g %g %d\n", fonts[font], text, widths[width], truncate,
                           (int)status, w, h, baseline, info.truncationHappened);
                }
            }
            CFRelease(string);
        }
    }
    HIThemeTextInfo info = {0, kThemeStateActive, kThemeSystemFont, 0, 0, 0, 0, 0, 0, 0, NULL};
    CGFloat w = 0;
    printf("version 0: %d\n", (int)HIThemeGetTextDimensions(CFSTR("x"), 0, &info, &w, NULL, NULL));
    info.version = 2;
    assert(HIThemeGetTextDimensions(CFSTR("x"), 0, &info, &w, NULL, NULL) == paramErr);
    info.version = 1;
    assert(HIThemeGetTextDimensions(NULL, 0, &info, &w, NULL, NULL) == paramErr);
    assert(HIThemeGetTextDimensions(CFSTR("x"), 0, NULL, &w, NULL, NULL) == paramErr);
    return 0;
}
