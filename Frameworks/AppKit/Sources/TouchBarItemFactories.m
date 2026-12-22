#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Written in Objective-C so that each factory makes an instance of the
// class it is sent to, and Swift sees the factories as initializers.

NS_ASSUME_NONNULL_BEGIN

/// The widths of a slider item's accessories, in points.
const NSSliderAccessoryWidth NSSliderAccessoryWidthDefault = 36;
const NSSliderAccessoryWidth NSSliderAccessoryWidthWide = 72;

@implementation NSButtonTouchBarItem (NSButtonTouchBarItemFactories)

+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier title:(NSString *)title target:(nullable id)target action:(nullable SEL)action {
    NSButtonTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    item.title = title;
    item.target = target;
    item.action = action;
    return item;
}

+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier image:(NSImage *)image target:(nullable id)target action:(nullable SEL)action {
    NSButtonTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    item.image = image;
    item.target = target;
    item.action = action;
    return item;
}

+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier title:(NSString *)title image:(NSImage *)image target:(nullable id)target action:(nullable SEL)action {
    NSButtonTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    item.title = title;
    item.image = image;
    item.target = target;
    item.action = action;
    return item;
}

@end

/// The kinds of colour picker button, as NSColorPickerTouchBarItem.swift
/// numbers them.
@interface NSColorPickerTouchBarItem (AppKitButtonKind)
- (void)_setButtonKind:(NSInteger)kind image:(nullable NSImage *)image;
@end

@implementation NSColorPickerTouchBarItem (NSColorPickerTouchBarItemFactories)

+ (instancetype)colorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier {
    return [[self alloc] initWithIdentifier:identifier];
}

+ (instancetype)textColorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier {
    NSColorPickerTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    [item _setButtonKind:1 image:nil];
    return item;
}

+ (instancetype)strokeColorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier {
    NSColorPickerTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    [item _setButtonKind:2 image:nil];
    return item;
}

+ (instancetype)colorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier buttonImage:(NSImage *)image {
    NSColorPickerTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    [item _setButtonKind:3 image:image];
    return item;
}

@end

@implementation NSPickerTouchBarItem (NSPickerTouchBarItemFactories)

+ (instancetype)pickerTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier labels:(NSArray<NSString *> *)labels selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action {
    NSPickerTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    item.numberOfOptions = (NSInteger)labels.count;
    [labels enumerateObjectsUsingBlock:^(NSString *label, NSUInteger index, BOOL *stop) {
        [item setLabel:label atIndex:(NSInteger)index];
    }];
    item.selectionMode = selectionMode;
    item.target = target;
    item.action = action;
    return item;
}

+ (instancetype)pickerTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier images:(NSArray<NSImage *> *)images selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action {
    NSPickerTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    item.numberOfOptions = (NSInteger)images.count;
    [images enumerateObjectsUsingBlock:^(NSImage *image, NSUInteger index, BOOL *stop) {
        [item setImage:image atIndex:(NSInteger)index];
    }];
    item.selectionMode = selectionMode;
    item.target = target;
    item.action = action;
    return item;
}

@end

/// How a stepper item shows its value, as NSStepperTouchBarItem.swift
/// keeps it.
@interface NSStepperTouchBarItem (AppKitValueDisplay)
- (void)_setFormatter:(nullable NSFormatter *)formatter drawingHandler:(nullable void (^)(NSRect rect, double value))drawingHandler;
@end

@implementation NSStepperTouchBarItem (NSStepperTouchBarItemFactories)

+ (instancetype)stepperTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier formatter:(NSFormatter *)formatter {
    NSStepperTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    [item _setFormatter:formatter drawingHandler:nil];
    return item;
}

+ (instancetype)stepperTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier drawingHandler:(void (^)(NSRect rect, double value))drawingHandler {
    NSStepperTouchBarItem *item = [[self alloc] initWithIdentifier:identifier];
    [item _setFormatter:nil drawingHandler:drawingHandler];
    return item;
}

@end

@implementation NSScrubberLayoutAttributes (NSScrubberLayoutAttributesFactories)

+ (instancetype)layoutAttributesForItemAtIndex:(NSInteger)index {
    NSScrubberLayoutAttributes *attributes = [[self alloc] init];
    attributes.itemIndex = index;
    return attributes;
}

@end

NS_ASSUME_NONNULL_END

#endif
