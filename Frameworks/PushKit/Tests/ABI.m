#import <Foundation/Foundation.h>
#import <PushKit/PushKit.h>
#import <objc/runtime.h>
#import <assert.h>
#import <string.h>

@interface Recipient : NSObject <PKPushRegistryDelegate>
@end
@implementation Recipient
- (void)pushRegistry:(PKPushRegistry *)registry didUpdatePushCredentials:(PKPushCredentials *)credentials forType:(PKPushType)type {
    assert(!"no credentials are available");
}
@end

static void method(Class cls, SEL selector, const char *result, unsigned int argumentCount) {
    Method value = class_getInstanceMethod(cls, selector);
    assert(value);
    char *type = method_copyReturnType(value);
    assert(strcmp(type, result) == 0);
    free(type);
    assert(method_getNumberOfArguments(value) == argumentCount + 2);
}

int main(void) {
    @autoreleasepool {
        for (NSString *name in @[@"PKPushRegistry", @"PKPushCredentials", @"PKPushPayload", @"PKVoIPPushMetadata"]) {
            Class cls = NSClassFromString(name);
            assert(cls && class_getSuperclass(cls) == NSObject.class);
            assert(strstr(class_getImageName(cls), ".build/framework-tests/PushKit.framework/"));
        }
        method(PKPushRegistry.class, @selector(initWithQueue:), "@", 1);
        method(PKPushRegistry.class, @selector(delegate), "@", 0);
        method(PKPushRegistry.class, @selector(setDelegate:), "v", 1);
        method(PKPushRegistry.class, @selector(desiredPushTypes), "@", 0);
        method(PKPushRegistry.class, @selector(setDesiredPushTypes:), "v", 1);
        method(PKPushRegistry.class, @selector(pushTokenForType:), "@", 1);
        method(PKPushCredentials.class, @selector(type), "@", 0);
        method(PKPushCredentials.class, @selector(token), "@", 0);
        method(PKPushPayload.class, @selector(type), "@", 0);
        method(PKPushPayload.class, @selector(dictionaryPayload), "@", 0);
        Protocol *protocol = @protocol(PKPushRegistryDelegate);
        assert(protocol_getMethodDescription(protocol, @selector(pushRegistry:didUpdatePushCredentials:forType:), YES, YES).name);
        assert(protocol_getMethodDescription(protocol, @selector(pushRegistry:didReceiveIncomingPushWithPayload:forType:withCompletionHandler:), NO, YES).name);
        assert(protocol_getMethodDescription(protocol, @selector(pushRegistry:didInvalidatePushTokenForType:), NO, YES).name);
        if (@available(macOS 26.4, *)) {
            method(PKVoIPPushMetadata.class, @selector(mustReport), @encode(BOOL), 0);
            assert(protocol_getMethodDescription(protocol, @selector(pushRegistry:didReceiveIncomingVoIPPushWithPayload:metadata:withCompletionHandler:), NO, YES).name);
            assert(![PKVoIPPushMetadata new].mustReport);
        }
        PKPushRegistry *registry = [[PKPushRegistry alloc] initWithQueue:nil];
        assert(!registry.delegate && !registry.desiredPushTypes);
        assert([PKPushTypeFileProvider isEqualToString:@"PKPushTypeFileProvider"]);
        NSMutableSet *types = [NSMutableSet setWithObject:PKPushTypeFileProvider];
        registry.desiredPushTypes = types;
        [types removeAllObjects];
        assert([registry.desiredPushTypes containsObject:PKPushTypeFileProvider]);
        assert(![registry pushTokenForType:PKPushTypeFileProvider]);
        Recipient *recipient = [Recipient new];
        registry.delegate = recipient;
        assert(registry.delegate == recipient);
        recipient = nil;
        assert(!registry.delegate);
        assert([PKPushCredentials new].token.length == 0);
        assert([PKPushPayload new].dictionaryPayload.count == 0);
    }
}
