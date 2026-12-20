#import <DeviceCheck/DeviceCheck.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <assert.h>
#import <string.h>

_Static_assert(DCErrorUnknownSystemFailure == 0, "DCErrorUnknownSystemFailure");
_Static_assert(DCErrorFeatureUnsupported == 1, "DCErrorFeatureUnsupported");
_Static_assert(DCErrorInvalidInput == 2, "DCErrorInvalidInput");
_Static_assert(DCErrorInvalidKey == 3, "DCErrorInvalidKey");
_Static_assert(DCErrorServerUnavailable == 4, "DCErrorServerUnavailable");

static void checkMethod(Class cls, SEL selector, BOOL isClass, const char *result,
                        unsigned int count, const char * const *arguments) {
    Method method = isClass ? class_getClassMethod(cls, selector) : class_getInstanceMethod(cls, selector);
    assert(method);
    const char *returnType = method_copyReturnType(method);
    assert(strcmp(returnType, result) == 0);
    free((void *)returnType);
    assert(method_getNumberOfArguments(method) == count + 2);
    for (unsigned int index = 0; index < count; index++) {
        char *type = method_copyArgumentType(method, index + 2);
        assert(strcmp(type, arguments[index]) == 0);
        free(type);
    }
}

static void checkError(NSError *error) {
    assert([error.domain isEqualToString:DCErrorDomain]);
    assert(error.code == DCErrorFeatureUnsupported);
}

int main(void) {
    @autoreleasepool {
        Class deviceClass = NSClassFromString(@"DCDevice");
        Class attestClass = NSClassFromString(@"DCAppAttestService");
        assert(deviceClass && attestClass);
        const char *deviceImage = class_getImageName(deviceClass);
        const char *attestImage = class_getImageName(attestClass);
        assert(deviceImage && attestImage && strcmp(deviceImage, attestImage) == 0);
        assert(strstr(deviceImage, ".build/framework-tests/DeviceCheck.framework/"));
        assert(class_getSuperclass(deviceClass) == NSObject.class);
        assert(class_getSuperclass(attestClass) == NSObject.class);

        const char *block[] = {"@?"};
        const char *keyHashBlock[] = {"@", "@", "@?"};
        checkMethod(deviceClass, @selector(currentDevice), YES, "@", 0, NULL);
        checkMethod(deviceClass, @selector(isSupported), NO, @encode(BOOL), 0, NULL);
        checkMethod(deviceClass, @selector(generateTokenWithCompletionHandler:), NO, "v", 1, block);
        checkMethod(attestClass, @selector(sharedService), YES, "@", 0, NULL);
        checkMethod(attestClass, @selector(isSupported), NO, @encode(BOOL), 0, NULL);
        checkMethod(attestClass, @selector(generateKeyWithCompletionHandler:), NO, "v", 1, block);
        checkMethod(attestClass, @selector(attestKey:clientDataHash:completionHandler:), NO, "v", 3, keyHashBlock);
        checkMethod(attestClass, @selector(generateAssertion:clientDataHash:completionHandler:), NO, "v", 3, keyHashBlock);

        __block unsigned int calls = 0;
        DCDevice *device = DCDevice.currentDevice;
        assert(device == DCDevice.currentDevice && !device.supported);
        [device generateTokenWithCompletionHandler:^(NSData *token, NSError *error) {
            assert(!token);
            checkError(error);
            calls++;
        }];
        DCAppAttestService *service = DCAppAttestService.sharedService;
        assert(service == DCAppAttestService.sharedService && !service.supported);
        [service generateKeyWithCompletionHandler:^(NSString *key, NSError *error) {
            assert(!key);
            checkError(error);
            calls++;
        }];
        [service attestKey:@"ignored" clientDataHash:[NSData data] completionHandler:^(NSData *data, NSError *error) {
            assert(!data);
            checkError(error);
            calls++;
        }];
        [service generateAssertion:@"ignored" clientDataHash:[NSData data] completionHandler:^(NSData *data, NSError *error) {
            assert(!data);
            checkError(error);
            calls++;
        }];
        assert(calls == 4);
    }
}
