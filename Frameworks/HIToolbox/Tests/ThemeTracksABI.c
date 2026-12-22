// HITheme's tracks: scroll bars, sliders and progress bars, their parts,
// hit testing and thumb positions, printed so that the SDK's library and
// ours can be compared line by line.
#include <Carbon/Carbon.h>
#include <stdio.h>

static void printRect(const char *label, OSStatus status, HIRect rect) {
    printf("  %s: %d {%g, %g, %g, %g}\n", label, (int)status, rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}

static void measure(HIThemeTrackDrawInfo track) {
    printf("track %d {%g, %g, %g, %g} [%d, %d] %d attributes 0x%x extra %d\n", track.kind, track.bounds.origin.x, track.bounds.origin.y,
           track.bounds.size.width, track.bounds.size.height, (int)track.min, (int)track.max, (int)track.value, track.attributes,
           (int)track.trackInfo.scrollbar.viewsize);
    HIRect rect = {{-1, -1}, {-1, -1}};
    printRect("bounds", HIThemeGetTrackBounds(&track, &rect), rect);
    rect = (HIRect){{-1, -1}, {-1, -1}};
    printRect("drag", HIThemeGetTrackDragRect(&track, &rect), rect);
    const ControlPartCode codes[] = {0, kControlUpButtonPart, kControlDownButtonPart, kControlPageUpPart, kControlPageDownPart, kControlIndicatorPart};
    char label[32];
    for (unsigned index = 0; index < sizeof codes / sizeof codes[0]; ++index) {
        rect = (HIRect){{-1, -1}, {-1, -1}};
        snprintf(label, sizeof label, "part %d", codes[index]);
        printRect(label, HIThemeGetTrackPartBounds(&track, codes[index], &rect), rect);
    }
    UInt32 count = 99;
    ControlPartCode parts[8] = {0};
    OSStatus status = HIThemeGetTrackParts(&track, &count, 3, parts);
    printf("  parts: %d %u %d %d %d %d\n", (int)status, count, parts[0], parts[1], parts[2], parts[3]);
    HIShapeRef shape = NULL;
    status = HIThemeGetTrackThumbShape(&track, &shape);
    HIRect bounds = CGRectZero;
    if (shape) {
        HIShapeGetBounds(shape, &bounds);
        CFRelease(shape);
    }
    printRect("thumb shape", status, bounds);
    Boolean horizontal = (track.attributes & kThemeTrackHorizontal) != 0;
    CGFloat length = horizontal ? track.bounds.size.width : track.bounds.size.height;
    CGFloat across = horizontal ? track.bounds.size.height : track.bounds.size.width;
    printf("  hit:");
    int previous = -99;
    for (int along = -3; along <= (int)length + 3; ++along) {
        HIPoint point = horizontal ? (HIPoint){track.bounds.origin.x + along + 0.5, track.bounds.origin.y + across / 2}
                                   : (HIPoint){track.bounds.origin.x + across / 2, track.bounds.origin.y + along + 0.5};
        ControlPartCode part = -7;
        Boolean hit = HIThemeHitTestTrack(&track, &point, &part);
        int answer = hit ? part : -part;
        if (answer != previous) printf(" %d:%d", along, answer);
        previous = answer;
    }
    printf("\n");
    for (int offset = -60; offset <= 60; offset += 30) {
        HIPoint point = {offset, offset};
        CGFloat position = -7;
        status = HIThemeGetTrackThumbPositionFromOffset(&track, &point, &position);
        printf("  offset %d: %d %g\n", offset, (int)status, position);
    }
    rect = CGRectZero;
    if (HIThemeGetTrackPartBounds(&track, kControlIndicatorPart, &rect) == noErr && !CGRectIsEmpty(rect)) {
        CGFloat position = -7;
        status = HIThemeGetTrackThumbPositionFromBounds(&track, &rect, &position);
        printf("  from bounds: %d %g\n", (int)status, position);
    }
    for (CGFloat position = -10; position <= length + 10; position += 9.5) {
        SInt32 value = -7;
        status = HIThemeGetTrackLiveValue(&track, position, &value);
        printf("  live %g: %d %d\n", position, (int)status, (int)value);
    }
}

static HIThemeTrackDrawInfo track(ThemeTrackKind kind, HIRect bounds, SInt32 minimum, SInt32 maximum, SInt32 value,
                                  ThemeTrackAttributes attributes, SInt32 extra) {
    HIThemeTrackDrawInfo info = {0};
    info.kind = kind;
    info.bounds = bounds;
    info.min = minimum;
    info.max = maximum;
    info.value = value;
    info.attributes = attributes;
    info.enableState = kThemeTrackActive;
    if (kind == kThemeScrollBarMedium || kind == kThemeScrollBarSmall) info.trackInfo.scrollbar.viewsize = extra;
    else info.trackInfo.slider.thumbDir = extra;
    return info;
}

int main(void) {
    const ThemeTrackAttributes show = kThemeTrackShowThumb, across = kThemeTrackHorizontal | kThemeTrackShowThumb;
    const int lengths[] = {60, 100, 200, 333};
    for (ThemeTrackKind kind = 0; kind <= 1; ++kind) {
        CGFloat width = kind ? 11 : 15;
        for (int index = 0; index < 4; ++index) {
            measure(track(kind, CGRectMake(10, 20, width, lengths[index]), 0, 100, 50, show, 50));
            measure(track(kind, CGRectMake(10, 20, lengths[index], width), 0, 100, 20, across, 50));
        }
        for (SInt32 value = 0; value <= 100; value += 25) {
            measure(track(kind, CGRectMake(10, 20, width, 200), 0, 100, value, show, 50));
            measure(track(kind, CGRectMake(10, 20, width, 200), 0, 100, value, show | kThemeTrackRightToLeft, 50));
        }
        const SInt32 views[] = {0, 1, 100, 100000};
        for (int index = 0; index < 4; ++index) measure(track(kind, CGRectMake(10, 20, width, 200), 0, 100, 25, show, views[index]));
        measure(track(kind, CGRectMake(10, 20, width, 200), 0, 100, 25, show | kThemeTrackNoScrollBarArrows, 50));
        measure(track(kind, CGRectMake(10, 20, width, 200), 0, 100, 25, 0, 50));
        measure(track(kind, CGRectMake(10, 20, width, 200), 0, 0, 0, show, 50));
        measure(track(kind, CGRectMake(10, 20, width, 200), -50, 50, 10, show, 30));
    }
    const ThemeTrackKind sliders[] = {kThemeSliderMedium, kThemeSliderSmall, kThemeSliderMini};
    const CGFloat thickness[] = {22, 16, 12};
    for (int slider = 0; slider < 3; ++slider) {
        for (ThemeThumbDirection direction = 0; direction <= 2; ++direction) {
            for (SInt32 value = 0; value <= 100; value += 30) {
                measure(track(sliders[slider], CGRectMake(10, 20, 200, thickness[slider]), 0, 100, value, across, direction));
                measure(track(sliders[slider], CGRectMake(10, 20, thickness[slider], 150), 0, 100, value, show, direction));
            }
        }
    }
    const ThemeTrackKind bars[] = {kThemeProgressBarMedium, kThemeIndeterminateBarMedium, kThemeRelevanceBar,
                                   kThemeProgressBarLarge, kThemeIndeterminateBarLarge};
    for (int bar = 0; bar < 5; ++bar) {
        measure(track(bars[bar], CGRectMake(10, 20, 200, 14), 0, 100, 30, kThemeTrackHorizontal, 0));
        measure(track(bars[bar], CGRectMake(10, 20, 20, 120), 0, 50, 30, 0, 0));
    }
    const ThemeTrackKind unknown[] = {9, 11, 12, 13, 99};
    for (int index = 0; index < 5; ++index) measure(track(unknown[index], CGRectMake(10, 20, 200, 20), 0, 100, 30, across, 0));
    return 0;
}
