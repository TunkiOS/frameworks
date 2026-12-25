/* The inline functions of <Foundation/NSGeometry.h>. */
#ifndef _SYSROOT_INLINES_FOUNDATION_NSGEOMETRY_H_
#define _SYSROOT_INLINES_FOUNDATION_NSGEOMETRY_H_

/* Points, sizes and rectangles from their parts. */
NS_INLINE NSPoint NSMakePoint(CGFloat x, CGFloat y) {
    NSPoint point = { x, y };
    return point;
}

NS_INLINE NSSize NSMakeSize(CGFloat w, CGFloat h) {
    NSSize size = { w, h };
    return size;
}

NS_INLINE NSRect NSMakeRect(CGFloat x, CGFloat y, CGFloat w, CGFloat h) {
    NSRect rect = { { x, y }, { w, h } };
    return rect;
}

NS_INLINE NSEdgeInsets NSEdgeInsetsMake(CGFloat top, CGFloat left, CGFloat bottom, CGFloat right) {
    NSEdgeInsets insets = { top, left, bottom, right };
    return insets;
}

/* A rectangle's edges, middle and size. */
NS_INLINE CGFloat NSMinX(NSRect aRect) { return aRect.origin.x; }
NS_INLINE CGFloat NSMidX(NSRect aRect) { return aRect.origin.x + aRect.size.width * 0.5; }
NS_INLINE CGFloat NSMaxX(NSRect aRect) { return aRect.origin.x + aRect.size.width; }
NS_INLINE CGFloat NSMinY(NSRect aRect) { return aRect.origin.y; }
NS_INLINE CGFloat NSMidY(NSRect aRect) { return aRect.origin.y + aRect.size.height * 0.5; }
NS_INLINE CGFloat NSMaxY(NSRect aRect) { return aRect.origin.y + aRect.size.height; }
NS_INLINE CGFloat NSWidth(NSRect aRect) { return aRect.size.width; }
NS_INLINE CGFloat NSHeight(NSRect aRect) { return aRect.size.height; }

/* CoreGraphics' types, which these are other names of. */
NS_INLINE NSRect NSRectFromCGRect(CGRect cgrect) { return cgrect; }
NS_INLINE CGRect NSRectToCGRect(NSRect nsrect) { return nsrect; }
NS_INLINE NSPoint NSPointFromCGPoint(CGPoint cgpoint) { return cgpoint; }
NS_INLINE CGPoint NSPointToCGPoint(NSPoint nspoint) { return nspoint; }
NS_INLINE NSSize NSSizeFromCGSize(CGSize cgsize) { return cgsize; }
NS_INLINE CGSize NSSizeToCGSize(NSSize nssize) { return nssize; }

#endif
