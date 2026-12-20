#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKit.h>
#import <objc/runtime.h>
#import <assert.h>
#import <string.h>

static void method(Class cls, SEL selector, const char *result, unsigned int argumentCount) {
    Method value = class_getInstanceMethod(cls, selector);
    assert(value);
    char *type = method_copyReturnType(value);
    assert(strcmp(type, result) == 0);
    free(type);
    assert(method_getNumberOfArguments(value) == argumentCount + 2);
}

static void classMethod(Class cls, SEL selector, unsigned int argumentCount) {
    Method value = class_getClassMethod(cls, selector);
    assert(value);
    char *type = method_copyReturnType(value);
    assert(strcmp(type, "@") == 0);
    free(type);
    assert(method_getNumberOfArguments(value) == argumentCount + 2);
}

int main(void) {
    @autoreleasepool {
        Class cls = NSClassFromString(@"SKTransition");
        assert(cls && class_getSuperclass(cls) == NSObject.class);
        assert(strstr(class_getImageName(cls), ".build/framework-tests/SpriteKit.framework/"));
        assert(class_conformsToProtocol(cls, @protocol(NSCopying)));
        method(cls, @selector(pausesIncomingScene), @encode(BOOL), 0);
        method(cls, @selector(setPausesIncomingScene:), "v", 1);
        method(cls, @selector(pausesOutgoingScene), @encode(BOOL), 0);
        method(cls, @selector(setPausesOutgoingScene:), "v", 1);
        classMethod(cls, @selector(crossFadeWithDuration:), 1);
        classMethod(cls, @selector(fadeWithColor:duration:), 2);
        classMethod(cls, @selector(pushWithDirection:duration:), 2);
        classMethod(cls, @selector(doorwayWithDuration:), 1);
        SKTransition *transition = [SKTransition revealWithDirection:SKTransitionDirectionLeft duration:0.5];
        assert(transition.pausesIncomingScene && transition.pausesOutgoingScene);
        transition.pausesIncomingScene = NO;
        SKTransition *copy = [transition copy];
        assert(copy != transition && !copy.pausesIncomingScene);
        assert(SKTransitionDirectionLeft == 3);
    }
    return 0;
}
