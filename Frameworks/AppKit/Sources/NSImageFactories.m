#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift sees these factories as initializers, which an @implementation in
// Swift cannot provide, so they pass to Swift entries here.
@interface NSImage (NSImageFactoriesEntries)
+ (NSImage *)_appKitImageWithSize:(NSSize)size flipped:(BOOL)flipped drawingHandler:(BOOL (^)(NSRect dstRect))drawingHandler;
+ (nullable NSImage *)_appKitImageWithSymbolName:(NSString *)name system:(BOOL)system variableValue:(double)value accessibilityDescription:(nullable NSString *)description;
@end

@implementation NSImage (NSImageFactories)

+ (instancetype)imageWithSize:(NSSize)size flipped:(BOOL)drawingHandlerShouldBeCalledWithFlippedContext drawingHandler:(BOOL (^)(NSRect dstRect))drawingHandler {
    return (id)[self _appKitImageWithSize:size flipped:drawingHandlerShouldBeCalledWithFlippedContext drawingHandler:drawingHandler];
}

+ (nullable instancetype)imageWithSystemSymbolName:(NSString *)name accessibilityDescription:(nullable NSString *)description {
    return (id)[self _appKitImageWithSymbolName:name system:YES variableValue:NAN accessibilityDescription:description];
}

+ (nullable instancetype)imageWithSystemSymbolName:(NSString *)name variableValue:(double)value accessibilityDescription:(nullable NSString *)description {
    return (id)[self _appKitImageWithSymbolName:name system:YES variableValue:value accessibilityDescription:description];
}

+ (nullable instancetype)imageWithSymbolName:(NSString *)name variableValue:(double)value {
    return (id)[self _appKitImageWithSymbolName:name system:NO variableValue:value accessibilityDescription:nil];
}

@end
#endif
