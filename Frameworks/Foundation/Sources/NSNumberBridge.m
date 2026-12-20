#import <Foundation/NSValue.h>

@interface NSNumber (SwiftStringBoundary)
- (id)_numberStringObjectWithDecimalSeparator:(id)separator;
@end

@protocol NumberFormattingLocale
- (NSString *)decimalSeparator;
@end

@implementation NSNumber (StringBoundary)
- (NSString *)stringValue {
    return [self _numberStringObjectWithDecimalSeparator:nil];
}
- (NSString *)descriptionWithLocale:(id)locale {
    id separator = [locale respondsToSelector:@selector(decimalSeparator)] ? [(id<NumberFormattingLocale>)locale decimalSeparator] : nil;
    return [self _numberStringObjectWithDecimalSeparator:separator];
}
- (NSString *)description {
    return [self _numberStringObjectWithDecimalSeparator:nil];
}
@end

@implementation NSNumber (NSNumberCreation)
+ (NSNumber *)numberWithChar:(char)value {
    return [[self alloc] initWithChar:value];
}
+ (NSNumber *)numberWithUnsignedChar:(unsigned char)value {
    return [[self alloc] initWithUnsignedChar:value];
}
+ (NSNumber *)numberWithShort:(short)value {
    return [[self alloc] initWithShort:value];
}
+ (NSNumber *)numberWithUnsignedShort:(unsigned short)value {
    return [[self alloc] initWithUnsignedShort:value];
}
+ (NSNumber *)numberWithInt:(int)value {
    return [[self alloc] initWithInt:value];
}
+ (NSNumber *)numberWithUnsignedInt:(unsigned int)value {
    return [[self alloc] initWithUnsignedInt:value];
}
+ (NSNumber *)numberWithLong:(long)value {
    return [[self alloc] initWithLong:value];
}
+ (NSNumber *)numberWithUnsignedLong:(unsigned long)value {
    return [[self alloc] initWithUnsignedLong:value];
}
+ (NSNumber *)numberWithLongLong:(long long)value {
    return [[self alloc] initWithLongLong:value];
}
+ (NSNumber *)numberWithUnsignedLongLong:(unsigned long long)value {
    return [[self alloc] initWithUnsignedLongLong:value];
}
+ (NSNumber *)numberWithFloat:(float)value {
    return [[self alloc] initWithFloat:value];
}
+ (NSNumber *)numberWithDouble:(double)value {
    return [[self alloc] initWithDouble:value];
}
+ (NSNumber *)numberWithBool:(BOOL)value {
    return [[self alloc] initWithBool:value];
}
+ (NSNumber *)numberWithInteger:(NSInteger)value {
    return [[self alloc] initWithInteger:value];
}
+ (NSNumber *)numberWithUnsignedInteger:(NSUInteger)value {
    return [[self alloc] initWithUnsignedInteger:value];
}
@end
