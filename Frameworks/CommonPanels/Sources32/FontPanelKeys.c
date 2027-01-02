// The keys of a font descriptor's attributes, which CommonPanels exports as
// strings. Core Foundation's constant strings can't be made by the compiler
// here, so these are made as the library loads. FontCollections.swift reads
// a dictionary by the same strings.
#if !defined(__APPLE__)
#include <stdint.h>

typedef const struct __CFString *CFStringRef;
extern CFStringRef CFStringCreateWithCString(const void *allocator, const char *text, uint32_t encoding);

CFStringRef kFCFontFamilyAttribute, kFCFontNameAttribute, kFCFontFaceAttribute, kFCFontSizeAttribute, kFCFontVisibleNameAttribute,
    kFCFontCGColorAttribute;

__attribute__((constructor)) static void CommonPanelsMakeFontKeys(void) {
    const uint32_t ascii = 0x0600;
    kFCFontFamilyAttribute = CFStringCreateWithCString(0, "NSFontFamilyAttribute", ascii);
    kFCFontNameAttribute = CFStringCreateWithCString(0, "NSFontNameAttribute", ascii);
    kFCFontFaceAttribute = CFStringCreateWithCString(0, "NSFontFaceAttribute", ascii);
    kFCFontSizeAttribute = CFStringCreateWithCString(0, "NSFontSizeAttribute", ascii);
    kFCFontVisibleNameAttribute = CFStringCreateWithCString(0, "NSFontVisibleNameAttribute", ascii);
    kFCFontCGColorAttribute = CFStringCreateWithCString(0, "FCFontCGColorAttribute", ascii);
}
#endif
