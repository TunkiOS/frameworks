#import <UIKit/UICellAccessory.h>

// Positions among an edge's accessories, as observed on Mac Catalyst 27.0 and pinned by
// runCellAccessoryTests: before the first accessory of the class (0 when there is none), and
// after the last one (the count when there is none). Subclasses count as the class.

UICellAccessoryPosition UICellAccessoryPositionBeforeAccessoryOfClass(Class accessoryClass) {
    return [^NSUInteger(NSArray<__kindof UICellAccessory *> *accessories) {
        NSUInteger index = [accessories indexOfObjectPassingTest:^BOOL(UICellAccessory *accessory, NSUInteger i, BOOL *stop) {
            return [accessory isKindOfClass:accessoryClass];
        }];
        return index == NSNotFound ? 0 : index;
    } copy];
}

UICellAccessoryPosition UICellAccessoryPositionAfterAccessoryOfClass(Class accessoryClass) {
    return [^NSUInteger(NSArray<__kindof UICellAccessory *> *accessories) {
        NSUInteger index = [accessories indexOfObjectWithOptions:NSEnumerationReverse
                                                     passingTest:^BOOL(UICellAccessory *accessory, NSUInteger i, BOOL *stop) {
            return [accessory isKindOfClass:accessoryClass];
        }];
        return index == NSNotFound ? accessories.count : index + 1;
    } copy];
}
