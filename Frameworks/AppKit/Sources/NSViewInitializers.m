#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/message.h>
#import <objc/runtime.h>

// -[NSView init] is -initWithFrame: with an empty frame: the designated
// initializer a subclass overrides, and where a Swift subclass sets up the
// properties it stores. The Swift classes here each have an -init of their
// own that does not send it, so a program's subclass made with -init was
// never initialized. Every -init of a view class in this framework is put
// behind one that sends -initWithFrame: when a subclass overrides that, and
// is the class's own otherwise.

@interface _AppKitViewInitializers : NSObject
@end

/// The view whose -init is sending -initWithFrame:, which may itself send -init.
static _Thread_local void *initializingView;

@implementation _AppKitViewInitializers

+ (void)load {
    Class view = [NSView class];
    SEL initializer = @selector(init), designated = @selector(initWithFrame:);
    unsigned int classCount = 0;
    const char *image = class_getImageName(view);
    const char **names = image ? objc_copyClassNamesForImage(image, &classCount) : NULL;
    for (unsigned int index = 0; index < classCount; index++) {
        Class owner = objc_getClass(names[index]);
        Class ancestor = owner;
        while (ancestor && ancestor != view) { ancestor = class_getSuperclass(ancestor); }
        if (!ancestor) { continue; }
        unsigned int methodCount = 0;
        Method *methods = class_copyMethodList(owner, &methodCount);
        for (unsigned int method = 0; method < methodCount; method++) {
            if (method_getName(methods[method]) != initializer) { continue; }
            IMP own = method_getImplementation(methods[method]);
            // Untyped pointers: -init consumes its receiver and returns an
            // object the caller owns, which a block's parameters would not.
            IMP routed = imp_implementationWithBlock(^void *(void *object) {
                Class made = object_getClass((__bridge id)object);
                if (initializingView != object
                    && class_getMethodImplementation(made, designated) != class_getMethodImplementation(owner, designated)) {
                    void *outer = initializingView;
                    initializingView = object;
                    void *result = ((void *(*)(void *, SEL, NSRect))objc_msgSend)(object, designated, NSZeroRect);
                    initializingView = outer;
                    return result;
                }
                return ((void *(*)(void *, SEL))own)(object, initializer);
            });
            method_setImplementation(methods[method], routed);
        }
        free(methods);
    }
    free(names);
}

@end

#endif
