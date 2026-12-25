// What Swift can't express: the function that takes attribute names one after another.
#import <Metadata/Metadata.h>
#import <Foundation/Foundation.h>
#include <stdarg.h>

/// The values of the attributes named after the item, up to a null, as MDItemCopyAttributes answers them.
CFDictionaryRef __MDItemCopyAttributesEllipsis1(MDItemRef item, ...) {
    NSMutableArray *names = [NSMutableArray array];
    va_list arguments;
    va_start(arguments, item);
    for (CFStringRef name = va_arg(arguments, CFStringRef); name; name = va_arg(arguments, CFStringRef)) {
        [names addObject:(__bridge NSString *)name];
    }
    va_end(arguments);
    return MDItemCopyAttributes(item, (__bridge CFArrayRef)names);
}
