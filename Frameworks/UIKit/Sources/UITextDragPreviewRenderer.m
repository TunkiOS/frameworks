#import <UIKit/UIKit.h>

// The picture of dragged text. Expectations were recorded from the system's
// UIKit on Mac Catalyst 27.0 and are pinned by Tests/TextInputTests.swift.

@implementation UITextDragPreviewRenderer {
    NSLayoutManager *_layoutManager;
    NSRange _glyphRange;
    CGRect _bounds;
    CGRect _firstLineRect;
    CGRect _bodyRect;
    CGRect _lastLineRect;
    UIImage *_image;
}

- (instancetype)initWithLayoutManager:(NSLayoutManager *)layoutManager range:(NSRange)range {
    return [self initWithLayoutManager:layoutManager range:range unifyRects:NO];
}

- (instancetype)initWithLayoutManager:(NSLayoutManager *)layoutManager range:(NSRange)range unifyRects:(BOOL)unifyRects {
    if (!(self = [super init])) return nil;
    _layoutManager = layoutManager;
    _glyphRange = [layoutManager glyphRangeForCharacterRange:range actualCharacterRange:NULL];
    [self measureUnifying:unifyRects];
    return self;
}

/// Finds the part of each line in the range, then places the rectangles from the top left corner of them all.
- (void)measureUnifying:(BOOL)unify {
    NSMutableArray<NSValue *> *segments = [NSMutableArray array];
    NSRange wanted = _glyphRange;
    NSLayoutManager *layout = _layoutManager;
    if (wanted.length > 0) {
        [layout enumerateLineFragmentsForGlyphRange:wanted usingBlock:^(CGRect rect, CGRect usedRect, NSTextContainer *container, NSRange lineRange, BOOL *stop) {
            NSRange part = NSIntersectionRange(lineRange, wanted);
            if (part.length > 0) [segments addObject:[NSValue valueWithCGRect:[layout boundingRectForGlyphRange:part inTextContainer:container]]];
        }];
    }
    CGRect bounds = CGRectNull;
    for (NSValue *each in segments) bounds = CGRectUnion(bounds, each.CGRectValue);
    _bounds = CGRectIsNull(bounds) ? CGRectZero : bounds;
    CGPoint origin = _bounds.origin;
    CGRect (^placed)(CGRect) = ^CGRect(CGRect rect) { return CGRectOffset(rect, -origin.x, -origin.y); };
    _firstLineRect = _bodyRect = _lastLineRect = CGRectZero;
    if (segments.count == 1) {
        _bodyRect = placed(segments[0].CGRectValue);
    } else if (segments.count > 1) {
        _firstLineRect = placed(segments.firstObject.CGRectValue);
        _lastLineRect = placed(segments.lastObject.CGRectValue);
        CGRect body = CGRectNull;
        for (NSUInteger index = 1; index + 1 < segments.count; index++) body = CGRectUnion(body, segments[index].CGRectValue);
        if (!CGRectIsNull(body)) {
            _bodyRect = placed(body);
            // QUIRK: unified rectangles reach one point into the middle lines; observed on Mac Catalyst 27.0,
            // pinned by TextInputTests.
            if (unify) {
                _firstLineRect.size.height += 1;
                _lastLineRect.origin.y -= 1;
                _lastLineRect.size.height += 1;
            }
        }
    }
}

- (NSLayoutManager *)layoutManager {
    return _layoutManager;
}

- (CGRect)firstLineRect {
    return _firstLineRect;
}

- (CGRect)bodyRect {
    return _bodyRect;
}

- (CGRect)lastLineRect {
    return _lastLineRect;
}

/// The text drawn on a clear picture the size of its rectangles, rounded up to whole pixels.
- (UIImage *)image {
    if (_image != nil) return _image;
    if (CGRectIsEmpty(_bounds)) return (_image = [[UIImage alloc] init]);
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat preferredFormat];
    format.opaque = NO;
    CGFloat scale = format.scale > 0 ? format.scale : 1;
    CGSize size = CGSizeMake(ceil(_bounds.size.width * scale) / scale, ceil(_bounds.size.height * scale) / scale);
    NSLayoutManager *layout = _layoutManager;
    NSRange glyphs = _glyphRange;
    CGPoint origin = CGPointMake(-_bounds.origin.x, -_bounds.origin.y);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size format:format];
    _image = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        [layout drawGlyphsForGlyphRange:glyphs atPoint:origin];
    }];
    return _image;
}

- (void)adjustFirstLineRect:(CGRect *)firstLineRect bodyRect:(CGRect *)bodyRect lastLineRect:(CGRect *)lastLineRect textOrigin:(CGPoint)origin {
}

@end
