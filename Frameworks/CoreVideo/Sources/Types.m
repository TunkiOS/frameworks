// The Core Foundation types of Core Video's objects, which are Objective-C ones.
#import "Internal.h"

// Apple's SDK has no header for the registration of types. This is the record as the portable Core Foundation lays it out.
extern CFTypeID _CFRuntimeRegisterClass(const void *runtimeClass);

typedef struct {
    CFIndex version;
    const char *className;
    // The functions of a type, none of which is called for an Objective-C object.
    void *functions[10];
} RuntimeClass;

CFTypeID CVXType(const char *name, CFTypeID *type) {
    static os_unfair_lock lock = OS_UNFAIR_LOCK_INIT;
    os_unfair_lock_lock(&lock);
    if (!*type) {
        // The runtime keeps the record for good.
        RuntimeClass *record = calloc(1, sizeof *record);
        record->className = name;
        *type = _CFRuntimeRegisterClass(record);
    }
    CFTypeID result = *type;
    os_unfair_lock_unlock(&lock);
    return result;
}

id CVXObject(const void *reference, Class kind) {
    id object = (__bridge id)reference;
    return [object isKindOfClass:kind] ? object : nil;
}

CVXBuffer *CVXBufferOf(CVBufferRef buffer) { return CVXObject(buffer, CVXBuffer.class); }
CVXImage *CVXImageOf(CVBufferRef buffer) { return CVXObject(buffer, CVXImage.class); }
CVXPixelBuffer *CVXPixelBufferOf(CVBufferRef buffer) { return CVXObject(buffer, CVXPixelBuffer.class); }
