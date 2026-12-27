#import <UIKit/UIKit.h>

// Gesture recognizers in archives. The SDK declares only the initializer that reads one, and the system's
// recognizers say they conform to NSSecureCoding and write themselves too, so ours do.
//
// QUIRK: an archive keeps a recognizer's settings, those at their defaults left out but for the touch and scroll
// types, an edge pan's edges and the exclusive touch type, and leaves out its targets, delegate, name, view and
// progress (a pinch's scale, a rotation's angle). Observed by archiving every kind of recognizer on Mac Catalyst
// 27.0, pinned by runGestureArchivingTests. The names of the keys are the system's.

@interface UIGestureRecognizer (Archiving) <NSSecureCoding>
@end

/// What taps and long presses keep of the taps they count: an object of its own in the archive, under a name of the
/// system's.
__attribute__((visibility("hidden")))
@interface UIKitTapCount : NSObject <NSSecureCoding>
@property (nonatomic) NSUInteger taps;
@property (nonatomic) NSUInteger touches;
@property (nonatomic) UIEventButtonMask buttons;
@end

@implementation UIKitTapCount

+ (BOOL)supportsSecureCoding { return YES; }

/// Gives the class the name archives have for it.
+ (void)initialize {
    if (self != UIKitTapCount.class) return;
    [NSKeyedArchiver setClassName:@"UITapRecognizer" forClass:self];
    [NSKeyedUnarchiver setClass:self forClassName:@"UITapRecognizer"];
}

- (instancetype)initWithTaps:(NSUInteger)taps touches:(NSUInteger)touches buttons:(UIEventButtonMask)buttons {
    if ((self = [super init])) {
        _taps = taps;
        _touches = touches;
        _buttons = buttons;
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:0.5 forKey:@"UITapRecognizer.maximumIntervalBetweenSuccessiveTaps"];
    if (_taps != 1) [coder encodeInteger:_taps forKey:@"UITapRecognizer.numberOfTapsRequired"];
    if (_touches != 1) [coder encodeInteger:_touches forKey:@"UITapRecognizer.numberOfTouchesRequired"];
    if (_buttons != UIEventButtonMaskPrimary) [coder encodeInteger:_buttons forKey:@"UITapRecognizer.buttonMaskRequired"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSUInteger (^number)(NSString *) = ^NSUInteger(NSString *key) {
        return [coder containsValueForKey:key] ? [coder decodeIntegerForKey:key] : 1;
    };
    return [self initWithTaps:number(@"UITapRecognizer.numberOfTapsRequired")
                      touches:number(@"UITapRecognizer.numberOfTouchesRequired")
                      buttons:number(@"UITapRecognizer.buttonMaskRequired")];
}

/// What the archive keeps under a key, or nil. It is asked for by the class above, so that the class has its name.
+ (instancetype)countInCoder:(NSCoder *)coder forKey:(NSString *)key {
    return [coder decodeObjectOfClass:self forKey:key];
}

@end

@implementation UIGestureRecognizer (Archiving)

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    if (!self.enabled) [coder encodeBool:YES forKey:@"UIGestureRecognizer.disabled"];
    if (!self.cancelsTouchesInView) [coder encodeBool:NO forKey:@"UIGestureRecognizer.cancelsTouchesInView"];
    if (self.delaysTouchesBegan) [coder encodeBool:YES forKey:@"UIGestureRecognizer.delaysTouchesBegan"];
    if (!self.delaysTouchesEnded) [coder encodeBool:NO forKey:@"UIGestureRecognizer.delaysTouchesEnded"];
    NSInteger types = 0;
    for (NSNumber *type in self.allowedTouchTypes) types |= (NSInteger)1 << type.integerValue;
    [coder encodeInteger:types forKey:@"UIGestureRecognizer.allowedTouchTypes"];
    if (self.allowedPressTypes.count > 0) [coder encodeObject:self.allowedPressTypes forKey:@"UIGestureRecognizer.allowedPressTypes"];
    [coder encodeBool:self.requiresExclusiveTouchType forKey:@"UIGestureRecognizer.requiresExclusiveTouchType"];
}

@end

@implementation UITapGestureRecognizer (Archiving)

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:[[UIKitTapCount alloc] initWithTaps:self.numberOfTapsRequired touches:self.numberOfTouchesRequired buttons:self.buttonMaskRequired]
                 forKey:@"UITapGestureRecognizer._imp"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        UIKitTapCount *count = [UIKitTapCount countInCoder:coder forKey:@"UITapGestureRecognizer._imp"];
        if (count) {
            self.numberOfTapsRequired = count.taps;
            self.numberOfTouchesRequired = count.touches;
            self.buttonMaskRequired = count.buttons;
        }
    }
    return self;
}

@end

@implementation UILongPressGestureRecognizer (Archiving)

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:[[UIKitTapCount alloc] initWithTaps:self.numberOfTapsRequired touches:self.numberOfTouchesRequired buttons:UIEventButtonMaskPrimary]
                 forKey:@"UILongPressGestureRecognizer._imp"];
    if (self.minimumPressDuration != 0.5) [coder encodeDouble:self.minimumPressDuration forKey:@"UILongPressGestureRecognizer.minimumPressDuration"];
    if (self.allowableMovement != 10) [coder encodeDouble:self.allowableMovement forKey:@"UILongPressGestureRecognizer.allowableMovement"];
    if (self.numberOfTouchesRequired != 1) [coder encodeInteger:self.numberOfTouchesRequired forKey:@"UILongPressGestureRecognizer.numberOfTouchesRequired"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        UIKitTapCount *count = [UIKitTapCount countInCoder:coder forKey:@"UILongPressGestureRecognizer._imp"];
        if (count) self.numberOfTapsRequired = count.taps;
        if ([coder containsValueForKey:@"UILongPressGestureRecognizer.minimumPressDuration"]) {
            self.minimumPressDuration = [coder decodeDoubleForKey:@"UILongPressGestureRecognizer.minimumPressDuration"];
        }
        if ([coder containsValueForKey:@"UILongPressGestureRecognizer.allowableMovement"]) {
            self.allowableMovement = [coder decodeDoubleForKey:@"UILongPressGestureRecognizer.allowableMovement"];
        }
        if ([coder containsValueForKey:@"UILongPressGestureRecognizer.numberOfTouchesRequired"]) {
            self.numberOfTouchesRequired = [coder decodeIntegerForKey:@"UILongPressGestureRecognizer.numberOfTouchesRequired"];
        }
    }
    return self;
}

@end

@implementation UIPanGestureRecognizer (Archiving)

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    if (self.minimumNumberOfTouches != 1) [coder encodeInteger:self.minimumNumberOfTouches forKey:@"UIPanGestureRecognizer.minimumNumberOfTouches"];
    if (self.maximumNumberOfTouches != UINT_MAX) [coder encodeInteger:self.maximumNumberOfTouches forKey:@"UIPanGestureRecognizer.maximumNumberOfTouches"];
    [coder encodeInteger:self.allowedScrollTypesMask forKey:@"UIPanGestureRecognizer.allowedScrollTypesMask"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        if ([coder containsValueForKey:@"UIPanGestureRecognizer.minimumNumberOfTouches"]) {
            self.minimumNumberOfTouches = [coder decodeIntegerForKey:@"UIPanGestureRecognizer.minimumNumberOfTouches"];
        }
        if ([coder containsValueForKey:@"UIPanGestureRecognizer.maximumNumberOfTouches"]) {
            self.maximumNumberOfTouches = [coder decodeIntegerForKey:@"UIPanGestureRecognizer.maximumNumberOfTouches"];
        }
        if ([coder containsValueForKey:@"UIPanGestureRecognizer.allowedScrollTypesMask"]) {
            self.allowedScrollTypesMask = [coder decodeIntegerForKey:@"UIPanGestureRecognizer.allowedScrollTypesMask"];
        }
    }
    return self;
}

@end

@implementation UIScreenEdgePanGestureRecognizer (Archiving)

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeInteger:self.edges forKey:@"UIScreenEdgePanGestureRecognizer.edges"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) self.edges = [coder decodeIntegerForKey:@"UIScreenEdgePanGestureRecognizer.edges"];
    return self;
}

@end

@implementation UISwipeGestureRecognizer (Archiving)

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    if (self.direction != UISwipeGestureRecognizerDirectionRight) [coder encodeInteger:self.direction forKey:@"UISwipeGestureRecognizer.direction"];
    if (self.numberOfTouchesRequired != 1) [coder encodeInteger:self.numberOfTouchesRequired forKey:@"UISwipeGestureRecognizer.numberOfTouchesRequired"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        if ([coder containsValueForKey:@"UISwipeGestureRecognizer.direction"]) {
            self.direction = [coder decodeIntegerForKey:@"UISwipeGestureRecognizer.direction"];
        }
        if ([coder containsValueForKey:@"UISwipeGestureRecognizer.numberOfTouchesRequired"]) {
            self.numberOfTouchesRequired = [coder decodeIntegerForKey:@"UISwipeGestureRecognizer.numberOfTouchesRequired"];
        }
    }
    return self;
}

@end
