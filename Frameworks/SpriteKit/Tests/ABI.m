#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKit.h>
#import <objc/runtime.h>
#import <TargetConditionals.h>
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

        // Class relationships follow the SDK's headers. The classes live in this image.
        #if TARGET_OS_OSX && !TARGET_OS_MACCATALYST
#define SK_TEST_RESPONDER "NSResponder"
#define SK_TEST_VIEW "NSView"
#else
#define SK_TEST_RESPONDER "UIResponder"
#define SK_TEST_VIEW "UIView"
#endif
        struct { const char *name, *super; } relations[] = {
            {"SKNode", SK_TEST_RESPONDER}, {"SKSpriteNode", "SKNode"}, {"SKLabelNode", "SKNode"},
            {"SKShapeNode", "SKNode"}, {"SKEffectNode", "SKNode"}, {"SKCropNode", "SKNode"},
            {"SKScene", "SKEffectNode"}, {"SKEmitterNode", "SKNode"}, {"SKCameraNode", "SKNode"},
            {"SKAudioNode", "SKNode"}, {"SKFieldNode", "SKNode"}, {"SKLightNode", "SKNode"},
            {"SKTileMapNode", "SKNode"}, {"SKVideoNode", "SKNode"}, {"SKReferenceNode", "SKNode"},
            {"SKTexture", "NSObject"}, {"SKTextureAtlas", "NSObject"}, {"SKMutableTexture", "SKTexture"},
            {"SKAction", "NSObject"}, {"SKConstraint", "NSObject"}, {"SKRange", "NSObject"},
            {"SKPhysicsBody", "NSObject"}, {"SKPhysicsWorld", "NSObject"}, {"SKPhysicsJointPin", "SKPhysicsJoint"},
            {"SKPhysicsContact", "NSObject"}, {"SKUniform", "NSObject"}, {"SKShader", "NSObject"},
            {"SKView", SK_TEST_VIEW}, {"SKTileSet", "NSObject"}, {"SKTileGroup", "NSObject"},
        };
        for (size_t i = 0; i < sizeof relations / sizeof relations[0]; i++) {
            Class c = NSClassFromString([NSString stringWithUTF8String:relations[i].name]);
            assert(c);
            Class expected = NSClassFromString([NSString stringWithUTF8String:relations[i].super]);
            assert(expected && class_getSuperclass(c) == expected);
            assert(strstr(class_getImageName(c), ".build/framework-tests/SpriteKit.framework/"));
        }

        // Defaults of the stub layer: a node starts at the origin, visible and unscaled.
        SKNode *node = [SKNode node];
        assert(node.xScale == 1 && node.yScale == 1 && node.alpha == 1 && !node.hidden);
        assert(node.position.x == 0 && node.position.y == 0);
        assert(node.children.count == 0);
        assert([SKNode supportsSecureCoding]);
        assert(SKBlendModeAlpha == 0 && SKBlendModeAdd == 1);

        // A keyframe sequence with more values than times raises, as the system's does (observed on macOS 27).
        BOOL raised = NO;
        @try {
            (void)[[SKKeyframeSequence alloc] initWithKeyframeValues:@[@0, @1, @2] times:@[@0, @1]];
        } @catch (NSException *exception) {
            raised = [exception.name isEqualToString:NSInvalidArgumentException];
        }
        assert(raised);
    }
    return 0;
}
