#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <float.h>
#import <objc/runtime.h>

// Private views, cells, items and colors that programs look up by name or
// subclass. They are Objective-C classes so that their symbols are exported;
// what they compute is in PrivateClassSupport.swift. Their names, methods and
// defaults were observed on macOS 27.0 through the runtime and by calling
// them, and are pinned by PrivateClassTests.

@interface _AppKitTableStyleSupport : NSObject
+ (NSDictionary<NSString *, NSNumber *> *)valuesForEffectiveStyle:(NSInteger)style newerLook:(BOOL)newer;
+ (BOOL)usesUniformInsets:(NSInteger)style;
+ (NSArray<NSString *> *)namesOfEffectiveStyle:(NSInteger)style;
+ (NSInteger)tableViewStyleForEffectiveStyle:(NSInteger)style;
@end

@interface _AppKitPopoverSupport : NSObject
+ (void)drawInRect:(NSRect)rect edge:(NSUInteger)edge tip:(CGFloat)tip dark:(BOOL)dark;
@end

@interface _AppKitToolbarSupport : NSObject
- (void)arrangeToolbar:(NSToolbar *)toolbar inView:(NSView *)view;
- (void)drawToolbar:(NSToolbar *)toolbar inView:(NSView *)view;
- (BOOL)pressAtPoint:(NSPoint)point inView:(NSView *)view;
- (void)releaseAtPoint:(NSPoint)point inView:(NSView *)view toolbar:(NSToolbar *)toolbar;
@end

// MARK: - Toolbar spaces

/// Raises for an identifier other than the class's own.
static void CheckSpaceIdentifier(Class cls, NSString *identifier, NSString *own) {
    if ([identifier isEqualToString:own]) return;
    [NSException raise:NSInternalInconsistencyException
                format:@"%@ takes no identifier but its own, %@", NSStringFromClass(cls), own];
}

/// The standard gap of a toolbar.
@interface NSToolbarSpaceItem : NSToolbarItem
+ (NSString *)itemIdentifier;
@end

@implementation NSToolbarSpaceItem
+ (NSString *)itemIdentifier { return NSToolbarSpaceItemIdentifier; }
- (instancetype)init { return [self initWithItemIdentifier:[[self class] itemIdentifier]]; }
// QUIRK: another identifier raises NSInternalInconsistencyException; observed on
// macOS 27.0, pinned by PrivateClassTests.
- (instancetype)initWithItemIdentifier:(NSToolbarItemIdentifier)identifier {
    CheckSpaceIdentifier([self class], identifier, [[self class] itemIdentifier]);
    if ((self = [super initWithItemIdentifier:identifier])) self.paletteLabel = @"Space";
    return self;
}
- (NSSize)minSize { return NSMakeSize(8, 24); }
- (NSSize)maxSize { return NSMakeSize(8, 24); }
- (BOOL)isSpace { return YES; }
- (BOOL)isBordered { return NO; }
- (BOOL)allowsDuplicatesInToolbar { return YES; }
@end

/// The gap that takes the room other items leave.
@interface NSToolbarFlexibleSpaceItem : NSToolbarItem
+ (NSString *)itemIdentifier;
@end

@implementation NSToolbarFlexibleSpaceItem
+ (NSString *)itemIdentifier { return NSToolbarFlexibleSpaceItemIdentifier; }
- (instancetype)init { return [self initWithItemIdentifier:[[self class] itemIdentifier]]; }
- (instancetype)initWithItemIdentifier:(NSToolbarItemIdentifier)identifier {
    CheckSpaceIdentifier([self class], identifier, [[self class] itemIdentifier]);
    if ((self = [super initWithItemIdentifier:identifier])) self.paletteLabel = @"Flexible Space";
    return self;
}
- (NSSize)minSize { return NSMakeSize(8, 24); }
- (NSSize)maxSize { return NSMakeSize(20000, 24); }
- (BOOL)isSpace { return YES; }
- (BOOL)isBordered { return NO; }
- (BOOL)allowsDuplicatesInToolbar { return YES; }
@end

// MARK: - Toolbar view

/// The strip that shows a toolbar's items.
@interface NSToolbarView : NSView
@property (nonatomic, weak) NSToolbar *toolbar;
+ (instancetype)newViewForToolbar:(NSToolbar *)toolbar inWindow:(NSWindow *)window;
@end

@implementation NSToolbarView {
    _AppKitToolbarSupport *_support;
}
+ (instancetype)newViewForToolbar:(NSToolbar *)toolbar inWindow:(NSWindow *)window {
    CGFloat width = window == nil ? 0 : NSWidth([window contentRectForFrameRect:window.frame]);
    NSToolbarView *view = [[self alloc] initWithFrame:NSMakeRect(0, 0, width, 38)];
    view.toolbar = toolbar;
    return view;
}
- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) _support = [[_AppKitToolbarSupport alloc] init];
    return self;
}
- (BOOL)isFlipped { return YES; }
- (void)setToolbar:(NSToolbar *)toolbar {
    _toolbar = toolbar;
    [_support arrangeToolbar:toolbar inView:self];
}
- (void)setFrameSize:(NSSize)size {
    [super setFrameSize:size];
    [_support arrangeToolbar:_toolbar inView:self];
}
- (void)layout {
    [super layout];
    [_support arrangeToolbar:_toolbar inView:self];
}
- (void)drawRect:(NSRect)rect { [_support drawToolbar:_toolbar inView:self]; }
- (void)mouseDown:(NSEvent *)event {
    if (![_support pressAtPoint:[self convertPoint:event.locationInWindow fromView:nil] inView:self]) [super mouseDown:event];
}
- (void)mouseUp:(NSEvent *)event {
    [_support releaseAtPoint:[self convertPoint:event.locationInWindow fromView:nil] inView:self toolbar:_toolbar];
}
@end

// MARK: - Popovers

/// What a popover is drawn on: round corners, and an arrow on one edge.
@interface NSPopoverFrame : NSVisualEffectView
@property (nonatomic) NSRectEdge anchorEdge;
@property (nonatomic) NSPoint anchorPoint;
@property (nonatomic, copy) NSString *title;
@end

@implementation NSPopoverFrame
- (void)setAnchorEdge:(NSRectEdge)edge {
    _anchorEdge = edge;
    self.needsDisplay = YES;
}
- (void)setAnchorPoint:(NSPoint)point {
    _anchorPoint = point;
    self.needsDisplay = YES;
}
- (BOOL)isOpaque { return NO; }
- (void)drawRect:(NSRect)rect {
    BOOL upright = _anchorEdge == NSRectEdgeMinY || _anchorEdge == NSRectEdgeMaxY;
    NSAppearanceName name = [self.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    [_AppKitPopoverSupport drawInRect:self.bounds
                                 edge:_anchorEdge
                                  tip:upright ? _anchorPoint.x : _anchorPoint.y
                                 dark:[name isEqualToString:NSAppearanceNameDarkAqua]];
}
@end

/// The window a popover's content shows in.
@interface _NSPopoverWindow : NSPanel
@property (nonatomic, weak, setter=set_popover:) NSPopover *_popover;
@end

@implementation _NSPopoverWindow
@synthesize _popover = _shownPopover;
- (BOOL)canBecomeKeyWindow { return YES; }
- (BOOL)canBecomeMainWindow { return NO; }
/// Closes the popover, if its delegate agrees.
- (void)performClose:(id)sender {
    if (_shownPopover != nil) [_shownPopover performClose:sender];
    else [super performClose:sender];
}
- (void)cancelOperation:(id)sender { [self performClose:sender]; }
@end

// MARK: - Glass and colors

/// A glass effect view under its older name.
@interface NSGlassView : NSGlassEffectView
@end
@implementation NSGlassView
@end

@interface NSColor (AppKitComponents)
- (instancetype)initCompatWithColorSpace:(NSColorSpace *)space components:(const CGFloat *)components count:(NSInteger)count;
@end

/// A color given by components in a color space.
@interface NSColorSpaceColor : NSColor
+ (NSColor *)newWithColorSpace:(NSColorSpace *)space components:(const CGFloat *)components count:(int)count;
@end
@implementation NSColorSpaceColor
+ (NSColor *)newWithColorSpace:(NSColorSpace *)space components:(const CGFloat *)components count:(int)count {
    return [[self alloc] initCompatWithColorSpace:space components:components count:count];
}
- (Class)classForCoder { return [NSColor class]; }
@end

// MARK: - Table parts

/// The measurements a table view style gives.
@interface NSTableViewStyleData : NSObject <NSCopying>
@property (nonatomic) NSInteger effectiveStyle;
@property (nonatomic) NSInteger rowSizeStyle;
@property (nonatomic) BOOL wantsSolariumAppearance;
@property (nonatomic) BOOL wantsUniformInsetsForSingleColumn;
@property (nonatomic) NSInteger selectionMaterial;
@property (nonatomic) CGFloat rowHeight, headerHeight, groupRowHeight, cornerRadius, bottomPadding, topPadding;
@property (nonatomic) CGFloat rowContentInset, rowContentPadding, rowBackgroundInset, indentationPerLevel, intergroupSpacing;
@property (nonatomic) CGFloat disclosureButtonWidth, disclosureButtonLeadingSpacing, disclosureButtonTrailingSpacing;
@property (nonatomic) CGFloat rowActionButtonSpacing, rowActionButtonCornerRadius, rowActionsGroupSpacing;
@property (nonatomic) NSSize intercellSpacing;
@property (nonatomic, readonly) NSInteger tableViewStyle;
@property (nonatomic, readonly) BOOL isSourceList, hasInsetContent, hasPaddedContent;
+ (instancetype)defaultStyleData;
- (instancetype)initWithEffectiveStyle:(NSInteger)style;
- (instancetype)initWithEffectiveStyle:(NSInteger)style rowSizeStyle:(NSInteger)rowSize;
- (instancetype)initWithEffectiveStyle:(NSInteger)style wantsSolariumAppearance:(BOOL)newer;
- (instancetype)initWithEffectiveStyle:(NSInteger)style rowSizeStyle:(NSInteger)rowSize wantsSolariumAppearance:(BOOL)newer;
@end

@implementation NSTableViewStyleData
+ (instancetype)defaultStyleData {
    static NSTableViewStyleData *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[NSTableViewStyleData alloc] initWithEffectiveStyle:3]; });
    return shared;
}
// QUIRK: data made without a style has every measurement zero; observed on
// macOS 27.0, pinned by PrivateClassTests.
- (instancetype)init { return [super init]; }
- (instancetype)initWithEffectiveStyle:(NSInteger)style { return [self initWithEffectiveStyle:style rowSizeStyle:0]; }
- (instancetype)initWithEffectiveStyle:(NSInteger)style rowSizeStyle:(NSInteger)rowSize {
    return [self initWithEffectiveStyle:style rowSizeStyle:rowSize wantsSolariumAppearance:NO];
}
- (instancetype)initWithEffectiveStyle:(NSInteger)style wantsSolariumAppearance:(BOOL)newer {
    return [self initWithEffectiveStyle:style rowSizeStyle:0 wantsSolariumAppearance:newer];
}
- (instancetype)initWithEffectiveStyle:(NSInteger)style rowSizeStyle:(NSInteger)rowSize wantsSolariumAppearance:(BOOL)newer {
    if ((self = [super init])) {
        _effectiveStyle = style;
        _rowSizeStyle = rowSize;
        _wantsSolariumAppearance = newer;
        [self takeStyle];
    }
    return self;
}
/// Goes back to the measurements of the style.
- (void)takeStyle {
    [self setValuesForKeysWithDictionary:[_AppKitTableStyleSupport valuesForEffectiveStyle:_effectiveStyle newerLook:_wantsSolariumAppearance]];
    _wantsUniformInsetsForSingleColumn = [_AppKitTableStyleSupport usesUniformInsets:_effectiveStyle];
}
- (void)setIntercellWidth:(CGFloat)width { _intercellSpacing.width = width; }
- (void)setIntercellHeight:(CGFloat)height { _intercellSpacing.height = height; }
// QUIRK: changing the style or the look sets every measurement anew; observed on
// macOS 27.0, pinned by PrivateClassTests. Going to no style (0) raises.
- (void)setEffectiveStyle:(NSInteger)style {
    if (style == 0) [NSException raise:NSInternalInconsistencyException format:@"A table has no style 0."];
    _effectiveStyle = style;
    [self takeStyle];
}
- (void)setWantsSolariumAppearance:(BOOL)newer {
    _wantsSolariumAppearance = newer;
    [self takeStyle];
}
- (NSString *)description {
    NSArray<NSString *> *names = [_AppKitTableStyleSupport namesOfEffectiveStyle:_effectiveStyle];
    return [NSString stringWithFormat:@"<%@: %p> style: %@ (table: %@)", self.className, self, names[0], names[1]];
}
- (NSInteger)tableViewStyle { return [_AppKitTableStyleSupport tableViewStyleForEffectiveStyle:_effectiveStyle]; }
- (BOOL)isSourceList { return _effectiveStyle == 5; }
- (BOOL)hasInsetContent { return _rowContentInset > 0; }
- (BOOL)hasPaddedContent { return _rowContentPadding > 0; }
// QUIRK: a copy keeps the measurements but not the newer look; observed on
// macOS 27.0, pinned by PrivateClassTests.
- (id)copyWithZone:(NSZone *)zone {
    NSTableViewStyleData *copy = [[[self class] allocWithZone:zone] initWithEffectiveStyle:_effectiveStyle rowSizeStyle:_rowSizeStyle];
    for (NSString *key in [_AppKitTableStyleSupport valuesForEffectiveStyle:_effectiveStyle newerLook:NO]) {
        if (![key hasPrefix:@"intercell"]) [copy setValue:[self valueForKey:key] forKey:key];
    }
    copy.intercellSpacing = _intercellSpacing;
    copy.wantsUniformInsetsForSingleColumn = _wantsUniformInsetsForSingleColumn;
    return copy;
}
@end

/// The measurements a table uses.
@interface NSTableView (StyleData)
@property (nullable, setter=_setStyleData:) NSTableViewStyleData *_styleData;
@end

static char StyleDataKey;

@implementation NSTableView (StyleData)
// QUIRK: a table has measurements before any are set, and none after nil is
// set. Observed on macOS 27.0.1, pinned by PrivateMemberTests.
- (NSTableViewStyleData *)_styleData {
    id data = objc_getAssociatedObject(self, &StyleDataKey);
    return data == NSNull.null ? nil : data ?: [NSTableViewStyleData defaultStyleData];
}
- (void)_setStyleData:(NSTableViewStyleData *)data {
    objc_setAssociatedObject(self, &StyleDataKey, data ?: (id)NSNull.null, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.needsLayout = YES;
    self.needsDisplay = YES;
}
@end

/// A text field cell with an image before its text.
@interface NSImageTextFieldCell : NSTextFieldCell
@property (nonatomic, strong) NSImage *image;
@property (nonatomic) NSInteger rowSizeStyle;
@property (nonatomic) NSRect outlineCellFrame;
@property (nonatomic, readonly) CGFloat imageSize;
@end

@implementation NSImageTextFieldCell {
    NSImage *_leadingImage;
}
@dynamic image;
- (instancetype)init {
    if ((self = [super initTextCell:@""])) _rowSizeStyle = NSTableViewRowSizeStyleSmall;
    return self;
}
- (instancetype)initTextCell:(NSString *)string {
    if ((self = [super initTextCell:string])) _rowSizeStyle = NSTableViewRowSizeStyleSmall;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _rowSizeStyle = NSTableViewRowSizeStyleSmall;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    NSImageTextFieldCell *copy = [super copyWithZone:zone];
    copy.image = _leadingImage;
    copy.rowSizeStyle = _rowSizeStyle;
    return copy;
}
- (NSImage *)image { return _leadingImage; }
- (void)setImage:(NSImage *)image { _leadingImage = image; }
/// The side of the image's square: 16, 20 or 24 for small, medium and large rows.
- (CGFloat)imageSize { return 12 + 4 * MAX(1, MIN(3, _rowSizeStyle)); }
/// The image's square, 3 points in and in the middle of the height.
- (NSRect)imageRectForBounds:(NSRect)bounds {
    if (_leadingImage == nil) return NSZeroRect;
    CGFloat side = self.imageSize;
    return NSMakeRect(NSMinX(bounds) + 3, NSMinY(bounds) + ceil((NSHeight(bounds) - side) / 2), side, side);
}
/// The text's rectangle, 4 points after the image.
- (NSRect)titleRectForBounds:(NSRect)bounds {
    if (_leadingImage == nil) return bounds;
    CGFloat shift = 3 + self.imageSize + 4;
    return NSMakeRect(NSMinX(bounds) + shift, NSMinY(bounds), MAX(0, NSWidth(bounds) - shift), NSHeight(bounds));
}
- (void)drawInteriorWithFrame:(NSRect)frame inView:(NSView *)view {
    if (_leadingImage != nil) {
        [_leadingImage drawInRect:[self imageRectForBounds:frame] fromRect:NSZeroRect operation:NSCompositingOperationSourceOver
                         fraction:self.isEnabled ? 1 : 0.5 respectFlipped:YES hints:nil];
    }
    [super drawInteriorWithFrame:[self titleRectForBounds:frame] inView:view];
}
- (void)editWithFrame:(NSRect)frame inView:(NSView *)view editor:(NSText *)editor delegate:(id)delegate event:(NSEvent *)event {
    [super editWithFrame:[self titleRectForBounds:frame] inView:view editor:editor delegate:delegate event:event];
}
- (void)selectWithFrame:(NSRect)frame inView:(NSView *)view editor:(NSText *)editor delegate:(id)delegate start:(NSInteger)start length:(NSInteger)length {
    [super selectWithFrame:[self titleRectForBounds:frame] inView:view editor:editor delegate:delegate start:start length:length];
}
@end
// MARK: - Hosting a view laid out by constraints

/// A view that holds another, for a program that lays out its own views by
/// frame. The held view fills it and its alignment insets are the held view's.
// QUIRK: it starts with the held view's size, the size that fits leaves the
// insets out and sizeToFit adds them, and it has no intrinsic size. Observed on
// macOS 27.0.1 by hosting a label, pinned by PrivateMemberTests.
@interface _NSConstraintBasedLayoutHostingView : NSView
@property (nonatomic, strong, nullable) NSView *hostedView;
- (instancetype)initWithHostedView:(nullable NSView *)view;
- (NSSize)sizeThatFits:(NSSize)size;
- (void)_layoutMetricsInvalidatedForHostedView;
@end

@implementation _NSConstraintBasedLayoutHostingView
+ (BOOL)requiresConstraintBasedLayout { return YES; }
- (instancetype)initWithHostedView:(NSView *)view {
    if ((self = [super initWithFrame:(NSRect){NSZeroPoint, view.frame.size}])) self.hostedView = view;
    return self;
}
- (void)setHostedView:(NSView *)view {
    if (_hostedView == view) return;
    NSView *old = _hostedView;
    _hostedView = view;
    [old removeFromSuperview];
    if (view) [self addSubview:view];
    [self _layoutMetricsInvalidatedForHostedView];
}
- (void)willRemoveSubview:(NSView *)subview {
    [super willRemoveSubview:subview];
    if (subview == _hostedView) _hostedView = nil;
}
- (void)layout {
    [super layout];
    if (_hostedView) _hostedView.frame = self.bounds;
}
- (NSSize)fittingSize { return _hostedView ? _hostedView.fittingSize : super.fittingSize; }
- (NSEdgeInsets)alignmentRectInsets { return _hostedView ? _hostedView.alignmentRectInsets : super.alignmentRectInsets; }
- (NSSize)sizeThatFits:(NSSize)size { return [self alignmentRectForFrame:(NSRect){NSZeroPoint, self.fittingSize}].size; }
- (void)sizeToFit { [self setFrameSize:[self frameForAlignmentRect:(NSRect){NSZeroPoint, [self sizeThatFits:self.frame.size]}].size]; }
- (void)_layoutMetricsInvalidatedForHostedView {
    self.needsUpdateConstraints = YES;
    self.needsLayout = YES;
    [self invalidateIntrinsicContentSize];
}
- (void)_intrinsicContentSizeInvalidatedForChildView:(NSView *)view { [self _layoutMetricsInvalidatedForHostedView]; }
@end
#endif
