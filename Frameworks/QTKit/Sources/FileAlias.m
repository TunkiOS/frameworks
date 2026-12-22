// Alias records, which file data references hold. Core Services still makes and resolves
// them, but Swift cannot call the functions.
#import <CoreServices/CoreServices.h>
#import <Foundation/Foundation.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

__attribute__((visibility("hidden"))) NSData *QTKitAliasForPath(NSString *path) {
    AliasHandle alias = NULL;
    OSStatus status = FSNewAliasFromPath(NULL, path.fileSystemRepresentation, 0, &alias, NULL);
    if (status != noErr || alias == NULL) return nil;
    NSData *data = [NSData dataWithBytes:*(Handle)alias length:(NSUInteger)GetHandleSize((Handle)alias)];
    DisposeHandle((Handle)alias);
    return data;
}

__attribute__((visibility("hidden"))) NSString *QTKitPathForAlias(NSData *data) {
    Handle alias = NULL;
    if (PtrToHand(data.bytes, &alias, (long)data.length) != noErr) return nil;
    CFStringRef path = NULL;
    FSCopyAliasInfo((AliasHandle)alias, NULL, NULL, &path, NULL, NULL);
    DisposeHandle(alias);
    return CFBridgingRelease(path);
}

__attribute__((visibility("hidden"))) Handle QTKitHandleForData(NSData *data) {
    Handle handle = NULL;
    return PtrToHand(data.bytes, &handle, (long)data.length) == noErr ? handle : NULL;
}

__attribute__((visibility("hidden"))) NSData *QTKitDataForHandle(Handle handle) {
    return handle != NULL && *handle != NULL ? [NSData dataWithBytes:*handle length:(NSUInteger)GetHandleSize(handle)] : nil;
}

__attribute__((visibility("hidden"))) void QTKitDisposeHandle(Handle handle) {
    if (handle != NULL) DisposeHandle(handle);
}

#pragma clang diagnostic pop
