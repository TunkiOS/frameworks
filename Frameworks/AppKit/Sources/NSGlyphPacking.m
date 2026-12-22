#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

// QUIRK: only the native short packing is still written: each glyph as a
// 16-bit value in the machine's order, its high bits dropped, then a zero
// value, the count of bytes returned; any other packing writes nothing and
// returns 0 (macOS 27.0.1, each packing from 0 to 6). Pinned by
// ServiceFunctionTests.
NSInteger NSConvertGlyphsToPackedGlyphs(NSGlyph *glBuf, NSInteger count, NSMultibyteGlyphPacking packing, char *packedGlyphs) {
    if (packing != NSNativeShortGlyphPacking || count < 0) return 0;
    for (NSInteger index = 0; index < count; index++) {
        uint16_t value = (uint16_t)glBuf[index];
        memcpy(packedGlyphs + index * 2, &value, 2);
    }
    memset(packedGlyphs + count * 2, 0, 2);
    return (count + 1) * 2;
}

#pragma clang diagnostic pop
#endif
