#import <UIKit/UIKit.h>
#include <stdarg.h>

// The dictionary behind NSDictionaryOfVariableBindings: one value per name in
// the comma-separated list, each name with the white space around it removed.

// QUIRK: the result is mutable, a name such as "self.view" is kept whole, and
// a missing value raises NSInternalInconsistencyException; observed with a
// probe written in Objective-C on Mac Catalyst 27.0. Swift cannot call a C
// function with variable arguments, so the Swift tests do not pin it.
NSDictionary<NSString *, id> *_NSDictionaryOfVariableBindings(NSString *commaSeparatedKeysString, id firstValue, ...) {
    NSMutableArray<NSString *> *keys = [NSMutableArray array];
    for (NSString *part in [commaSeparatedKeysString componentsSeparatedByString:@","]) {
        [keys addObject:[part stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]];
    }
    NSMutableDictionary<NSString *, id> *bindings = [NSMutableDictionary dictionaryWithCapacity:keys.count];
    va_list values;
    va_start(values, firstValue);
    id value = firstValue;
    for (NSUInteger index = 0; index < keys.count; index++) {
        if (index > 0) value = va_arg(values, id);
        if (value == nil) {
            va_end(values);
            [NSException raise:NSInternalInconsistencyException
                        format:@"NSDictionaryOfVariableBindings has no value for \"%@\" among %@", keys[index], keys];
        }
        bindings[keys[index]] = value;
    }
    va_end(values);
    return bindings;
}
