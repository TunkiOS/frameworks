#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NSDictionary<NSString *, id> *_NSDictionaryOfVariableBindings(NSString *commaSeparatedKeysString, id firstValue, ...) {
    NSMutableArray<NSString *> *keys = [NSMutableArray array];
    for (NSString *part in [commaSeparatedKeysString componentsSeparatedByString:@","]) {
        [keys addObject:[part stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]];
    }
    NSMutableDictionary<NSString *, id> *bindings = [NSMutableDictionary dictionaryWithCapacity:keys.count];
    va_list rest;
    va_start(rest, firstValue);
    id value = firstValue;
    for (NSUInteger index = 0; index < keys.count; index++) {
        if (index > 0) value = va_arg(rest, id);
        if (value == nil) {
            va_end(rest);
            [NSException raise:NSInternalInconsistencyException format:@"There is no value for the key \"%@\" of the names %@.", keys[index], keys];
        }
        bindings[keys[index]] = value;
    }
    va_end(rest);
    return bindings;
}
#endif
