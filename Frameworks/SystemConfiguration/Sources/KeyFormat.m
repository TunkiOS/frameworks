// A function with a variable number of arguments, which Swift can't have.
#import <SystemConfiguration/SystemConfiguration.h>

CFStringRef SCDynamicStoreKeyCreate(CFAllocatorRef allocator, CFStringRef fmt, ...) {
    va_list arguments;
    va_start(arguments, fmt);
    CFStringRef key = CFStringCreateWithFormatAndArguments(allocator, NULL, fmt, arguments);
    va_end(arguments);
    return key;
}
