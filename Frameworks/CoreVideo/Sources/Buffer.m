// CVBuffer: values that are attached to a buffer, for this buffer only or for those that are made of it too.
#import "Internal.h"

// QUIRK: a value for a mode there isn't is not attached at all. Observed on macOS 27.0; testAttachments pins it.
static BOOL IsMode(CVAttachmentMode mode) { return mode <= kCVAttachmentMode_ShouldPropagate; }

@implementation CVXBuffer {
    os_unfair_lock _lock;
    // By mode: kCVAttachmentMode_ShouldNotPropagate, then kCVAttachmentMode_ShouldPropagate.
    NSMutableDictionary *_attachments[2];
}

+ (CFTypeID)typeID {
    static CFTypeID type;
    return CVXType("CVBuffer", &type);
}

// QUIRK: CFGetTypeID asks an Objective-C object's _cfTypeID. Observed on macOS 27.0; testTypes pins that it gives this number.
- (CFTypeID)_cfTypeID { return self.class.typeID; }

- (instancetype)init {
    if ((self = [super init])) {
        _lock = OS_UNFAIR_LOCK_INIT;
        _attachments[0] = [NSMutableDictionary dictionary];
        _attachments[1] = [NSMutableDictionary dictionary];
    }
    return self;
}

- (NSDictionary *)attachmentsForMode:(CVAttachmentMode)mode { return IsMode(mode) ? _attachments[mode] : nil; }

- (id)attachmentForKey:(NSString *)key mode:(CVAttachmentMode *)mode {
    os_unfair_lock_lock(&_lock);
    id value = nil;
    for (int index = 0; index < 2 && !value; index++) {
        value = _attachments[index][key];
        if (value && mode) *mode = index;
    }
    os_unfair_lock_unlock(&_lock);
    return value;
}

- (void)change:(void(NS_NOESCAPE ^)(NSMutableDictionary *__strong *attachments))change {
    // What is let go may be a buffer itself, so that happens after the lock.
    NSArray *old;
    os_unfair_lock_lock(&_lock);
    old = @[_attachments[0].copy, _attachments[1].copy];
    change(_attachments);
    os_unfair_lock_unlock(&_lock);
    (void)old;
}

- (void)setAttachment:(id)value forKey:(NSString *)key mode:(CVAttachmentMode)mode {
    [self change:^(NSMutableDictionary *__strong *attachments) {
        // Core Foundation's function keeps the key as it is, and takes any object for one.
        CFDictionarySetValue((__bridge CFMutableDictionaryRef)attachments[mode], (__bridge const void *)key, (__bridge const void *)value);
        [attachments[1 - mode] removeObjectForKey:key];
    }];
}

- (void)setAttachments:(NSDictionary *)values mode:(CVAttachmentMode)mode {
    [self change:^(NSMutableDictionary *__strong *attachments) {
        [attachments[mode] addEntriesFromDictionary:values];
        [attachments[1 - mode] removeObjectsForKeys:values.allKeys];
    }];
}

- (void)removeAttachmentForKey:(NSString *)key {
    [self change:^(NSMutableDictionary *__strong *attachments) {
        [attachments[0] removeObjectForKey:key];
        [attachments[1] removeObjectForKey:key];
    }];
}

- (void)removeAllAttachments {
    [self change:^(NSMutableDictionary *__strong *attachments) {
        [attachments[0] removeAllObjects];
        [attachments[1] removeAllObjects];
    }];
}
@end

CVBufferRef CVBufferRetain(CVBufferRef buffer) { return buffer ? (CVBufferRef)CFRetain(buffer) : NULL; }

void CVBufferRelease(CVBufferRef buffer) {
    if (buffer) CFRelease(buffer);
}

CFTypeRef CVBufferGetAttachment(CVBufferRef buffer, CFStringRef key, CVAttachmentMode *mode) {
    // The buffer keeps the value.
    return key ? (__bridge CFTypeRef)[CVXBufferOf(buffer) attachmentForKey:(__bridge NSString *)key mode:mode] : NULL;
}

CFTypeRef CVBufferCopyAttachment(CVBufferRef buffer, CFStringRef key, CVAttachmentMode *mode) {
    return key ? CFBridgingRetain([CVXBufferOf(buffer) attachmentForKey:(__bridge NSString *)key mode:mode]) : NULL;
}

Boolean CVBufferHasAttachment(CVBufferRef buffer, CFStringRef key) {
    return key && [CVXBufferOf(buffer) attachmentForKey:(__bridge NSString *)key mode:NULL] != nil;
}

CFDictionaryRef CVBufferGetAttachments(CVBufferRef buffer, CVAttachmentMode mode) {
    return (__bridge CFDictionaryRef)[CVXBufferOf(buffer) attachmentsForMode:mode];
}

CFDictionaryRef CVBufferCopyAttachments(CVBufferRef buffer, CVAttachmentMode mode) {
    return CFBridgingRetain([[CVXBufferOf(buffer) attachmentsForMode:mode] copy]);
}

void CVBufferSetAttachment(CVBufferRef buffer, CFStringRef key, CFTypeRef value, CVAttachmentMode mode) {
    if (key && value && IsMode(mode)) [CVXBufferOf(buffer) setAttachment:(__bridge id)value forKey:(__bridge NSString *)key mode:mode];
}

void CVBufferSetAttachments(CVBufferRef buffer, CFDictionaryRef values, CVAttachmentMode mode) {
    if (values && IsMode(mode)) [CVXBufferOf(buffer) setAttachments:(__bridge NSDictionary *)values mode:mode];
}

void CVBufferRemoveAttachment(CVBufferRef buffer, CFStringRef key) {
    if (key) [CVXBufferOf(buffer) removeAttachmentForKey:(__bridge NSString *)key];
}

void CVBufferRemoveAllAttachments(CVBufferRef buffer) { [CVXBufferOf(buffer) removeAllAttachments]; }

void CVBufferPropagateAttachments(CVBufferRef source, CVBufferRef destination) {
    NSDictionary *values = CFBridgingRelease(CVBufferCopyAttachments(source, kCVAttachmentMode_ShouldPropagate));
    if (values.count) [CVXBufferOf(destination) setAttachments:values mode:kCVAttachmentMode_ShouldPropagate];
}
