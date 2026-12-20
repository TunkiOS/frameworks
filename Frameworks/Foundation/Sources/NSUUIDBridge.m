#import <Foundation/NSUUID.h>

@interface NSUUID (SwiftStringBoundary)
- (BOOL)_initializeWithStringObject:(id)string;
- (id)_UUIDStringObject;
@end

@implementation NSUUID (StringBoundary)
- (instancetype)initWithUUIDString:(NSString *)string {
    self = [self init];
    if (self && [self _initializeWithStringObject:string]) {
        return self;
    }
    return nil;
}

- (NSString *)UUIDString {
    return [self _UUIDStringObject];
}
@end
