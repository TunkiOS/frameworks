#import <Foundation/Foundation.h>
#import <assert.h>
#import <dlfcn.h>
#import <objc/runtime.h>

int main(int argc, char **argv) {
    @autoreleasepool {
        assert(argc == 2);
        void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
        assert(handle);
        Class pathClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSIndexPath");
        assert(pathClass != Nil);
        NSUInteger indexes[] = {1, 4, 4294967297UL};
        NSIndexPath *path = [pathClass indexPathWithIndexes:indexes length:3];
        assert(path && [path length] == 3);
        assert([path indexAtPosition:2] == indexes[2]);
        assert([path indexAtPosition:3] == NSNotFound);
        assert([[path indexPathByAddingIndex:8] length] == 4);
        NSIndexPath *shorter = [path indexPathByRemovingLastIndex];
        assert([path compare:shorter] == NSOrderedDescending);
        NSUInteger output[2] = {0};
        [path getIndexes:output range:NSMakeRange(1, 2)];
        assert(output[0] == indexes[1] && output[1] == indexes[2]);
        assert([path copy] == path);
        assert([pathClass supportsSecureCoding]);
        NSError *error = nil;
        NSData *archive = [NSKeyedArchiver archivedDataWithRootObject:path requiringSecureCoding:YES error:&error];
        assert(archive && !error);
        NSDictionary *plist = [NSPropertyListSerialization propertyListWithData:archive options:0 format:NULL error:&error];
        assert(plist && !error);
        assert([plist[@"$objects"][1][@"NSIndexPathLength"] unsignedIntegerValue] == 3);
        NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:archive error:&error];
        [unarchiver setClass:pathClass forClassName:@"NSIndexPath"];
        NSIndexPath *copy = [unarchiver decodeObjectOfClass:pathClass forKey:NSKeyedArchiveRootObjectKey];
        [unarchiver finishDecoding];
        assert(copy && [copy compare:path] == NSOrderedSame);
        Class nullClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSNull");
        assert(nullClass);
        NSNull *null = [nullClass null];
        assert(null && [nullClass new] == null);
        assert([nullClass supportsSecureCoding] && [null copy] == null);
        Class uuidClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSUUID");
        assert(uuidClass);
        NSUUID *uuid = [[uuidClass alloc] initWithUUIDString:@"00112233-4455-6677-8899-aabbccddeeff"];
        assert(uuid && [uuid.UUIDString isEqualToString:@"00112233-4455-6677-8899-AABBCCDDEEFF"]);
        assert(![[uuidClass alloc] initWithUUIDString:@"invalid"]);
        uuid_t bytes = {0};
        [uuid getUUIDBytes:bytes];
        assert(bytes[0] == 0 && bytes[1] == 0x11 && bytes[15] == 0xff);
        NSUUID *fromBytes = [[uuidClass alloc] initWithUUIDBytes:bytes];
        assert([uuid isEqual:fromBytes] && [uuid compare:fromBytes] == NSOrderedSame);
        NSUUID *nilBytes = [[uuidClass alloc] initWithUUIDBytes:NULL];
        assert([nilBytes.UUIDString isEqualToString:@"00000000-0000-0000-0000-000000000000"]);
        assert([uuidClass supportsSecureCoding] && [uuid copy] == uuid);
        NSData *uuidArchive = [NSKeyedArchiver archivedDataWithRootObject:uuid requiringSecureCoding:YES error:&error];
        assert(uuidArchive && !error);
        NSKeyedUnarchiver *uuidUnarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:uuidArchive error:&error];
        [uuidUnarchiver setClass:uuidClass forClassName:@"NSUUID"];
        NSUUID *decodedUUID = [uuidUnarchiver decodeObjectOfClass:uuidClass forKey:NSKeyedArchiveRootObjectKey];
        [uuidUnarchiver finishDecoding];
        assert([decodedUUID isEqual:uuid]);
        puts("NSIndexPath, NSNull and NSUUID ABI passed");
    }
}
