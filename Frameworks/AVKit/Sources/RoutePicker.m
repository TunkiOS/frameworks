#import <AVKit/AVKit.h>

// There is nowhere else for sound and video to go: the button's list is empty, so it ends as soon as it begins.

#if TARGET_OS_OSX

@implementation AVRoutePickerView {
    NSButton *_button;
    NSMutableDictionary<NSNumber *, NSColor *> *_colors;
}

- (void)setUp {
    _colors = [NSMutableDictionary dictionary];
    _button = [[NSButton alloc] initWithFrame:self.bounds];
    _button.title = @"";
    _button.image = [NSImage imageWithSystemSymbolName:@"airplay.video" accessibilityDescription:@"AirPlay"];
    _button.bezelStyle = NSBezelStyleRounded;
    _button.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    _button.target = self;
    _button.action = @selector(showRoutes);
    [self addSubview:_button];
    [self updateColor];
}

- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) [self setUp];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self setUp];
    return self;
}

- (NSSize)intrinsicContentSize { return _button.intrinsicContentSize; }

- (void)showRoutes {
    id<AVRoutePickerViewDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(routePickerViewWillBeginPresentingRoutes:)]) [delegate routePickerViewWillBeginPresentingRoutes:self];
    if ([delegate respondsToSelector:@selector(routePickerViewDidEndPresentingRoutes:)]) [delegate routePickerViewDidEndPresentingRoutes:self];
}

- (BOOL)isRoutePickerButtonBordered { return _button.bordered; }
- (void)setRoutePickerButtonBordered:(BOOL)bordered { _button.bordered = bordered; }

- (NSColor *)routePickerButtonColorForState:(AVRoutePickerViewButtonState)state {
    NSColor *color = _colors[@(state)];
    if (color) return color;
    switch (state) {
    case AVRoutePickerViewButtonStateNormal:
    case AVRoutePickerViewButtonStateNormalHighlighted: return NSColor.controlTextColor;
    case AVRoutePickerViewButtonStateActive:
    case AVRoutePickerViewButtonStateActiveHighlighted: return NSColor.systemBlueColor;
    }
    return (NSColor *_Nonnull)nil;
}

- (void)setRoutePickerButtonColor:(NSColor *)color forState:(AVRoutePickerViewButtonState)state {
    _colors[@(state)] = color;
    [self updateColor];
}

- (void)updateColor { _button.contentTintColor = _colors[@(AVRoutePickerViewButtonStateNormal)]; }

@end

#else

@implementation AVRoutePickerView {
    UIButton *_button;
}

- (void)setUp {
    _button = [UIButton buttonWithType:UIButtonTypeSystem];
    [_button setImage:[UIImage systemImageNamed:@"airplay.video"] forState:UIControlStateNormal];
    _button.accessibilityLabel = @"AirPlay";
    _button.frame = self.bounds;
    _button.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [_button addTarget:self action:@selector(showRoutes) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_button];
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) [self setUp];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self setUp];
    return self;
}

- (void)showRoutes {
    id<AVRoutePickerViewDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(routePickerViewWillBeginPresentingRoutes:)]) [delegate routePickerViewWillBeginPresentingRoutes:self];
    if ([delegate respondsToSelector:@selector(routePickerViewDidEndPresentingRoutes:)]) [delegate routePickerViewDidEndPresentingRoutes:self];
}

@synthesize activeTintColor = _activeTintColor;
- (UIColor *)activeTintColor { return _activeTintColor ?: UIColor.systemBlueColor; }
- (void)setActiveTintColor:(UIColor *)color { _activeTintColor = color; }

@end

#endif
