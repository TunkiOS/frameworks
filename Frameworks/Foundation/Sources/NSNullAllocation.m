#import <Foundation/NSNull.h>

// Allocation and the public factory both return the one null object.
@implementation NSNull (SingletonAllocation)
+ (instancetype)allocWithZone:(NSZone *)zone {
    return [self null];
}
@end
