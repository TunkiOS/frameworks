// The keys of a uniform type's declaration and the classes of its tags,
// which LaunchServices exports as strings. Core Foundation's constant
// strings can't be made by the compiler here, so these are made as the
// library loads. UniformTypes.swift writes a declaration by the same keys.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>

typedef const struct __CFString *CFStringRef;
extern CFStringRef CFStringCreateWithCString(const void *allocator, const char *text, uint32_t encoding);

CFStringRef kUTExportedTypeDeclarationsKey, kUTImportedTypeDeclarationsKey, kUTTypeIdentifierKey, kUTTypeTagSpecificationKey,
    kUTTypeConformsToKey, kUTTypeDescriptionKey, kUTTypeIconFileKey, kUTTypeReferenceURLKey, kUTTypeVersionKey,
    kUTTagClassFilenameExtension, kUTTagClassMIMEType, kUTTagClassNSPboardType, kUTTagClassOSType;

__attribute__((constructor)) static void LaunchServicesMakeTypeKeys(void) {
    const uint32_t ascii = 0x0600;
    kUTExportedTypeDeclarationsKey = CFStringCreateWithCString(0, "UTExportedTypeDeclarations", ascii);
    kUTImportedTypeDeclarationsKey = CFStringCreateWithCString(0, "UTImportedTypeDeclarations", ascii);
    kUTTypeIdentifierKey = CFStringCreateWithCString(0, "UTTypeIdentifier", ascii);
    kUTTypeTagSpecificationKey = CFStringCreateWithCString(0, "UTTypeTagSpecification", ascii);
    kUTTypeConformsToKey = CFStringCreateWithCString(0, "UTTypeConformsTo", ascii);
    kUTTypeDescriptionKey = CFStringCreateWithCString(0, "UTTypeDescription", ascii);
    kUTTypeIconFileKey = CFStringCreateWithCString(0, "UTTypeIconFile", ascii);
    kUTTypeReferenceURLKey = CFStringCreateWithCString(0, "UTTypeReferenceURL", ascii);
    kUTTypeVersionKey = CFStringCreateWithCString(0, "UTTypeVersion", ascii);
    kUTTagClassFilenameExtension = CFStringCreateWithCString(0, "public.filename-extension", ascii);
    kUTTagClassMIMEType = CFStringCreateWithCString(0, "public.mime-type", ascii);
    kUTTagClassNSPboardType = CFStringCreateWithCString(0, "com.apple.nspboard-type", ascii);
    kUTTagClassOSType = CFStringCreateWithCString(0, "com.apple.ostype", ascii);
}
#endif
