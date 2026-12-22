// The Appearance Manager's measurements, printed so that the SDK's library
// and ours can be compared line by line.
#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>

int main(void) {
    for (int metric = 0; metric <= 145; ++metric) {
        SInt32 value = -999;
        OSStatus status = GetThemeMetric(metric, &value);
        printf("metric %d: %d %d\n", metric, (int)status, (int)value);
    }
    assert(GetThemeMetric(kThemeMetricScrollBarWidth, NULL) == paramErr);

    SInt16 height = -9, width = -9;
    printf("separator: %d %d\n", (int)GetThemeMenuSeparatorHeight(&height), height);
    assert(GetThemeMenuSeparatorHeight(NULL) == paramErr);
    for (unsigned type = 0; type <= 0xFFFF; type += 0x0B) {
        height = width = -9;
        OSStatus status = GetThemeMenuItemExtra(type, &height, &width);
        printf("item 0x%04x: %d %d %d\n", type, (int)status, height, width);
    }
    assert(GetThemeMenuItemExtra(kThemeMenuItemPlain, NULL, &width) == paramErr);
    assert(GetThemeMenuItemExtra(kThemeMenuItemPlain, &height, NULL) == paramErr);
    for (int squished = 0; squished < 2; ++squished) {
        width = -9;
        printf("title %d: %d %d\n", squished, (int)GetThemeMenuTitleExtra(&width, squished), width);
    }
    assert(GetThemeMenuTitleExtra(NULL, false) == paramErr);

    CFStringRef identifier = NULL;
    assert(CopyThemeIdentifier(&identifier) == noErr && identifier);
    char text[64] = "";
    CFStringGetCString(identifier, text, sizeof text, kCFStringEncodingUTF8);
    printf("identifier: %s\n", text);
    CFRelease(identifier);
    assert(CopyThemeIdentifier(NULL) == paramErr);

    for (int brush = -12; brush <= 65; ++brush) {
        for (int active = 0; active < 2; ++active) {
            ThemeTextColor color = -999;
            OSStatus status = HIThemeGetTextColorForThemeBrush(brush, active, &color);
            printf("brush %d %d: %d %d\n", brush, active, (int)status, color);
        }
    }
    assert(HIThemeGetTextColorForThemeBrush(kThemeBrushDialogBackgroundActive, true, NULL) == paramErr);

    for (unsigned font = 0; font <= 0xFFFF; ++font) {
        CTFontUIFontType type = HIThemeGetUIFontType(font);
        if (type != kCTFontUIFontNone) printf("font %u: %d\n", font, (int)type);
    }
    return 0;
}
