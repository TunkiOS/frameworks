#include <Carbon/Carbon.h>
#include <stdio.h>
#include <string.h>

// HITheme's drawing calls in a bitmap context, as a program sees them: what
// each answers for missing and unknown arguments, and where the pieces both
// libraries draw alike land. Each line is printed, and the two libraries'
// outputs are compared.

static unsigned char pixels[100 * 100 * 4];

static CGContextRef makeContext(void) {
    memset(pixels, 0, sizeof pixels);
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(pixels, 100, 100, 8, 400, space, kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    return context;
}

/// How many pixels have been painted.
static int painted(void) {
    int count = 0;
    for (int index = 0; index < 100 * 100; index++) count += pixels[index * 4 + 3] != 0;
    return count;
}

int main(void) {
    HIRect rect = CGRectMake(10, 10, 60, 20);
    HIRect label;
    CGContextRef context = makeContext();

    HIThemeButtonDrawInfo button = { 0, kThemeStateActive, kThemePushButton, kThemeButtonOff, kThemeAdornmentNone };
    printf("button %d\n", (int)HIThemeDrawButton(&rect, &button, context, kHIThemeOrientationNormal, &label));
    printf("button without context %d\n", (int)HIThemeDrawButton(&rect, &button, NULL, kHIThemeOrientationNormal, NULL));
    printf("button without info %d\n", (int)HIThemeDrawButton(&rect, NULL, context, kHIThemeOrientationNormal, NULL));
    button.kind = 999;
    printf("button of unknown kind %d\n", (int)HIThemeDrawButton(&rect, &button, context, kHIThemeOrientationNormal, NULL));

    CGColorRef color = NULL;
    printf("brush 0 color %d\n", (int)HIThemeBrushCreateCGColor(0, &color));
    printf("brush 1000 color %d\n", (int)HIThemeBrushCreateCGColor(1000, &color));
    printf("black brush color %d\n", (int)HIThemeBrushCreateCGColor(kThemeBrushBlack, &color));
    const CGFloat *components = CGColorGetComponents(color);
    printf("  %d components %g %g %g %g\n", (int)CGColorGetNumberOfComponents(color), components[0], components[1], components[2], components[3]);
    CGColorRelease(color);

    printf("fill brush 0 %d\n", (int)HIThemeSetFill(0, NULL, context, kHIThemeOrientationNormal));
    printf("fill brush 1000 %d\n", (int)HIThemeSetFill(1000, NULL, context, kHIThemeOrientationNormal));
    printf("stroke brush 1000 %d\n", (int)HIThemeSetStroke(1000, NULL, context, kHIThemeOrientationNormal));
    printf("fill without context %d\n", (int)HIThemeSetFill(kThemeBrushBlack, NULL, NULL, kHIThemeOrientationNormal));
    printf("text fill 1000 %d\n", (int)HIThemeSetTextFill(1000, NULL, context, kHIThemeOrientationNormal));
    printf("text fill without context %d\n", (int)HIThemeSetTextFill(kThemeTextColorBlack, NULL, NULL, kHIThemeOrientationNormal));
    context = makeContext();
    printf("black fill %d\n", (int)HIThemeSetFill(kThemeBrushBlack, NULL, context, kHIThemeOrientationNormal));
    CGContextFillRect(context, CGRectMake(0, 0, 1, 1));
    printf("  pixel %d %d %d %d\n", pixels[99 * 400], pixels[99 * 400 + 1], pixels[99 * 400 + 2], pixels[99 * 400 + 3]);

    context = makeContext();
    printf("focus rect without context %d\n", (int)HIThemeDrawFocusRect(&rect, true, NULL, kHIThemeOrientationNormal));
    printf("focus rect without rect %d\n", (int)HIThemeDrawFocusRect(NULL, true, context, kHIThemeOrientationNormal));
    printf("focus rect without focus %d, %d painted\n", (int)HIThemeDrawFocusRect(&rect, false, context, kHIThemeOrientationNormal), painted());
    printf("begin focus without context %d\n", (int)HIThemeBeginFocus(NULL, kHIThemeFocusRingOnly, NULL));
    printf("end focus without context %d\n", (int)HIThemeEndFocus(NULL));
    printf("begin focus %d\n", (int)HIThemeBeginFocus(context, kHIThemeFocusRingOnly, NULL));
    printf("end focus %d\n", (int)HIThemeEndFocus(context));

    for (ThemeBackgroundKind kind = 0; kind <= 6; kind++) {
        HIThemeBackgroundDrawInfo background = { 0, kThemeStateActive, kind };
        printf("apply background %u %d\n", (unsigned)kind, (int)HIThemeApplyBackground(&rect, &background, context, kHIThemeOrientationNormal));
    }
    context = makeContext();
    HIThemeBackgroundDrawInfo unknownBackground = { 0, kThemeStateActive, 99 };
    printf("background of unknown kind %d, %d painted\n",
           (int)HIThemeDrawBackground(&rect, &unknownBackground, context, kHIThemeOrientationNormal), painted());

    HIThemeFrameDrawInfo frame = { 0, 9, kThemeStateActive, false };
    printf("frame of unknown kind %d, %d painted\n", (int)HIThemeDrawFrame(&rect, &frame, context, kHIThemeOrientationNormal), painted());
    HIThemeHeaderDrawInfo header = { 0, kThemeStateActive, 9 };
    printf("header of unknown kind %d\n", (int)HIThemeDrawHeader(&rect, &header, context, kHIThemeOrientationNormal));
    HIThemeTabDrawInfo tab = { 1, kThemeTabFront, 9, kHIThemeTabSizeNormal, kHIThemeTabAdornmentNone, kHIThemeTabKindNormal, kHIThemeTabPositionOnly };
    printf("tab of unknown direction %d\n", (int)HIThemeDrawTab(&rect, &tab, context, kHIThemeOrientationNormal, &label));
    HIThemeGroupBoxDrawInfo group = { 0, kThemeStateActive, 9 };
    printf("group box of unknown kind %d\n", (int)HIThemeDrawGroupBox(&rect, &group, context, kHIThemeOrientationNormal));
    HIThemeMenuDrawInfo menu = { 0, 99 };
    printf("menu of unknown type %d\n", (int)HIThemeDrawMenuBackground(&rect, &menu, context, kHIThemeOrientationNormal));
    HIThemeTrackDrawInfo track = { 0 };
    track.kind = 99;
    track.bounds = rect;
    printf("track of unknown kind %d\n", (int)HIThemeDrawTrack(&track, NULL, context, kHIThemeOrientationNormal));
    HIThemeWindowDrawInfo window = { 0, kThemeStateActive, 99, 0, 0, 0 };
    printf("window of unknown type %d\n", (int)HIThemeDrawWindowFrame(&rect, &window, context, kHIThemeOrientationNormal, NULL));
    HIThemeWindowWidgetDrawInfo widget = { 0, kThemeStateActive, 99, kThemeStateActive, kThemeDocumentWindow, kThemeWindowHasCloseBox, 0, 0 };
    printf("unknown title bar widget %d\n", (int)HIThemeDrawTitleBarWidget(&rect, &widget, context, kHIThemeOrientationNormal));
    HIThemePopupArrowDrawInfo arrow = { 0, kThemeStateActive, 9, 9 };
    printf("unknown pop-up arrow %d\n", (int)HIThemeDrawPopupArrow(&rect, &arrow, context, kHIThemeOrientationNormal));
    HIThemeScrollBarDelimitersDrawInfo delimiters = { 0, kThemeStateActive, kThemeDocumentWindow, 0 };
    printf("scroll bar delimiters %d\n", (int)HIThemeDrawScrollBarDelimiters(&rect, &delimiters, context, kHIThemeOrientationNormal));

    context = makeContext();
    HIThemeSeparatorDrawInfo separator = { 0, kThemeStateActive };
    printf("separator %d, %d painted\n", (int)HIThemeDrawSeparator(&rect, &separator, context, kHIThemeOrientationNormal), painted());

    HIThemeTextInfo text = { 0, kThemeStateActive, kThemeSystemFont, kHIThemeTextHorizontalFlushLeft, kHIThemeTextVerticalFlushTop, 0,
                             kHIThemeTextTruncationNone, 0, false };
    printf("text %d\n", (int)HIThemeDrawTextBox(CFSTR("Text"), &rect, &text, context, kHIThemeOrientationNormal));
    printf("text without string %d\n", (int)HIThemeDrawTextBox(NULL, &rect, &text, context, kHIThemeOrientationNormal));
    printf("text without context %d\n", (int)HIThemeDrawTextBox(CFSTR("Text"), &rect, &text, NULL, kHIThemeOrientationNormal));
    text.fontID = 999;
    printf("text in unknown font %d\n", (int)HIThemeDrawTextBox(CFSTR("Text"), &rect, &text, context, kHIThemeOrientationNormal));

    HIPoint corner = { 50, 50 };
    HIThemeGrowBoxDrawInfo grow = { 0, kThemeStateActive, kHIThemeGrowBoxKindNormal, kThemeGrowRight | kThemeGrowDown, kHIThemeGrowBoxSizeNormal };
    printf("grow box %d\n", (int)HIThemeDrawGrowBox(&corner, &grow, context, kHIThemeOrientationNormal));
    HIThemeMenuItemDrawInfo item = { 0, kThemeMenuItemPlain, kThemeMenuSelected };
    printf("menu item %d\n", (int)HIThemeDrawMenuItem(&rect, &rect, &item, context, kHIThemeOrientationNormal, &label));
    CGContextRelease(context);
    return 0;
}
