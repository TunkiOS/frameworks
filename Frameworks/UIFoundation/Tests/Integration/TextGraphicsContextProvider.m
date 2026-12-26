#import <UIFoundation/UIFoundation.h>

// The process's text context provider, on this repository's UIFoundation and on the system's (macOS 27.0 and
// Mac Catalyst 27.0). The class is private: SwiftUICore links it and names its own provider through it. The
// provider can be named once in a process, so each case is a run of its own, given by its number.
//
// Run by Scripts/test-uifoundation.sh.

static int failures = 0;
static void check(BOOL isTrue, const char *what) {
    if (!isTrue) { failures += 1; printf("FAIL: %s\n", what); }
}

/// The name of the exception a block raises, or nil.
static NSExceptionName raised(void (^block)(void)) {
    @try { block(); } @catch (NSException *exception) { return exception.name; }
    return nil;
}

/// A provider that answers for contexts and colors, and a context.
@interface Both : NSObject <NSTextGraphicsContextProvider, NSTextGraphicsContext>
@property (nonatomic) int becameCurrent;
@end
@implementation Both
+ (id<NSTextGraphicsContext>)graphicsContextForApplicationFrameworkContext:(NSInteger)context { return [self new]; }
+ (Class)colorClassForApplicationFrameworkContext:(NSInteger)context { return NSNumber.class; }
- (CGContextRef)CGContext { return NULL; }
- (BOOL)isFlipped { return YES; }
- (BOOL)isDrawingToScreen { return YES; }
- (void)becomeCurrentGraphicsContextDuringBlock:(void (^)(void))block { self.becameCurrent += 1; block(); }
@end

/// A provider only, whose superclass adopts the protocol.
@interface Provider : NSObject <NSTextGraphicsContextProvider>
@end
@implementation Provider
+ (id<NSTextGraphicsContext>)graphicsContextForApplicationFrameworkContext:(NSInteger)context { return nil; }
@end
@interface Inheriting : Provider
@end
@implementation Inheriting
@end

static Class provider(void) { return NSTextGraphicsContextProvider.textGraphicsContextProviderClass; }
static void name(Class type) { NSTextGraphicsContextProvider.textGraphicsContextProviderClass = type; }

int main(int argc, char **argv) {
    @autoreleasepool {
        switch (argc > 1 ? atoi(argv[1]) : 0) {
        case 0: { // Nothing is named.
            Class standard = provider();
            check([NSStringFromClass(standard) isEqualToString:@"_NSStandardTextGraphicsContextProvider"], "the standard provider is in use");
            check(NSTextGraphicsContextProvider.textGraphicsContextClass == standard, "and is the class of contexts");
            check(NSTextGraphicsContextProvider.textGraphicsContextProviderClassRespondsToColorQuery, "it answers for colors");
            check([standard conformsToProtocol:@protocol(NSTextGraphicsContextProvider)], "it adopts the protocol");
            check([standard graphicsContextForApplicationFrameworkContext:0] == nil, "it has no context when nothing is drawn");
            check([raised(^{ name(Both.class); }) isEqualToString:NSInternalInconsistencyException], "no other can be named once it was read");
            check(raised(^{ name(standard); }) == nil && provider() == standard, "the same one can");
            break;
        }
        case 1: // One is named.
            check(raised(^{ name(Both.class); }) == nil && provider() == Both.class, "a provider can be named");
            check(NSTextGraphicsContextProvider.textGraphicsContextClass == Both.class, "it is the class of contexts too");
            check(!NSTextGraphicsContextProvider.textGraphicsContextProviderClassRespondsToColorQuery, "it is not asked for colors, though it answers");
            check(raised(^{ name(Both.class); }) == nil, "it can be named again");
            check([raised(^{ name(Provider.class); }) isEqualToString:NSInternalInconsistencyException] && provider() == Both.class, "another cannot");
            break;
        case 2: // The class of contexts names the provider.
            check(raised(^{ NSTextGraphicsContextProvider.textGraphicsContextClass = Both.class; }) == nil && provider() == Both.class, "the class of contexts is the provider");
            break;
        case 3: // What cannot be named, and what leaves the choice open.
            check([raised(^{ name(NSObject.class); }) isEqualToString:NSInvalidArgumentException], "a class without the protocol is refused");
            check([raised(^{ name((Class _Nonnull)Nil); }) isEqualToString:NSInvalidArgumentException], "so is nil");
            check([raised(^{ NSTextGraphicsContextProvider.textGraphicsContextClass = Provider.class; }) isEqualToString:NSInvalidArgumentException], "a class of contexts needs the other protocol");
            check([NSTextGraphicsContextProvider __defaultColorClass] == NSClassFromString(@"NSColor"), "the default color class is NSColor");
            [NSTextGraphicsContextProvider setCurrentTextGraphicsContext:nil duringBlock:^{}];
            check(raised(^{ name(Inheriting.class); }) == nil && provider() == Inheriting.class, "the choice is still open, to a class that inherits the protocol");
            break;
        case 4: { // Drawing in a context.
            __block int runs = 0;
            [NSTextGraphicsContextProvider setCurrentTextGraphicsContext:nil duringBlock:^{ runs += 1; }];
            [NSTextGraphicsContextProvider setCurrentTextGraphicsContext:[NSObject new] duringBlock:^{ runs += 1; }];
            check(runs == 2, "the block runs once with no context, and with an object that is none");
            Both *context = [Both new];
            [NSTextGraphicsContextProvider setCurrentTextGraphicsContext:context duringBlock:^{ runs += 1; }];
            check(runs == 3 && context.becameCurrent == 1, "a context that can become the current one runs the block");
            break;
        }
        }
        if (failures == 0) printf("ok\n");
    }
    return failures == 0 ? 0 : 1;
}
