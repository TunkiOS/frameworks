#import <UIKit/NSIndexPath+UIKitAdditions.h>

// The section is the first index and the row or item the second. A path without that index answers
// NSNotFound, as -indexAtPosition: does.
@implementation NSIndexPath (UIKitAdditions)

+ (instancetype)indexPathForRow:(NSInteger)row inSection:(NSInteger)section {
    NSUInteger indexes[2] = {(NSUInteger)section, (NSUInteger)row};
    return [self indexPathWithIndexes:indexes length:2];
}

+ (instancetype)indexPathForItem:(NSInteger)item inSection:(NSInteger)section {
    NSUInteger indexes[2] = {(NSUInteger)section, (NSUInteger)item};
    return [self indexPathWithIndexes:indexes length:2];
}

- (NSInteger)section {
    return (NSInteger)[self indexAtPosition:0];
}

- (NSInteger)row {
    return (NSInteger)[self indexAtPosition:1];
}

- (NSInteger)item {
    return (NSInteger)[self indexAtPosition:1];
}

@end
