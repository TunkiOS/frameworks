#import <Foundation/Foundation.h>
#import <assert.h>
#import <dlfcn.h>

struct Pair { char tag; double value; };

int main(int argc, char **argv) {
    @autoreleasepool {
        assert(argc == 2);
        void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
        assert(handle);
        Class valueClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSValue");
        assert(valueClass);
        const char *(*layout)(const char *, NSUInteger *, NSUInteger *) = dlsym(handle, "NSGetSizeAndAlignment");
        assert(layout);
        for (NSString *type in @[@"{_NSRange=QQ}", @"{CGRect={CGPoint=dd}{CGSize=dd}}", @"[4s]", @"{Pair=cq}", @"^i", @"d", @"D"]) {
            const char *encoding = type.UTF8String;
            NSUInteger size = 0, alignment = 0, expectedSize = 0, expectedAlignment = 0;
            const char *end = layout(encoding, &size, &alignment);
            const char *expectedEnd = NSGetSizeAndAlignment(encoding, &expectedSize, &expectedAlignment);
            assert(size == expectedSize && alignment == expectedAlignment && end - encoding == expectedEnd - encoding);
        }
        struct Pair pair = {7, 1.25}, restored = {0};
        NSValue *value = [valueClass valueWithBytes:&pair objCType:@encode(struct Pair)];
        assert(value && strcmp(value.objCType, @encode(struct Pair)) == 0);
        [value getValue:&restored size:sizeof(restored)];
        assert(restored.tag == pair.tag && restored.value == pair.value);
        assert([value isEqualToValue:[valueClass valueWithBytes:&pair objCType:@encode(struct Pair)]]);
        assert([value copy] == value);
        NSRange range = NSMakeRange(3, 7);
        NSValue *rangeValue = [valueClass valueWithRange:range];
        assert(NSEqualRanges(rangeValue.rangeValue, range));
        @try {
            [rangeValue getValue:&restored size:sizeof(restored) / 2];
            assert(0);
        } @catch (NSException *exception) {
            assert([exception.name isEqualToString:NSInvalidArgumentException]);
        }
        NSError *error = nil;
        NSData *archive = [NSKeyedArchiver archivedDataWithRootObject:rangeValue requiringSecureCoding:YES error:&error];
        assert(archive && !error);
        NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:archive error:&error];
        [unarchiver setClass:valueClass forClassName:@"NSValue"];
        NSValue *decoded = [unarchiver decodeObjectOfClass:valueClass forKey:NSKeyedArchiveRootObjectKey];
        [unarchiver finishDecoding];
        assert(decoded && NSEqualRanges(decoded.rangeValue, range));
        NSPoint point = NSMakePoint(3.5, -4.25);
        assert(NSEqualPoints([valueClass valueWithPoint:point].pointValue, point));
        NSRect rect = NSMakeRect(1, 2, 3, 4);
        assert(NSEqualRects([valueClass valueWithRect:rect].rectValue, rect));
        int datum = 42;
        assert([valueClass valueWithPointer:&datum].pointerValue == &datum);
        NSObject *object = [NSObject new];
        assert([valueClass valueWithNonretainedObject:object].nonretainedObjectValue == object);
        puts("Foundation NSValue and type layout ABI passed");
    }
}
