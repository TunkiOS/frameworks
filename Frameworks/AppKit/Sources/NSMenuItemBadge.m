#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// A menu item's badge: a count with its type, or a string. The text shown is
// worked out when the badge is made.
//
// QUIRK: a count below 1 shows no text; an updates, new items or alerts count
// is written with the locale's grouping and a word after it ("1 update",
// "2 updates", "2 new", "1 alert"), a plain count as bare digits, and an empty
// string shows no text. Copies are new objects that are not equal to the
// original. Observed on macOS 27.0.1 through NSMenuItemBadge, pinned by
// ListControlTests.

@implementation NSMenuItemBadge {
    NSInteger _itemCount;
    NSMenuItemBadgeType _type;
    NSString *_stringValue;
    NSString *_customString;
}

+ (instancetype)updatesWithCount:(NSInteger)itemCount {
    return [[self alloc] initWithCount:itemCount type:NSMenuItemBadgeTypeUpdates];
}

+ (instancetype)newItemsWithCount:(NSInteger)itemCount {
    return [[self alloc] initWithCount:itemCount type:NSMenuItemBadgeTypeNewItems];
}

+ (instancetype)alertsWithCount:(NSInteger)itemCount {
    return [[self alloc] initWithCount:itemCount type:NSMenuItemBadgeTypeAlerts];
}

/// The count as the badge shows it, or nil below 1.
static NSString *NSMenuItemBadgeText(NSInteger count, NSMenuItemBadgeType type) {
    if (count < 1) return nil;
    if (type == NSMenuItemBadgeTypeNone) return [NSString stringWithFormat:@"%ld", (long)count];
    NSString *number = [NSNumberFormatter localizedStringFromNumber:@(count) numberStyle:NSNumberFormatterDecimalStyle];
    switch (type) {
    case NSMenuItemBadgeTypeUpdates: return [NSString stringWithFormat:count == 1 ? @"%@ update" : @"%@ updates", number];
    case NSMenuItemBadgeTypeNewItems: return [NSString stringWithFormat:@"%@ new", number];
    case NSMenuItemBadgeTypeAlerts: return [NSString stringWithFormat:count == 1 ? @"%@ alert" : @"%@ alerts", number];
    default: return number;
    }
}

- (instancetype)initWithCount:(NSInteger)itemCount type:(NSMenuItemBadgeType)type {
    if ((self = [super init])) {
        _itemCount = itemCount;
        _type = type;
        _stringValue = [NSMenuItemBadgeText(itemCount, type) copy];
    }
    return self;
}

- (instancetype)initWithCount:(NSInteger)itemCount {
    return [self initWithCount:itemCount type:NSMenuItemBadgeTypeNone];
}

- (instancetype)initWithString:(NSString *)string {
    if ((self = [super init])) {
        _customString = [string copy];
        _stringValue = string.length > 0 ? _customString : nil;
    }
    return self;
}

- (NSInteger)itemCount { return _itemCount; }
- (NSMenuItemBadgeType)type { return _type; }
- (NSString *)stringValue { return _stringValue; }

// The text shown, for the Swift overlay's stringValue, which stands in for the one above.
- (NSString *)_compatBadgeText { return _stringValue; }

// The string the badge was made with, or nil for a count; the Swift overlay archives it.
- (NSString *)customString { return _customString; }

- (id)copyWithZone:(NSZone *)zone {
    NSMenuItemBadge *copy = [[[self class] allocWithZone:zone] initWithCount:_itemCount type:_type];
    copy->_stringValue = [_stringValue copy];
    copy->_customString = [_customString copy];
    return copy;
}

@end
#endif
