#import <CoreAutoLayout/CoreAutoLayout.h>

// A constraint keeps what it is made with. Laying views out by constraints is AppKit's and UIKit's: a view
// of theirs holds the constraints added to it and reads each one's sides through the `_compat` members.
// What only a framework of views can do is asked of the views themselves, by selectors AppKit and UIKit
// implement on their view classes:
//
//   +_compatConstraintsWithVisualFormat:options:metrics:views:   reads a format in the visual language
//   +_compatSpacingFromItem:attribute:toItem:attribute:multiplier:
//                                                                 the system's space from one side to another, a
//                                                                 number of times over
//   -_compatConstraintChanged:                                    lays out again after a constant or a
//                                                                 priority of a held constraint changes
//
// and by the public ones (superview, owningView, addConstraint:, removeConstraint:).

NS_ASSUME_NONNULL_BEGIN

/// The attribute number of the distance between two anchors.
static const NSInteger CALDistance = NSIntegerMin;
/// The standard space between two views, in points, where their framework gives no other.
static const CGFloat CALSystemSpacing = 8;

/// What this framework asks of AppKit's and UIKit's views and guides.
@interface NSObject (CoreAutoLayoutItems)
+ (NSArray<NSLayoutConstraint *> *)_compatConstraintsWithVisualFormat:(NSString *)format options:(NSUInteger)opts metrics:(nullable NSDictionary<NSString *, id> *)metrics views:(NSDictionary<NSString *, id> *)views;
+ (CGFloat)_compatSpacingFromItem:(nullable id)item attribute:(NSInteger)attribute toItem:(nullable id)other attribute:(NSInteger)otherAttribute multiplier:(CGFloat)multiplier;
- (void)_compatConstraintChanged:(NSLayoutConstraint *)constraint;
- (nullable id)superview;
- (nullable id)owningView;
- (void)addConstraint:(NSLayoutConstraint *)constraint;
- (void)removeConstraint:(NSLayoutConstraint *)constraint;
@end

/// Whether an attribute is a length: a width, a height or a distance.
static BOOL CALIsSize(NSInteger attribute) { return attribute == 7 || attribute == 8 || attribute == CALDistance; }
/// Whether an attribute follows the direction of the text: leading, trailing and their margins.
static BOOL CALIsDirectional(NSInteger attribute) { return attribute == 5 || attribute == 6 || attribute == 17 || attribute == 18; }
/// Whether an attribute is a fixed side: left, right and their margins.
static BOOL CALIsSided(NSInteger attribute) { return attribute == 1 || attribute == 2 || attribute == 13 || attribute == 14; }

/// The view an item stands for: a view itself, or the view a guide belongs to.
static id _Nullable CALViewOfItem(id _Nullable item) {
    if ([item respondsToSelector:@selector(superview)]) return item;
    if ([item respondsToSelector:@selector(owningView)]) return [item owningView];
    return nil;
}

/// Adds the views one side of a constraint names, looking into the two anchors of a distance.
static void CALCollectViews(id _Nullable item, NSInteger attribute, NSMutableArray *views) {
    if (attribute == CALDistance && [item isKindOfClass:[NSArray class]]) {
        for (NSLayoutAnchor *anchor in (NSArray *)item) CALCollectViews(anchor._compatItem, anchor._compatAttribute, views);
        return;
    }
    id view = CALViewOfItem(item);
    if (view) [views addObject:view];
}

/// The closest view that is, or is above, both views.
static id _Nullable CALSharedAncestor(id first, id second) {
    NSMutableArray *chain = [NSMutableArray array];
    for (id view = first; view; view = [view superview]) [chain addObject:view];
    for (id view = second; view; view = [view superview]) {
        if ([chain indexOfObjectIdenticalTo:view] != NSNotFound) return view;
    }
    return nil;
}

/// An anchor for an item's attribute: the item's own where it has one under the attribute's name.
static NSLayoutAnchor *CALAnchor(id _Nullable item, NSInteger attribute) {
    static NSArray<NSString *> *names;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        names = @[@"", @"leftAnchor", @"rightAnchor", @"topAnchor", @"bottomAnchor", @"leadingAnchor", @"trailingAnchor", @"widthAnchor",
                  @"heightAnchor", @"centerXAnchor", @"centerYAnchor", @"lastBaselineAnchor", @"firstBaselineAnchor"];
    });
    if (attribute >= 1 && attribute < (NSInteger)names.count) {
        SEL getter = NSSelectorFromString(names[attribute]);
        if ([item respondsToSelector:getter]) {
            id own = [item valueForKey:names[attribute]];
            if ([own isKindOfClass:[NSLayoutAnchor class]]) return own;
        }
    }
    Class kind;
    switch (attribute) {
    case 7: case 8: case CALDistance: kind = [NSLayoutDimension class]; break;
    case 3: case 4: case 10: case 11: case 12: case 15: case 16: case 20: kind = [NSLayoutYAxisAnchor class]; break;
    default: kind = [NSLayoutXAxisAnchor class]; break;
    }
    return [kind _compatAnchorWithItem:item ?: [NSNull null] attribute:attribute];
}

@implementation NSLayoutConstraint {
    __weak id _firstObject;
    __weak id _secondObject;
    /// The two anchors of a distance, which the constraint keeps.
    NSArray *_Nullable _firstPair;
    NSArray *_Nullable _secondPair;
    NSInteger _firstNumber;
    NSInteger _secondNumber;
    NSInteger _relation;
    CGFloat _multiplier;
    CGFloat _constant;
    /// Whether the constant is a number of the system's spaces, and the number.
    BOOL _isSpaced;
    CGFloat _spaces;
    float _priority;
    BOOL _shouldBeArchived;
    NSString *_Nullable _identifier;
    NSLayoutAnchor *_Nullable _firstAnchor;
    NSLayoutAnchor *_Nullable _secondAnchor;
    __weak id _installedView;
}

/// Refuses a constraint that cannot be made.
static void CALRefuse(id _Nullable item, NSString *why) {
    [NSException raise:NSInvalidArgumentException format:@"NSLayoutConstraint for %@: %@", item, why];
}

// QUIRK: a constraint is refused, with NSInvalidArgumentException, when it has no first item, when a side
// has an item and no attribute, when a place (anything but a width, a height or a distance) would equal a
// constant (no second item, or a multiplier of 0), when a length is paired with a place, and when a
// leading or trailing attribute is paired with a left or right one. A constraint to a constant reports no
// second attribute and a multiplier of 1, whatever it was given. Observed on macOS 27.0 and Mac Catalyst
// 27.0 through +constraintWithItem:attribute:relatedBy:toItem:attribute:multiplier:constant:; pinned by
// ConstraintTests.
- (instancetype)initWithFirstItem:(nullable id)item1 attribute:(NSInteger)attr1 relation:(NSInteger)relation secondItem:(nullable id)item2 attribute:(NSInteger)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)constant {
    self = [super init];
    if (!self) return self;
    if (!item1) CALRefuse(nil, @"a constraint needs a first item.");
    if (attr1 == 0 || (item2 && attr2 == 0)) CALRefuse(item1, @"an item needs a layout attribute.");
    if (!CALIsSize(attr1) && (!item2 || multiplier == 0)) CALRefuse(item1, @"a place cannot equal a constant: the constraint needs a second item and a multiplier other than 0.");
    if (item2 && CALIsSize(attr1) != CALIsSize(attr2)) CALRefuse(item1, @"a width or a height cannot be paired with a place.");
    if (item2 && ((CALIsDirectional(attr1) && CALIsSided(attr2)) || (CALIsSided(attr1) && CALIsDirectional(attr2)))) {
        CALRefuse(item1, @"a leading or trailing attribute cannot be paired with a left or right one.");
    }
    if (attr1 == CALDistance) { _firstPair = item1; } else { _firstObject = item1; }
    if (attr2 == CALDistance) { _secondPair = item2; } else { _secondObject = item2; }
    _firstNumber = attr1;
    _secondNumber = item2 ? attr2 : 0;
    _relation = relation;
    _multiplier = item2 ? multiplier : 1;
    _constant = constant;
    _priority = 1000;
    return self;
}

// QUIRK: a constraint made with no parts, which the headers do not offer, has no items, a multiplier of 1
// and the required priority; observed on macOS 27.0 and Mac Catalyst 27.0.
- (instancetype)init {
    self = [super init];
    if (self) {
        _multiplier = 1;
        _priority = 1000;
    }
    return self;
}

+ (instancetype)constraintWithItem:(id)view1 attribute:(NSInteger)attr1 relatedBy:(NSInteger)relation toItem:(nullable id)view2 attribute:(NSInteger)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c {
    return [[self alloc] initWithFirstItem:view1 attribute:attr1 relation:relation secondItem:view2 attribute:attr2 multiplier:multiplier constant:c];
}

/// Keeps the anchors a constraint was made from, which it then reports.
- (void)_compatSetFirstAnchor:(NSLayoutAnchor *)first secondAnchor:(nullable NSLayoutAnchor *)second {
    _firstAnchor = first;
    _secondAnchor = second;
}

+ (NSArray<NSLayoutConstraint *> *)constraintsWithVisualFormat:(NSString *)format options:(NSUInteger)opts metrics:(nullable NSDictionary<NSString *, id> *)metrics views:(NSDictionary<NSString *, id> *)views {
    // The framework of the first view named reads the format; with no view named, the one the process has
    // (UIKit's before AppKit's, which a Mac Catalyst process has too).
    SEL reader = @selector(_compatConstraintsWithVisualFormat:options:metrics:views:);
    for (id view in views.allValues) {
        if ([[view class] respondsToSelector:reader]) return [[view class] _compatConstraintsWithVisualFormat:format options:opts metrics:metrics views:views];
    }
    for (NSString *name in @[@"UIView", @"NSView"]) {
        Class kind = NSClassFromString(name);
        if ([kind respondsToSelector:reader]) return [kind _compatConstraintsWithVisualFormat:format options:opts metrics:metrics views:views];
    }
    [NSException raise:NSInvalidArgumentException format:@"Unable to parse constraint format: no framework of views is loaded to read it.\n%@", format];
    return @[];
}

- (float)priority { return _priority; }
// QUIRK: a priority of 0 or less, or above 1000, raises NSInternalInconsistencyException; observed on
// macOS 27.0 and Mac Catalyst 27.0, pinned by ConstraintTests.
- (void)setPriority:(float)priority {
    if (!(priority > 0 && priority <= 1000)) {
        [NSException raise:NSInternalInconsistencyException format:@"A constraint's priority must be above 0 and at most 1000, not %g.", (double)priority];
    }
    _priority = priority;
    [self changed];
}
- (BOOL)shouldBeArchived { return _shouldBeArchived; }
- (void)setShouldBeArchived:(BOOL)shouldBeArchived { _shouldBeArchived = shouldBeArchived; }
// QUIRK: a distance's constraint has no first item: the two anchors are reached through its first anchor.
// Observed on macOS 27.0 and Mac Catalyst 27.0, pinned by ConstraintTests.
- (nullable id)firstItem { return _firstObject; }
- (nullable id)secondItem { return _secondObject; }
- (NSInteger)firstAttribute { return _firstNumber == CALDistance ? 0 : _firstNumber; }
- (NSInteger)secondAttribute { return _secondNumber == CALDistance ? 0 : _secondNumber; }
// QUIRK: a constraint made from anchors reports those anchors, and one made from items the anchor its item
// has for the attribute, the same object on every reading; observed on macOS 27.0 and Mac Catalyst 27.0,
// pinned by ConstraintTests.
- (NSLayoutAnchor *)firstAnchor {
    if (!_firstAnchor) _firstAnchor = CALAnchor(self._compatFirstItem, _firstNumber);
    return (NSLayoutAnchor *)_firstAnchor;
}
- (nullable NSLayoutAnchor *)secondAnchor {
    if (!_secondAnchor && self._compatSecondItem) _secondAnchor = CALAnchor(self._compatSecondItem, _secondNumber);
    return _secondAnchor;
}
- (NSInteger)relation { return _relation; }
- (CGFloat)multiplier { return _multiplier; }
/// Makes the constant a number of the system's spaces between the two items.
- (void)_compatUseSystemSpacing:(CGFloat)count {
    _isSpaced = YES;
    _spaces = count;
}

// The space between texts follows their fonts, so it is asked for anew at every reading, until the program gives a
// constant of its own.
- (CGFloat)constant {
    if (!_isSpaced) return _constant;
    Class kind = [CALViewOfItem(_firstObject) class] ?: [CALViewOfItem(_secondObject) class];
    if ([kind respondsToSelector:@selector(_compatSpacingFromItem:attribute:toItem:attribute:multiplier:)]) {
        return [kind _compatSpacingFromItem:_secondObject attribute:_secondNumber toItem:_firstObject attribute:_firstNumber multiplier:_spaces];
    }
    return CALSystemSpacing * _spaces;
}
- (void)setConstant:(CGFloat)constant {
    _isSpaced = NO;
    _constant = constant;
    [self changed];
}
- (nullable NSString *)identifier { return _identifier; }
- (void)setIdentifier:(nullable NSString *)identifier { _identifier = [identifier copy]; }

- (nullable id)_compatFirstItem { return _firstPair ?: _firstObject; }
- (nullable id)_compatSecondItem { return _secondPair ?: _secondObject; }
- (NSInteger)_compatFirstAttribute { return _firstNumber; }
- (NSInteger)_compatSecondAttribute { return _secondNumber; }
- (nullable id)_compatInstalledView { return _installedView; }
- (void)_compatSetInstalledView:(nullable id)view { _installedView = view; }

/// Tells the view that holds the constraint that its layout is no longer right.
- (void)changed {
    id holder = _installedView;
    if ([holder respondsToSelector:@selector(_compatConstraintChanged:)]) [holder _compatConstraintChanged:self];
}

/// The closest view above every item, which holds the constraint while it is active.
- (nullable id)holder {
    NSMutableArray *views = [NSMutableArray array];
    CALCollectViews(self._compatFirstItem, _firstNumber, views);
    CALCollectViews(self._compatSecondItem, _secondNumber, views);
    id ancestor = views.firstObject;
    for (NSUInteger index = 1; index < views.count && ancestor; index++) ancestor = CALSharedAncestor(ancestor, views[index]);
    return ancestor;
}

- (BOOL)isActive { return _installedView != nil; }
// QUIRK: activating a constraint adds it to the closest view above all its items, and one whose items
// share no view raises NSGenericException; a constraint added to a view by hand is active too. Observed on
// macOS 27.0 and Mac Catalyst 27.0; pinned by ConstraintTests and by AppKit's and UIKit's layout tests.
- (void)setActive:(BOOL)active {
    if (active == self.isActive) return;
    if (!active) {
        id holder = _installedView;
        [holder removeConstraint:self];
        _installedView = nil;
        return;
    }
    id holder = [self holder];
    if (!holder) {
        [NSException raise:NSGenericException format:@"Unable to activate constraint with anchors %@ and %@ because they have no common ancestor.", self.firstAnchor, self.secondAnchor];
    }
    [holder addConstraint:self];
    // AppKit's and UIKit's views record themselves when they take a constraint.
    if (!_installedView) _installedView = holder;
}

+ (void)activateConstraints:(NSArray<NSLayoutConstraint *> *)constraints {
    for (NSLayoutConstraint *constraint in constraints) constraint.active = YES;
}
+ (void)deactivateConstraints:(NSArray<NSLayoutConstraint *> *)constraints {
    for (NSLayoutConstraint *constraint in constraints) constraint.active = NO;
}

- (NSString *)description {
    NSString *(^side)(id _Nullable, NSInteger) = ^(id _Nullable item, NSInteger number) {
        if (number == CALDistance) return @"distance";
        return [NSString stringWithFormat:@"%@:%p.%@", [item class], item, CALAnchor(nil, number).name];
    };
    NSMutableString *text = [NSMutableString stringWithFormat:@"<%@:%p", [self class], self];
    if (_identifier) [text appendFormat:@" '%@'", _identifier];
    [text appendFormat:@" %@ %@ ", side(_firstObject, _firstNumber), @[@"<=", @"==", @">="][MIN(MAX(_relation, -1), 1) + 1]];
    if (self._compatSecondItem) {
        [text appendString:side(_secondObject, _secondNumber)];
        if (_multiplier != 1) [text appendFormat:@" * %g", _multiplier];
        if (self.constant != 0) [text appendFormat:@" + %g", self.constant];
    } else {
        [text appendFormat:@"%g", self.constant];
    }
    if (_priority != 1000) [text appendFormat:@" @%g", (double)_priority];
    [text appendString:self.isActive ? @" (active)>" : @" (inactive)>"];
    return text;
}

@end

NS_ASSUME_NONNULL_END
