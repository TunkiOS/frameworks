// HITheme's rectangles and shapes for buttons, tabs, tab panes, menus, grow
// boxes, scroll bars and window frames, printed so that the SDK's library
// and ours can be compared line by line. Shapes are printed by their bounds.
#include <Carbon/Carbon.h>
#include <stdio.h>

static const HIRect rects[] = {{{10, 20}, {100, 30}}, {{13, 27}, {100, 30}}, {{10, 20}, {160, 42}}, {{-4, 6}, {240, 64}}};
enum { rectCount = sizeof rects / sizeof rects[0] };

static void printRect(const char *label, OSStatus status, HIRect rect) {
    printf("%s: %d {%g, %g, %g, %g}\n", label, (int)status, rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}

static void printShape(const char *label, OSStatus status, HIShapeRef shape) {
    HIRect bounds = CGRectZero;
    if (shape) {
        HIShapeGetBounds(shape, &bounds);
        CFRelease(shape);
    }
    printf("%s: %d %s {%g, %g, %g, %g}\n", label, (int)status, shape ? "shape" : "none",
           bounds.origin.x, bounds.origin.y, bounds.size.width, bounds.size.height);
}

int main(void) {
    char label[96];
    // Kinds 31 and from 35 on stop the system's process.
    for (ThemeButtonKind kind = 0; kind <= 34; ++kind) {
        if (kind == 31 || kind == 7 || kind == 11 || kind == 12 || kind == 25 || kind == 34) continue;
        for (int index = 0; index < rectCount; ++index) {
            HIThemeButtonDrawInfo info = {0, kThemeStateActive, kind, kThemeButtonOff, kThemeAdornmentNone, {{0}}};
            HIRect rect = CGRectZero;
            snprintf(label, sizeof label, "button %d %d background", kind, index);
            printRect(label, HIThemeGetButtonBackgroundBounds(&rects[index], &info, &rect), rect);
            rect = CGRectZero;
            snprintf(label, sizeof label, "button %d %d content", kind, index);
            printRect(label, HIThemeGetButtonContentBounds(&rects[index], &info, &rect), rect);
            HIShapeRef shape = NULL;
            snprintf(label, sizeof label, "button %d %d shape", kind, index);
            OSStatus status = HIThemeGetButtonShape(&rects[index], &info, &shape);
            printShape(label, status, shape);
        }
    }
    for (int index = 0; index < rectCount; ++index) {
        for (ThemeTabDirection direction = 0; direction <= 4; ++direction) {
            HIShapeRef shape = NULL;
            snprintf(label, sizeof label, "pane %d %d content", direction, index);
            OSStatus status = HIThemeGetTabPaneContentShape(&rects[index], direction, kHIThemeTabSizeNormal, &shape);
            printShape(label, status, shape);
            shape = NULL;
            snprintf(label, sizeof label, "pane %d %d draw", direction, index);
            status = HIThemeGetTabPaneDrawShape(&rects[index], direction, kHIThemeTabSizeNormal, &shape);
            printShape(label, status, shape);
            for (UInt32 version = 0; version < 2; ++version) {
                for (HIThemeTabPosition position = 0; position <= 3; ++position) {
                    HIThemeTabDrawInfo info = {version, kThemeTabFront, direction, kHIThemeTabSizeNormal, kHIThemeTabKindNormal, position};
                    shape = NULL;
                    snprintf(label, sizeof label, "tab %d %u %d %d", direction, version, position, index);
                    status = HIThemeGetTabShape(&rects[index], &info, &shape);
                    printShape(label, status, shape);
                    shape = NULL;
                    snprintf(label, sizeof label, "tab draw %d %u %d %d", direction, version, position, index);
                    status = HIThemeGetTabDrawShape(&rects[index], &info, &shape);
                    printShape(label, status, shape);
                }
            }
        }
        for (ThemeMenuType type = 0; type <= 4; ++type) {
            HIThemeMenuDrawInfo info = {0, type, 0, 0, 0, 0, 0};
            HIShapeRef shape = NULL;
            snprintf(label, sizeof label, "menu %d %d", type, index);
            OSStatus status = HIThemeGetMenuBackgroundShape(&rects[index], &info, &shape);
            printf("%s empty %d\n", label, shape ? HIShapeIsEmpty(shape) : -1);
            printShape(label, status, shape);
        }
        for (int horizontal = 0; horizontal < 2; ++horizontal) {
            HIScrollBarTrackInfo info = {0, kThemeTrackActive, 0, 50};
            HIRect track = CGRectZero;
            snprintf(label, sizeof label, "scroll bar track %d %d", horizontal, index);
            printRect(label, HIThemeGetScrollBarTrackRect(&rects[index], &info, horizontal, &track), track);
            for (int step = -2; step < 260; step += 7) {
                HIPoint point = {rects[index].origin.x + step, rects[index].origin.y + step / 4};
                ControlPartCode part = -7;
                track = CGRectZero;
                Boolean hit = HIThemeHitTestScrollBarArrows(&rects[index], &info, horizontal, &point, &track, &part);
                printf("arrows %d %d %d: %d %d {%g, %g}\n", horizontal, index, step, hit, part, track.size.width, track.size.height);
            }
        }
    }
    for (HIThemeGrowBoxKind kind = 0; kind <= 2; ++kind) {
        for (HIThemeGrowBoxSize size = 0; size <= 2; ++size) {
            for (ThemeGrowDirection direction = 0; direction <= 16; ++direction) {
                HIThemeGrowBoxDrawInfo info = {0, kThemeStateActive, kind, direction, size};
                HIPoint origin = {100, 50};
                HIRect rect = {{-1, -1}, {-1, -1}};
                snprintf(label, sizeof label, "grow box %d %d %d", kind, size, direction);
                printRect(label, HIThemeGetGrowBoxBounds(&origin, &info, &rect), rect);
            }
        }
    }
    const ThemeWindowAttributes attributes[] = {0, 1 << 0, 1 << 3, 1 << 5, 1 << 6, 1 << 8, 1 << 14, 0x1F};
    for (ThemeWindowType type = 0; type <= 21; ++type) {
        for (int set = 0; set < 8; ++set) {
            if (attributes[set] != 0 && attributes[set] != 1 && attributes[set] != (1 << 8) && attributes[set] != (1 << 14)
                && type != 0) continue;
            for (int index = 0; index < rectCount; ++index) {
                HIThemeWindowDrawInfo info = {0, kThemeStateActive, type, attributes[set], 0, 0};
                for (WindowRegionCode code = 0; code <= 45; ++code) {
                    HIShapeRef shape = NULL;
                    snprintf(label, sizeof label, "window %d 0x%x %d %d", type, attributes[set], index, code);
                    OSStatus status = HIThemeGetWindowShape(&rects[index], &info, code, &shape);
                    printShape(label, status, shape);
                }
                for (int y = -30; y < 80; y += 3) {
                    HIPoint point = {rects[index].origin.x + 20 + y, rects[index].origin.y + y};
                    WindowRegionCode region = 999;
                    Boolean hit = HIThemeGetWindowRegionHit(&rects[index], &info, &point, &region);
                    printf("window hit %d 0x%x %d %d: %d %d\n", type, attributes[set], index, y, hit, region);
                }
            }
        }
    }
    return 0;
}
