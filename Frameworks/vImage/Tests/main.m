// Tests of vImage through its public interface. They hold for the system's library too: compiled with SYSTEM defined and linked
// to Accelerate, the program tests that. What was observed is of macOS 27.0.
#ifdef SYSTEM
#import <Accelerate/Accelerate.h>
#else
#import <vImage/vImage.h>
#endif
#import <CoreGraphics/CoreGraphics.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

// What the tests themselves call of other frameworks.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"\n.linker_option \"-framework\", \"CoreVideo\"");
#pragma clang diagnostic ignored "-Wnonnull"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)
#define NEAR(a, b, tolerance) \
    do { \
        double left = (a), right = (b); \
        checks++; \
        if (!(fabs(left - right) <= (tolerance))) failures++, fprintf(stderr, "FAIL line %d: %s is %.9g, not %.9g\n", __LINE__, #a, left, right); \
    } while (0)

enum { W = 8, H = 6 };

/// A buffer of W by H pixels of `size` bytes, with rows a little longer than they need to be.
static vImage_Buffer Make(size_t size) {
    size_t row = W * size + 12;
    return (vImage_Buffer){calloc(H, row), H, W, row};
}
#define AT(type, buffer, x, y) (((type *)((char *)(buffer).data + (y) * (buffer).rowBytes))[x])
#define EACH for (int y = 0; y < H; y++) for (int x = 0; x < W; x++)

static uint8_t Value(int x, int y, int channel) { return (uint8_t)(x * 29 + y * 53 + channel * 71 + 7); }
static vImage_Buffer Planar(int channel) { vImage_Buffer b = Make(1); EACH AT(uint8_t, b, x, y) = Value(x, y, channel); return b; }
static vImage_Buffer Color(void) { vImage_Buffer b = Make(4); EACH for (int c = 0; c < 4; c++) AT(uint8_t, b, x * 4 + c, y) = Value(x, y, c); return b; }
static vImage_Buffer Floats(void) { vImage_Buffer b = Make(4); EACH AT(float, b, x, y) = Value(x, y, 0) / 255.0f; return b; }

static int Round8(double v) { return v <= 0 ? 0 : v >= 255 ? 255 : (int)(v + 0.5); }

// MARK: - Buffers

static void TestBuffers(void) {
    vImage_Buffer made = {0};
    CHECK(vImageBuffer_Init(&made, 5, 7, 32, kvImageNoFlags) == kvImageNoError);
    CHECK(made.data != NULL && made.height == 5 && made.width == 7 && made.rowBytes == 32 && (uintptr_t)made.data % 16 == 0);
    free(made.data);
    // Told not to allocate, it answers the alignment to use. Rows under 64 bytes are padded to 16 bytes, longer ones to 128.
    vImage_Buffer sized = {0};
    CHECK(vImageBuffer_Init(&sized, 5, 7, 32, kvImageNoAllocate) == 16 && sized.data == NULL && sized.rowBytes == 32 && sized.height == 5 && sized.width == 7);
    const struct { int width, bits; size_t row; vImage_Error alignment; } rows[] = {{1, 8, 16, 16}, {16, 8, 16, 16}, {17, 8, 32, 16}, {49, 8, 64, 16}, {63, 8, 64, 16}, {64, 8, 128, 128},
        {128, 8, 128, 128}, {129, 8, 256, 128}, {1000, 8, 1024, 128}, {13, 32, 64, 16}, {19, 32, 128, 128}, {37, 32, 256, 128}, {9, 1, 16, 16}, {3, 12, 16, 16}, {0, 8, 0, 16}, {7, 0, 0, 16}};
    for (size_t n = 0; n < sizeof rows / sizeof *rows; n++) {
        CHECK(vImageBuffer_Init(&sized, 5, rows[n].width, rows[n].bits, kvImageNoAllocate) == rows[n].alignment); CHECK(sized.rowBytes == rows[n].row);
    }
    CHECK(vImageBuffer_Init(&sized, 3, 100, 8, kvImageNoFlags) == kvImageNoError && sized.rowBytes == 128 && (uintptr_t)sized.data % 128 == 0);
    free(sized.data);

    vImage_Buffer source = Color(), copy = Make(4);
    CHECK(vImageCopyBuffer(&source, &copy, 4, kvImageNoFlags) == kvImageNoError);
    EACH CHECK(AT(uint32_t, copy, x, y) == AT(uint32_t, source, x, y));
    AT(uint8_t, copy, W * 4, 0) = 0; // the bytes past the row's pixels stay as they were
    CHECK(vImageCopyBuffer(&source, &copy, 4, kvImageNoFlags) == kvImageNoError && AT(uint8_t, copy, W * 4, 0) == 0);
    vImage_Buffer smaller = source; smaller.width = W - 1;
    CHECK(vImageCopyBuffer(&smaller, &copy, 4, kvImageNoFlags) == kvImageBufferSizeMismatch);
    CHECK(vImagePermuteChannels_ARGB8888(&smaller, &copy, (const uint8_t[4]){0, 1, 2, 3}, kvImageNoFlags) == kvImageRoiLargerThanInputBuffer);
    vImage_Buffer larger = source; larger.height = H - 1; // a destination smaller than its source takes the source's corner
    CHECK(vImageCopyBuffer(&source, &larger, 4, kvImageNoFlags) == kvImageNoError);
    free(source.data); free(copy.data);
}

// MARK: - Channels and formats

static void TestChannels(void) {
    vImage_Buffer argb = Color(), out = Make(4), plane = Make(1), other = Planar(3), rgb = Make(3);
    const uint8_t map[4] = {3, 2, 1, 0};
    CHECK(vImagePermuteChannels_ARGB8888(&argb, &out, map, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == Value(x, y, 3 - c));
    CHECK(vImagePermuteChannels_ARGB8888(&argb, &argb, (const uint8_t[4]){0, 1, 2, 3}, kvImageNoFlags) == kvImageNoError); // in place

    for (long channel = 0; channel < 4; channel++) {
        CHECK(vImageExtractChannel_ARGB8888(&argb, &plane, channel, kvImageNoFlags) == kvImageNoError);
        EACH CHECK(AT(uint8_t, plane, x, y) == Value(x, y, (int)channel));
    }
    // The mask's high bit of four is the first channel.
    CHECK(vImageOverwriteChannels_ARGB8888(&other, &argb, &out, 0x4, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == (c == 1 ? Value(x, y, 3) : Value(x, y, c)));
    CHECK(vImageOverwriteChannelsWithScalar_ARGB8888(200, &argb, &out, 0x9, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == (c == 0 || c == 3 ? 200 : Value(x, y, c)));
    CHECK(vImageOverwriteChannelsWithPixel_ARGB8888((const uint8_t[4]){1, 2, 3, 4}, &argb, &out, 0x3, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == (c >= 2 ? c + 1 : Value(x, y, c)));
    vImage_Buffer second = Make(4); EACH AT(uint32_t, second, x, y) = 0x01020304;
    CHECK(vImageSelectChannels_ARGB8888(&second, &argb, &out, 0x8, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == (c == 0 ? AT(uint8_t, second, x * 4, y) : Value(x, y, c)));
    CHECK(vImageOverwriteChannelsWithScalar_Planar8(9, &plane, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, plane, x, y) == 9);

    CHECK(vImageConvert_ARGB8888toRGB888(&argb, &rgb, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, rgb, x * 3 + c, y) == Value(x, y, c + 1));
    CHECK(vImageConvert_RGBA8888toRGB888(&argb, &rgb, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, rgb, x * 3 + c, y) == Value(x, y, c));
    CHECK(vImageConvert_BGRA8888toRGB888(&argb, &rgb, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, rgb, x * 3 + c, y) == Value(x, y, 2 - c));
    CHECK(vImageConvert_RGB888toARGB8888(&rgb, NULL, 77, &out, false, kvImageNoFlags) == kvImageNoError);
    EACH { CHECK(AT(uint8_t, out, x * 4, y) == 77); for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, out, x * 4 + c + 1, y) == AT(uint8_t, rgb, x * 3 + c, y)); }
    CHECK(vImageConvert_RGB888toRGBA8888(&rgb, &other, 0, &out, false, kvImageNoFlags) == kvImageNoError); // alpha from a plane
    EACH { CHECK(AT(uint8_t, out, x * 4 + 3, y) == Value(x, y, 3)); CHECK(AT(uint8_t, out, x * 4, y) == AT(uint8_t, rgb, x * 3, y)); }
    CHECK(vImageConvert_RGB888toARGB8888(&rgb, NULL, 128, &out, true, kvImageNoFlags) == kvImageNoError); // premultiplied on the way
    EACH for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, out, x * 4 + c + 1, y) == (AT(uint8_t, rgb, x * 3 + c, y) * 128 + 127) / 255);
    // Flattened onto a background, premultiplied or not.
    const uint8_t background[4] = {255, 10, 200, 90};
    CHECK(vImageFlatten_ARGB8888ToRGB888(&argb, &rgb, background, true, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) if (Value(x, y, c + 1) <= Value(x, y, 0)) // a colour above its alpha isn't premultiplied
        CHECK(abs(AT(uint8_t, rgb, x * 3 + c, y) - Round8(Value(x, y, c + 1) + background[c + 1] * (255 - Value(x, y, 0)) / 255.0)) <= 1);
    CHECK(vImageFlatten_ARGB8888ToRGB888(&argb, &rgb, background, false, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) CHECK(abs(AT(uint8_t, rgb, x * 3 + c, y) - Round8((Value(x, y, c + 1) * Value(x, y, 0) + background[c + 1] * (255 - Value(x, y, 0))) / 255.0)) <= 1);

    uint8_t alpha[256], red[256], green[256], blue[256];
    for (int n = 0; n < 256; n++) { alpha[n] = 255 - n; red[n] = n / 2; green[n] = (uint8_t)(n * 3); blue[n] = n; }
    CHECK(vImageTableLookUp_ARGB8888(&argb, &out, alpha, red, green, NULL, kvImageNoFlags) == kvImageNoError); // no table, no change
    EACH { CHECK(AT(uint8_t, out, x * 4, y) == 255 - Value(x, y, 0)); CHECK(AT(uint8_t, out, x * 4 + 1, y) == Value(x, y, 1) / 2);
           CHECK(AT(uint8_t, out, x * 4 + 2, y) == (uint8_t)(Value(x, y, 2) * 3)); CHECK(AT(uint8_t, out, x * 4 + 3, y) == Value(x, y, 3)); }
    vImage_Buffer gray = Planar(0);
    CHECK(vImageTableLookUp_Planar8(&gray, &plane, alpha, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, plane, x, y) == 255 - Value(x, y, 0));
    free(argb.data); free(out.data); free(plane.data); free(other.data); free(rgb.data); free(second.data); free(gray.data);
}

static void TestDepths(void) {
    vImage_Buffer gray = Planar(0), floats = Make(4), back = Make(1), wide = Make(2), half = Make(2);
    CHECK(vImageConvert_Planar8toPlanarF(&gray, &floats, 2, -1, kvImageNoFlags) == kvImageNoError);
    EACH NEAR(AT(float, floats, x, y), Value(x, y, 0) * 3 / 255.0 - 1, 1e-6);
    CHECK(vImageConvert_PlanarFtoPlanar8(&floats, &back, 2, -1, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, back, x, y) == Value(x, y, 0));
    AT(float, floats, 0, 0) = 5; AT(float, floats, 1, 0) = -3; AT(float, floats, 2, 0) = 0.5f; // clamped, and rounded to the nearest
    CHECK(vImageConvert_PlanarFtoPlanar8(&floats, &back, 1, 0, kvImageNoFlags) == kvImageNoError);
    CHECK(AT(uint8_t, back, 0, 0) == 255 && AT(uint8_t, back, 1, 0) == 0 && AT(uint8_t, back, 2, 0) == 128);
    CHECK(vImageClip_PlanarF(&floats, &floats, 1, 0, kvImageNoFlags) == kvImageNoError); CHECK(AT(float, floats, 0, 0) == 1 && AT(float, floats, 1, 0) == 0);

    CHECK(vImageConvert_Planar8To16U(&gray, &wide, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, wide, x, y) == Value(x, y, 0) * 257);
    CHECK(vImageConvert_16UToPlanar8(&wide, &back, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, back, x, y) == Value(x, y, 0));
    AT(uint16_t, wide, 0, 0) = 128; AT(uint16_t, wide, 1, 0) = 129; AT(uint16_t, wide, 2, 0) = 65535 - 128;
    CHECK(vImageConvert_16UToPlanar8(&wide, &back, kvImageNoFlags) == kvImageNoError);
    CHECK(AT(uint8_t, back, 0, 0) == 0 && AT(uint8_t, back, 1, 0) == 1 && AT(uint8_t, back, 2, 0) == 255);
    CHECK(vImageConvert_16UToF(&wide, &floats, 0.25f, 2, kvImageNoFlags) == kvImageNoError); NEAR(AT(float, floats, 3, 2), AT(uint16_t, wide, 3, 2) * 2 + 0.25, 1e-2);
    CHECK(vImageConvert_FTo16U(&floats, &half, 0.25f, 2, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, half, x, y) == AT(uint16_t, wide, x, y));

    // Half precision: 1 is 0x3c00, and a half goes there and back unchanged.
    vImage_Buffer ones = Floats();
    CHECK(vImageConvert_PlanarFtoPlanar16F(&ones, &half, kvImageNoFlags) == kvImageNoError);
    CHECK(vImageConvert_Planar16FtoPlanarF(&half, &floats, kvImageNoFlags) == kvImageNoError); EACH NEAR(AT(float, floats, x, y), AT(float, ones, x, y), 3e-4);
    AT(float, ones, 0, 0) = 1; AT(float, ones, 1, 0) = -2; AT(float, ones, 2, 0) = 0; AT(float, ones, 3, 0) = 65536; AT(float, ones, 4, 0) = 0.5f;
    CHECK(vImageConvert_PlanarFtoPlanar16F(&ones, &half, kvImageNoFlags) == kvImageNoError);
    CHECK(AT(uint16_t, half, 0, 0) == 0x3c00 && AT(uint16_t, half, 1, 0) == 0xc000 && AT(uint16_t, half, 2, 0) == 0 && AT(uint16_t, half, 3, 0) == 0x7c00 && AT(uint16_t, half, 4, 0) == 0x3800);
    CHECK(vImageConvert_Planar8toPlanar16F(&gray, &half, kvImageNoFlags) == kvImageNoError);
    CHECK(vImageConvert_Planar16FtoPlanarF(&half, &floats, kvImageNoFlags) == kvImageNoError); EACH NEAR(AT(float, floats, x, y), Value(x, y, 0) / 255.0, 3e-4);
    CHECK(vImageConvert_Planar16FtoPlanar8(&half, &back, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, back, x, y) == Value(x, y, 0));
    CHECK(vImageConvert_16Uto16F(&wide, &half, kvImageNoFlags) == kvImageNoError);
    CHECK(vImageConvert_Planar16FtoPlanarF(&half, &floats, kvImageNoFlags) == kvImageNoError); NEAR(AT(float, floats, 5, 3), AT(uint16_t, wide, 5, 3) / 65535.0, 3e-4);

    // Five and six bits widen by repeating their high bits.
    vImage_Buffer packed = Make(2), argb = Make(4);
    EACH AT(uint16_t, packed, x, y) = (uint16_t)(x * 4099 + y * 9001 + 77);
    CHECK(vImageConvert_RGB565toARGB8888(200, &packed, &argb, kvImageNoFlags) == kvImageNoError);
    EACH { uint16_t p = AT(uint16_t, packed, x, y); int r = p >> 11, g = (p >> 5) & 63, b = p & 31;
           CHECK(AT(uint8_t, argb, x * 4, y) == 200); CHECK(AT(uint8_t, argb, x * 4 + 1, y) == (r * 255 + 15) / 31);
           CHECK(AT(uint8_t, argb, x * 4 + 2, y) == (g * 255 + 31) / 63); CHECK(AT(uint8_t, argb, x * 4 + 3, y) == (b * 255 + 15) / 31); }
    vImage_Buffer again = Make(2);
    CHECK(vImageConvert_ARGB8888toRGB565(&argb, &again, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, again, x, y) == AT(uint16_t, packed, x, y));
    CHECK(vImageConvert_RGB565toRGBA8888(200, &packed, &argb, kvImageNoFlags) == kvImageNoError); CHECK(AT(uint8_t, argb, 3, 0) == 200);
    CHECK(vImageConvert_RGBA8888toRGB565(&argb, &again, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, again, x, y) == AT(uint16_t, packed, x, y));
    CHECK(vImageConvert_RGB565toBGRA8888(200, &packed, &argb, kvImageNoFlags) == kvImageNoError);
    CHECK(vImageConvert_BGRA8888toRGB565(&argb, &again, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, again, x, y) == AT(uint16_t, packed, x, y));
    CHECK(vImageConvert_ARGB1555toARGB8888(&packed, &argb, kvImageNoFlags) == kvImageNoError);
    EACH { uint16_t p = AT(uint16_t, packed, x, y); CHECK(AT(uint8_t, argb, x * 4, y) == (p >> 15 ? 255 : 0)); CHECK(AT(uint8_t, argb, x * 4 + 1, y) == (((p >> 10) & 31) * 255 + 15) / 31); }
    CHECK(vImageConvert_ARGB8888toARGB1555(&argb, &again, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, again, x, y) == AT(uint16_t, packed, x, y));

    // Packed bits, the first pixel in the high bits of each byte.
    vImage_Buffer bits = {(uint8_t[]){0xA5, 0xFF, 0x1B, 0x00, 0xC3, 0x00}, 2, 8, 3}, opened = {calloc(2, 8), 2, 8, 8};
    CHECK(vImageConvert_Planar1toPlanar8(&bits, &opened, kvImageNoFlags) == kvImageNoError);
    const uint8_t one[8] = {255, 0, 255, 0, 0, 255, 0, 255}; for (int x = 0; x < 8; x++) CHECK(AT(uint8_t, opened, x, 0) == one[x]);
    opened.width = 4;
    CHECK(vImageConvert_Planar2toPlanar8(&bits, &opened, kvImageNoFlags) == kvImageNoError);
    CHECK(AT(uint8_t, opened, 0, 0) == 170 && AT(uint8_t, opened, 1, 0) == 170 && AT(uint8_t, opened, 2, 0) == 85 && AT(uint8_t, opened, 3, 0) == 85);
    opened.width = 2;
    CHECK(vImageConvert_Planar4toPlanar8(&bits, &opened, kvImageNoFlags) == kvImageNoError);
    CHECK(AT(uint8_t, opened, 0, 0) == 170 && AT(uint8_t, opened, 1, 0) == 85 && AT(uint8_t, opened, 0, 1) == 0 && AT(uint8_t, opened, 1, 1) == 0);
    free(opened.data);
    free(gray.data); free(floats.data); free(back.data); free(wide.data); free(half.data); free(ones.data); free(packed.data); free(argb.data); free(again.data);
}

// MARK: - Alpha

static void TestAlpha(void) {
    vImage_Buffer argb = Color(), bottom = Make(4), out = Make(4), gray = Planar(1), alpha = Planar(0), plane = Make(1);
    EACH for (int c = 0; c < 4; c++) AT(uint8_t, bottom, x * 4 + c, y) = Value(y, x, c + 2);
    CHECK(vImagePremultiplyData_ARGB8888(&argb, &out, kvImageNoFlags) == kvImageNoError);
    EACH { int a = Value(x, y, 0); CHECK(AT(uint8_t, out, x * 4, y) == a); for (int c = 1; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == (Value(x, y, c) * a + 127) / 255); }
    CHECK(vImagePremultiplyData_RGBA8888(&argb, &out, kvImageNoFlags) == kvImageNoError);
    EACH { int a = Value(x, y, 3); CHECK(AT(uint8_t, out, x * 4 + 3, y) == a); for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == (Value(x, y, c) * a + 127) / 255); }
    CHECK(vImagePremultiplyData_Planar8(&gray, &alpha, &plane, kvImageNoFlags) == kvImageNoError);
    EACH CHECK(AT(uint8_t, plane, x, y) == (Value(x, y, 1) * Value(x, y, 0) + 127) / 255);
    CHECK(vImageUnpremultiplyData_ARGB8888(&argb, &out, kvImageNoFlags) == kvImageNoError);
    EACH { int a = Value(x, y, 0); for (int c = 1; c < 4; c++) { int v = Value(x, y, c); CHECK(AT(uint8_t, out, x * 4 + c, y) == (a == 0 ? 0 : v >= a ? 255 : (v * 255 + a / 2) / a)); } }

    CHECK(vImagePremultipliedAlphaBlend_ARGB8888(&argb, &bottom, &out, kvImageNoFlags) == kvImageNoError);
    EACH { int a = Value(x, y, 0); for (int c = 0; c < 4; c++) CHECK(abs(AT(uint8_t, out, x * 4 + c, y) - Round8(Value(x, y, c) + AT(uint8_t, bottom, x * 4 + c, y) * (255 - a) / 255.0)) <= 1); } // the sum stops at 255
    CHECK(vImagePremultipliedConstAlphaBlend_ARGB8888(&argb, 100, &bottom, &out, kvImageNoFlags) == kvImageNoError);
    EACH { int top = (Value(x, y, 0) * 100 + 127) / 255; CHECK(abs(AT(uint8_t, out, x * 4, y) - (top + (AT(uint8_t, bottom, x * 4, y) * (255 - top) + 127) / 255)) <= 1); }
    CHECK(vImageAlphaBlend_ARGB8888(&argb, &bottom, &out, kvImageNoFlags) == kvImageNoError);
    EACH { double a = Value(x, y, 0) / 255.0, b = AT(uint8_t, bottom, x * 4, y) / 255.0, result = a + b * (1 - a);
           CHECK(abs(AT(uint8_t, out, x * 4, y) - Round8(result * 255)) <= 1);
           if (result > 0.2) CHECK(abs(AT(uint8_t, out, x * 4 + 1, y) - Round8((Value(x, y, 1) * a + AT(uint8_t, bottom, x * 4 + 1, y) * b * (1 - a)) / result)) <= 2); }
    CHECK(vImageAlphaBlend_NonpremultipliedToPremultiplied_ARGB8888(&argb, &bottom, &out, kvImageNoFlags) == kvImageNoError);
    EACH { int a = Value(x, y, 0); CHECK(abs(AT(uint8_t, out, x * 4 + 2, y) - (uint8_t)Round8((Value(x, y, 2) * a + AT(uint8_t, bottom, x * 4 + 2, y) * (255 - a)) / 255.0)) <= 1); }

    // The blend modes work on premultiplied RGBA.
    vImage_Buffer top = Make(4), under = Make(4);
    EACH { int ta = 128 + x * 10, ba = 255 - y * 20; AT(uint8_t, top, x * 4 + 3, y) = ta; AT(uint8_t, under, x * 4 + 3, y) = ba;
           for (int c = 0; c < 3; c++) { AT(uint8_t, top, x * 4 + c, y) = Value(x, y, c) * ta / 255; AT(uint8_t, under, x * 4 + c, y) = Value(y, x, c) * ba / 255; } }
    CHECK(vImagePremultipliedAlphaBlendMultiply_RGBA8888(&top, &under, &out, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) { double s = AT(uint8_t, top, x * 4 + c, y), d = AT(uint8_t, under, x * 4 + c, y), sa = AT(uint8_t, top, x * 4 + 3, y), da = AT(uint8_t, under, x * 4 + 3, y);
        CHECK(abs(AT(uint8_t, out, x * 4 + c, y) - Round8((s * d + s * (255 - da) + d * (255 - sa)) / 255)) <= 2); }
    CHECK(vImagePremultipliedAlphaBlendScreen_RGBA8888(&top, &under, &out, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) { double s = AT(uint8_t, top, x * 4 + c, y), d = AT(uint8_t, under, x * 4 + c, y); CHECK(abs(AT(uint8_t, out, x * 4 + c, y) - Round8(s + d - s * d / 255)) <= 2); }
    CHECK(vImagePremultipliedAlphaBlendDarken_RGBA8888(&top, &under, &out, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) { double s = AT(uint8_t, top, x * 4 + c, y), d = AT(uint8_t, under, x * 4 + c, y), sa = AT(uint8_t, top, x * 4 + 3, y), da = AT(uint8_t, under, x * 4 + 3, y);
        CHECK(abs(AT(uint8_t, out, x * 4 + c, y) - Round8(fmin(s + d * (255 - sa) / 255, d + s * (255 - da) / 255))) <= 2); }
    CHECK(vImagePremultipliedAlphaBlendLighten_RGBA8888(&top, &under, &out, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) { double s = AT(uint8_t, top, x * 4 + c, y), d = AT(uint8_t, under, x * 4 + c, y), sa = AT(uint8_t, top, x * 4 + 3, y), da = AT(uint8_t, under, x * 4 + 3, y);
        CHECK(abs(AT(uint8_t, out, x * 4 + c, y) - Round8(fmax(s + d * (255 - sa) / 255, d + s * (255 - da) / 255))) <= 2); }
    free(argb.data); free(bottom.data); free(out.data); free(gray.data); free(alpha.data); free(plane.data); free(top.data); free(under.data);
}

// MARK: - Neighbourhoods

static int Edge(int v, int limit) { return v < 0 ? 0 : v >= limit ? limit - 1 : v; }

static void TestConvolution(void) {
    vImage_Buffer gray = Planar(0), out = Make(1);
    const int16_t same[9] = {0, 0, 0, 0, 1, 0, 0, 0, 0}, blur[9] = {1, 2, 1, 2, 4, 2, 1, 2, 1}, lopsided[9] = {0, 0, 0, 0, 0, 3, 0, 0, 0};
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, same, 3, 3, 1, 0, kvImageEdgeExtend) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(x, y, 0));
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, blur, 3, 3, 16, 0, kvImageEdgeExtend) == kvImageNoError);
    EACH { int sum = 0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) sum += blur[(j + 1) * 3 + i + 1] * Value(Edge(x + i, W), Edge(y + j, H), 0);
           CHECK(AT(uint8_t, out, x, y) == (sum + 8) / 16); }
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, blur, 3, 3, 16, 50, kvImageBackgroundColorFill) == kvImageNoError);
    EACH { int sum = 0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { int u = x + i, v = y + j; sum += blur[(j + 1) * 3 + i + 1] * (u < 0 || u >= W || v < 0 || v >= H ? 50 : Value(u, v, 0)); }
           CHECK(AT(uint8_t, out, x, y) == (sum + 8) / 16); }
    for (int n = 0; n < W; n++) AT(uint8_t, out, n, 0) = 1;
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, blur, 3, 3, 16, 0, kvImageCopyInPlace) == kvImageNoError); // the border keeps the source
    for (int n = 0; n < W; n++) CHECK(AT(uint8_t, out, n, 0) == Value(n, 0, 0));
    // Which way the kernel lies: the weight right of the centre takes the pixel to the right.
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, lopsided, 3, 3, 3, 0, kvImageEdgeExtend) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(Edge(x + 1, W), y, 0));
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, blur, 2, 3, 16, 0, kvImageEdgeExtend) == kvImageInvalidKernelSize);
    CHECK(vImageConvolve_Planar8(&gray, &out, NULL, 0, 0, blur, 3, 3, 16, 0, kvImageNoFlags) == kvImageInvalidEdgeStyle);
    CHECK(vImageConvolveWithBias_Planar8(&gray, &out, NULL, 0, 0, same, 3, 3, 1, 20, 0, kvImageEdgeExtend) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Round8(Value(x, y, 0) + 20));

    CHECK(vImageBoxConvolve_Planar8(&gray, &out, NULL, 0, 0, 3, 3, 0, kvImageEdgeExtend) == kvImageNoError);
    EACH { int sum = 0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) sum += Value(Edge(x + i, W), Edge(y + j, H), 0); CHECK(abs(AT(uint8_t, out, x, y) - (sum + 4) / 9) <= 1); }
    CHECK(vImageTentConvolve_Planar8(&gray, &out, NULL, 0, 0, 3, 3, 0, kvImageEdgeExtend) == kvImageNoError);
    EACH { int sum = 0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) sum += blur[(j + 1) * 3 + i + 1] * Value(Edge(x + i, W), Edge(y + j, H), 0); CHECK(abs(AT(uint8_t, out, x, y) - (sum + 8) / 16) <= 1); }

    vImage_Buffer floats = Floats(), outF = Make(4);
    const float weights[9] = {0, 0.25f, 0, 0.25f, 0, 0.25f, 0, 0.25f, 0};
    CHECK(vImageConvolve_PlanarF(&floats, &outF, NULL, 0, 0, weights, 3, 3, 0, kvImageEdgeExtend) == kvImageNoError);
    EACH NEAR(AT(float, outF, x, y), (Value(Edge(x - 1, W), y, 0) + Value(Edge(x + 1, W), y, 0) + Value(x, Edge(y - 1, H), 0) + Value(x, Edge(y + 1, H), 0)) / 1020.0, 1e-5);

    // The greatest and the least of a neighbourhood; a kernel of zeros dilates and erodes the same way.
    CHECK(vImageMax_Planar8(&gray, &out, NULL, 0, 0, 3, 3, kvImageNoFlags) == kvImageNoError);
    EACH { int best = 0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { int u = x + i, v = y + j; if (u >= 0 && u < W && v >= 0 && v < H && Value(u, v, 0) > best) best = Value(u, v, 0); } CHECK(AT(uint8_t, out, x, y) == best); }
    CHECK(vImageMin_Planar8(&gray, &out, NULL, 0, 0, 3, 3, kvImageNoFlags) == kvImageNoError);
    EACH { int best = 255; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { int u = x + i, v = y + j; if (u >= 0 && u < W && v >= 0 && v < H && Value(u, v, 0) < best) best = Value(u, v, 0); } CHECK(AT(uint8_t, out, x, y) == best); }
    const unsigned char flat[9] = {0};
    CHECK(vImageDilate_Planar8(&gray, &out, 0, 0, flat, 3, 3, kvImageNoFlags) == kvImageNoError);
    for (int y = 1; y < H - 1; y++) for (int x = 1; x < W - 1; x++) { int best = 0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) if (Value(x + i, y + j, 0) > best) best = Value(x + i, y + j, 0); CHECK(AT(uint8_t, out, x, y) == best); }
    CHECK(vImageErode_Planar8(&gray, &out, 0, 0, flat, 3, 3, kvImageNoFlags) == kvImageNoError);
    for (int y = 1; y < H - 1; y++) for (int x = 1; x < W - 1; x++) { int best = 255; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) if (Value(x + i, y + j, 0) < best) best = Value(x + i, y + j, 0); CHECK(AT(uint8_t, out, x, y) == best); }
    free(gray.data); free(out.data); free(floats.data); free(outF.data);
}

// MARK: - Geometry

static void TestGeometry(void) {
    vImage_Buffer gray = Planar(0), out = Make(1), argb = Color(), outColor = Make(4);
    CHECK(vImageHorizontalReflect_Planar8(&gray, &out, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(W - 1 - x, y, 0));
    CHECK(vImageVerticalReflect_Planar8(&gray, &out, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(x, H - 1 - y, 0));
    CHECK(vImageHorizontalReflect_ARGB8888(&argb, &outColor, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint32_t, outColor, x, y) == AT(uint32_t, argb, W - 1 - x, y));
    CHECK(vImageVerticalReflect_ARGB8888(&argb, &outColor, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint32_t, outColor, x, y) == AT(uint32_t, argb, x, H - 1 - y));

    CHECK(vImageRotate90_Planar8(&gray, &out, kRotate0DegreesClockwise, 0, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(x, y, 0));
    CHECK(vImageRotate90_Planar8(&gray, &out, kRotate180DegreesClockwise, 0, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(W - 1 - x, H - 1 - y, 0));
    // A quarter turn into a buffer of the turned shape: the constants count counterclockwise.
    vImage_Buffer tall = {calloc(W, H), W, H, H};
    CHECK(vImageRotate90_Planar8(&gray, &tall, kRotate90DegreesCounterClockwise, 0, kvImageNoFlags) == kvImageNoError);
    for (int y = 0; y < W; y++) for (int x = 0; x < H; x++) CHECK(AT(uint8_t, tall, x, y) == Value(W - 1 - y, x, 0));
    CHECK(vImageRotate90_Planar8(&gray, &tall, kRotate90DegreesClockwise, 0, kvImageNoFlags) == kvImageNoError);
    for (int y = 0; y < W; y++) for (int x = 0; x < H; x++) CHECK(AT(uint8_t, tall, x, y) == Value(y, H - 1 - x, 0));
    free(tall.data);

    // Resampling: the same size gives the same image, and one colour stays one colour at any size.
    CHECK(vImageScale_Planar8(&gray, &out, NULL, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(x, y, 0));
    CHECK(vImageScale_ARGB8888(&argb, &outColor, NULL, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint32_t, outColor, x, y) == AT(uint32_t, argb, x, y));
    vImage_Buffer even = Make(1), big = {calloc(15, 21), 15, 21, 21}, little = {calloc(3, 5), 3, 5, 5};
    EACH AT(uint8_t, even, x, y) = 140;
    CHECK(vImageScale_Planar8(&even, &big, NULL, kvImageNoFlags) == kvImageNoError); for (int n = 0; n < 15 * 21; n++) CHECK(((uint8_t *)big.data)[n] == 140);
    CHECK(vImageScale_Planar8(&even, &little, NULL, kvImageHighQualityResampling) == kvImageNoError); for (int n = 0; n < 15; n++) CHECK(((uint8_t *)little.data)[n] == 140);
    CHECK(vImageRotate_Planar8(&gray, &out, NULL, 0, 0, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(x, y, 0));
    CHECK(vImageRotate_Planar8(&even, &out, NULL, 0.3f, 140, kvImageBackgroundColorFill) == kvImageNoError); EACH CHECK(abs(AT(uint8_t, out, x, y) - 140) <= 1);
    const vImage_CGAffineTransform still = {1, 0, 0, 1, 0, 0}, moved = {1, 0, 0, 1, 2, 1};
    CHECK(vImageAffineWarpCG_Planar8(&gray, &out, NULL, &still, 0, kvImageBackgroundColorFill) == kvImageNoError); EACH CHECK(AT(uint8_t, out, x, y) == Value(x, y, 0));
    // A whole-pixel move: x to the right, and y up, as the image's rows run top down while the transform's y runs up.
    CHECK(vImageAffineWarpCG_Planar8(&gray, &out, NULL, &moved, 9, kvImageBackgroundColorFill) == kvImageNoError);
    EACH CHECK(AT(uint8_t, out, x, y) == (x >= 2 && y + 1 < H ? Value(x - 2, y + 1, 0) : 9));
    free(gray.data); free(out.data); free(argb.data); free(outColor.data); free(even.data); free(big.data); free(little.data);
}

// MARK: - Histograms and transforms

static void TestHistograms(void) {
    vImage_Buffer gray = Planar(0), out = Make(1), argb = Color();
    vImagePixelCount counts[256] = {0}, expected[256] = {0}; EACH expected[Value(x, y, 0)]++;
    CHECK(vImageHistogramCalculation_Planar8(&gray, counts, kvImageNoFlags) == kvImageNoError); CHECK(memcmp(counts, expected, sizeof counts) == 0);
    vImagePixelCount a[256], r[256], g[256], b[256], *each[4] = {a, r, g, b};
    CHECK(vImageHistogramCalculation_ARGB8888(&argb, each, kvImageNoFlags) == kvImageNoError);
    vImagePixelCount total = 0, greens[256] = {0}; EACH greens[Value(x, y, 2)]++; for (int n = 0; n < 256; n++) total += a[n];
    CHECK(total == W * H && memcmp(g, greens, sizeof greens) == 0);

    vImage_Buffer narrow = Make(1); EACH AT(uint8_t, narrow, x, y) = 100 + (x + y * W) % 50;
    CHECK(vImageContrastStretch_Planar8(&narrow, &out, kvImageNoFlags) == kvImageNoError);
    int least = 255, most = 0; EACH { int v = AT(uint8_t, out, x, y); if (v < least) least = v; if (v > most) most = v; }
    CHECK(least == 0 && most == 255); EACH CHECK(abs(AT(uint8_t, out, x, y) - Round8((AT(uint8_t, narrow, x, y) - 100) * 255.0 / 47)) <= 1);
    CHECK(vImageEqualization_Planar8(&narrow, &out, kvImageNoFlags) == kvImageNoError);
    EACH for (int v = 0; v < H; v++) for (int u = 0; u < W; u++) if (AT(uint8_t, narrow, x, y) < AT(uint8_t, narrow, u, v)) CHECK(AT(uint8_t, out, x, y) <= AT(uint8_t, out, u, v)); // order kept
    most = 0; EACH if (AT(uint8_t, out, x, y) > most) most = AT(uint8_t, out, x, y); CHECK(most == 255);
    free(gray.data); free(out.data); free(argb.data); free(narrow.data);
}

static void TestTransforms(void) {
    vImage_Buffer red = Planar(1), green = Planar(2), blue = Planar(3), luma = Make(1), second = Make(1), floats = Floats(), outF = Make(4), wide = Make(2);
    const vImage_Buffer sources[3] = {red, green, blue}, sinks[2] = {luma, second};
    const vImage_Buffer *in[3] = {&sources[0], &sources[1], &sources[2]}, *out[2] = {&sinks[0], &sinks[1]};
    // Each output plane takes one column of the matrix; there are as many columns as outputs.
    const int16_t matrix[6] = {54, 256, 183, 0, 19, -256}; const int16_t before[3] = {0, 0, 0}; const int32_t after[2] = {0, 128 * 256};
    CHECK(vImageMatrixMultiply_Planar8(in, out, 3, 2, matrix, 256, before, after, kvImageNoFlags) == kvImageNoError);
    EACH { CHECK(AT(uint8_t, luma, x, y) == Round8(floor((54 * Value(x, y, 1) + 183 * Value(x, y, 2) + 19 * Value(x, y, 3) + 128) / 256.0)));
           CHECK(AT(uint8_t, second, x, y) == Round8(floor((256 * Value(x, y, 1) - 256 * Value(x, y, 3) + 128 * 256 + 128) / 256.0))); }
    vImage_Buffer argb = Color(), turned = Make(4);
    const int16_t swap[16] = {256, 0, 0, 0, 0, 0, 0, 256, 0, 0, 256, 0, 0, 256, 0, 0};
    CHECK(vImageMatrixMultiply_ARGB8888(&argb, &turned, swap, 256, NULL, NULL, kvImageNoFlags) == kvImageNoError);
    EACH { CHECK(AT(uint8_t, turned, x * 4, y) == Value(x, y, 0)); CHECK(AT(uint8_t, turned, x * 4 + 1, y) == Value(x, y, 3)); CHECK(AT(uint8_t, turned, x * 4 + 3, y) == Value(x, y, 1)); }

    GammaFunction gamma = vImageCreateGammaFunction(2.2f, kvImageGamma_UseGammaValue, kvImageNoFlags); CHECK(gamma != NULL);
    CHECK(vImageGamma_PlanarF(&floats, &outF, gamma, kvImageNoFlags) == kvImageNoError); EACH NEAR(AT(float, outF, x, y), pow(Value(x, y, 0) / 255.0, 2.2), 1e-5);
    CHECK(vImageGamma_Planar8toPlanarF(&red, &outF, gamma, kvImageNoFlags) == kvImageNoError); EACH NEAR(AT(float, outF, x, y), pow(Value(x, y, 1) / 255.0, 2.2), 1e-5);
    CHECK(vImageGamma_PlanarFtoPlanar8(&floats, &luma, gamma, kvImageNoFlags) == kvImageNoError); EACH CHECK(abs(AT(uint8_t, luma, x, y) - Round8(255 * pow(Value(x, y, 0) / 255.0, 2.2))) <= 1);
    vImageDestroyGammaFunction(gamma);
    GammaFunction display = vImageCreateGammaFunction(0, kvImageGamma_sRGB_forward_half_precision, kvImageNoFlags); CHECK(display != NULL);
    CHECK(vImageGamma_PlanarF(&floats, &outF, display, kvImageNoFlags) == kvImageNoError);
    // Forward is from the encoded value to the linear one.
    EACH { double v = Value(x, y, 0) / 255.0; NEAR(AT(float, outF, x, y), v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4), 2e-3); }
    vImageDestroyGammaFunction(display);
    display = vImageCreateGammaFunction(0, kvImageGamma_sRGB_reverse_half_precision, kvImageNoFlags); CHECK(display != NULL);
    CHECK(vImageGamma_PlanarF(&floats, &outF, display, kvImageNoFlags) == kvImageNoError);
    EACH { double v = Value(x, y, 0) / 255.0; NEAR(AT(float, outF, x, y), v <= 0.0031308 ? 12.92 * v : 1.055 * pow(v, 1 / 2.4) - 0.055, 2e-3); }
    vImageDestroyGammaFunction(display);

    // One polynomial for each of two segments, lowest power first, and a boundary at each end and between.
    const float lower[2] = {0, 2}, upper[2] = {1, -1}, *pieces[2] = {lower, upper}, bounds[3] = {0, 0.5f, 1};
    CHECK(vImagePiecewisePolynomial_PlanarF(&floats, &outF, pieces, bounds, 1, 1, kvImageNoFlags) == kvImageNoError);
    EACH { double v = Value(x, y, 0) / 255.0; NEAR(AT(float, outF, x, y), v < 0.5 ? 2 * v : 1 - v, 1e-5); }
    // Below the boundary a line, and from it on a power of a line, plus a constant.
    const float exponential[3] = {2, 0.5f, 0.125f}, linear[2] = {0.5f, 0.25f};
    CHECK(vImagePiecewiseGamma_PlanarF(&floats, &outF, exponential, 2, linear, 0.25f, kvImageNoFlags) == kvImageNoError);
    EACH { double v = Value(x, y, 0) / 255.0; NEAR(AT(float, outF, x, y), v < 0.25 ? 0.5 * v + 0.25 : pow(2 * v + 0.5, 2) + 0.125, 1e-4); }

    uint16_t table[256]; for (int n = 0; n < 256; n++) table[n] = (uint16_t)(n * 200 + 3);
    CHECK(vImageLookupTable_Planar8toPlanar16(&red, &wide, table, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(uint16_t, wide, x, y) == table[Value(x, y, 1)]);
    float curve[256]; for (int n = 0; n < 256; n++) curve[n] = 1 - n / 255.0f;
    CHECK(vImageLookupTable_Planar8toPlanarF(&red, &outF, curve, kvImageNoFlags) == kvImageNoError); EACH CHECK(AT(float, outF, x, y) == curve[Value(x, y, 1)]);
    const float ramp[3] = {10, 20, 40};
    CHECK(vImageInterpolatedLookupTable_PlanarF(&floats, &outF, ramp, 3, 1, 0, kvImageNoFlags) == kvImageNoError);
    EACH { double v = Value(x, y, 0) / 255.0 * 2; NEAR(AT(float, outF, x, y), v < 1 ? 10 + 10 * v : 20 + 20 * (v - 1), 1e-3); }

    // A flood from a seed over its own value, by four neighbours or eight.
    uint8_t picture[5][5] = {{1, 1, 0, 0, 0}, {1, 0, 0, 1, 0}, {0, 0, 1, 1, 0}, {0, 1, 0, 0, 0}, {1, 0, 0, 0, 1}};
    vImage_Buffer field = {picture, 5, 5, 5};
    CHECK(vImageFloodFill_Planar8(&field, NULL, 0, 0, 7, 4, kvImageNoFlags) == kvImageNoError);
    CHECK(picture[0][0] == 7 && picture[0][1] == 7 && picture[1][0] == 7 && picture[1][3] == 1 && picture[4][0] == 1 && picture[0][2] == 0);
    CHECK(vImageFloodFill_Planar8(&field, NULL, 3, 1, 9, 8, kvImageNoFlags) == kvImageNoError);
    CHECK(picture[1][3] == 9 && picture[2][2] == 9 && picture[2][3] == 9 && picture[3][1] == 9 && picture[4][0] == 9 && picture[4][4] == 1 && picture[0][0] == 7);
    free(red.data); free(green.data); free(blue.data); free(luma.data); free(second.data); free(floats.data); free(outF.data); free(wide.data); free(argb.data); free(turned.data);
}

// MARK: - Y'CbCr

static void TestVideo(void) {
    CHECK(kvImage_YpCbCrToARGBMatrix_ITU_R_601_4 != NULL && kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2 != NULL);
    NEAR(kvImage_YpCbCrToARGBMatrix_ITU_R_601_4->Yp, 1, 1e-6); NEAR(kvImage_YpCbCrToARGBMatrix_ITU_R_601_4->Cr_R, 1.402, 1e-6); NEAR(kvImage_YpCbCrToARGBMatrix_ITU_R_601_4->Cb_B, 1.772, 1e-6);
    NEAR(kvImage_YpCbCrToARGBMatrix_ITU_R_709_2->Cr_R, 1.5748, 1e-6); NEAR(kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4->R_Yp, 0.299, 1e-6); NEAR(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2->G_Yp, 0.7152, 1e-6);
    const vImage_YpCbCrPixelRange video = {16, 128, 235, 240, 235, 16, 240, 16};
    vImage_YpCbCrToARGB info;
    CHECK(vImageConvert_YpCbCrToARGB_GenerateConversion(kvImage_YpCbCrToARGBMatrix_ITU_R_601_4, &video, &info, kvImage420Yp8_CbCr8, kvImageARGB8888, kvImageNoFlags) == kvImageNoError);
    uint8_t lumas[4][4] = {{16, 235, 126, 81}, {145, 41, 210, 170}, {106, 16, 235, 126}, {81, 145, 41, 210}}, chroma[2][4] = {{128, 128, 90, 240}, {54, 34, 240, 110}}, argb[4][16];
    vImage_Buffer yp = {lumas, 4, 4, 4}, cbcr = {chroma, 2, 2, 4}, dest = {argb, 4, 4, 16};
    CHECK(vImageConvert_420Yp8_CbCr8ToARGB8888(&yp, &cbcr, &dest, &info, NULL, 200, kvImageNoFlags) == kvImageNoError);
    for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) {
        double l = (lumas[y][x] - 16) / 219.0, cb = (chroma[y / 2][x / 2 * 2] - 128) / 224.0, cr = (chroma[y / 2][x / 2 * 2 + 1] - 128) / 224.0;
        CHECK(argb[y][x * 4] == 200); CHECK(abs(argb[y][x * 4 + 1] - Round8(255 * (l + 1.402 * cr))) <= 1);
        CHECK(abs(argb[y][x * 4 + 2] - Round8(255 * (l - 0.344136 * cb - 0.714136 * cr))) <= 1); CHECK(abs(argb[y][x * 4 + 3] - Round8(255 * (l + 1.772 * cb))) <= 1);
    }
}

// MARK: - Core Graphics and Core Video

static void TestImageFormats(void) {
    CGColorSpaceRef rgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB), gray = CGColorSpaceCreateWithName(kCGColorSpaceGenericGrayGamma2_2);
    vImage_CGImageFormat argb = {8, 32, rgb, kCGImageAlphaFirst, 0, NULL, kCGRenderingIntentDefault};
    vImage_CGImageFormat rgba = {8, 32, rgb, kCGImageAlphaLast, 0, NULL, kCGRenderingIntentDefault};
    vImage_CGImageFormat bgra = {8, 32, rgb, kCGImageAlphaFirst | kCGBitmapByteOrder32Little, 0, NULL, kCGRenderingIntentDefault};
    vImage_CGImageFormat plain = {8, 24, rgb, kCGImageAlphaNone, 0, NULL, kCGRenderingIntentDefault};
    vImage_CGImageFormat wide = {16, 64, rgb, kCGImageAlphaLast | kCGBitmapByteOrder16Little, 0, NULL, kCGRenderingIntentDefault};
    vImage_CGImageFormat floats = {32, 128, rgb, kCGImageAlphaLast | kCGBitmapFloatComponents | kCGBitmapByteOrder32Little, 0, NULL, kCGRenderingIntentDefault};
    vImage_CGImageFormat mono = {8, 8, gray, kCGImageAlphaNone, 0, NULL, kCGRenderingIntentDefault};
    CHECK(vImageCGImageFormat_GetComponentCount(&argb) == 4 && vImageCGImageFormat_GetComponentCount(&plain) == 3 && vImageCGImageFormat_GetComponentCount(&mono) == 1);

    // A converter reorders and widens; the same colour space on both sides leaves the colours alone.
    vImage_Error error = 99;
    vImageConverterRef converter = vImageConverter_CreateWithCGImageFormat(&argb, &rgba, NULL, kvImageNoFlags, &error);
    CHECK(converter != NULL && error == kvImageNoError);
    CHECK(vImageConverter_GetNumberOfSourceBuffers(converter) == 1 && vImageConverter_GetNumberOfDestinationBuffers(converter) == 1);
    vImage_Buffer source = Color(), out = Make(4), back = Make(4);
    CHECK(vImageConvert_AnyToAny(converter, &source, &out, NULL, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == Value(x, y, (c + 1) % 4));
    vImageConverter_Release(converter);
    converter = vImageConverter_CreateWithCGImageFormat(&argb, &bgra, NULL, kvImageNoFlags, &error); CHECK(converter != NULL);
    CHECK(vImageConvert_AnyToAny(converter, &source, &out, NULL, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, out, x * 4 + c, y) == Value(x, y, 3 - c));
    vImageConverter_Release(converter);
    converter = vImageConverter_CreateWithCGImageFormat(&argb, &plain, NULL, kvImageNoFlags, &error); CHECK(converter != NULL);
    vImage_Buffer three = Make(3);
    EACH AT(uint8_t, source, x * 4, y) = 255; // opaque, so that nothing shows through
    CHECK(vImageConvert_AnyToAny(converter, &source, &three, NULL, kvImageNoFlags) == kvImageNoError);
    EACH for (int c = 0; c < 3; c++) CHECK(AT(uint8_t, three, x * 3 + c, y) == Value(x, y, c + 1));
    vImageConverter_Release(converter);
    vImage_Buffer sixteen = Make(8), reals = Make(16);
    converter = vImageConverter_CreateWithCGImageFormat(&argb, &wide, NULL, kvImageNoFlags, &error); CHECK(converter != NULL);
    CHECK(vImageConvert_AnyToAny(converter, &source, &sixteen, NULL, kvImageNoFlags) == kvImageNoError);
    EACH { CHECK(AT(uint16_t, sixteen, x * 4 + 3, y) == 65535); for (int c = 0; c < 3; c++) CHECK(AT(uint16_t, sixteen, x * 4 + c, y) == Value(x, y, c + 1) * 257); }
    vImageConverter_Release(converter);
    converter = vImageConverter_CreateWithCGImageFormat(&argb, &floats, NULL, kvImageNoFlags, &error); CHECK(converter != NULL);
    CHECK(vImageConvert_AnyToAny(converter, &source, &reals, NULL, kvImageNoFlags) == kvImageNoError);
    EACH { NEAR(AT(float, reals, x * 4 + 3, y), 1, 1e-6); for (int c = 0; c < 3; c++) NEAR(AT(float, reals, x * 4 + c, y), Value(x, y, c + 1) / 255.0, 1e-5); }
    vImageConverter_Release(converter);
    converter = vImageConverter_CreateWithCGImageFormat(&floats, &argb, NULL, kvImageNoFlags, &error); CHECK(converter != NULL);
    CHECK(vImageConvert_AnyToAny(converter, &reals, &back, NULL, kvImageNoFlags) == kvImageNoError);
    EACH CHECK(AT(uint32_t, back, x, y) == AT(uint32_t, source, x, y));
    vImageConverter_Release(converter);
    // Refused: bits that don't hold the channels.
    vImage_CGImageFormat broken = {8, 16, rgb, kCGImageAlphaLast, 0, NULL, kCGRenderingIntentDefault};
    error = 0; CHECK(vImageConverter_CreateWithCGImageFormat(&broken, &argb, NULL, kvImageNoFlags, &error) == NULL && error != kvImageNoError);

    // An image from a buffer has the buffer's pixels, and a buffer from the image has them again.
    vImage_Buffer picture = Color();
    EACH AT(uint8_t, picture, x * 4 + 3, y) = 255;
    CGImageRef image = vImageCreateCGImageFromBuffer(&picture, &rgba, NULL, NULL, kvImageNoFlags, &error);
    CHECK(image != NULL && error == kvImageNoError);
    CHECK(CGImageGetWidth(image) == W && CGImageGetHeight(image) == H && CGImageGetBitsPerPixel(image) == 32 && CGImageGetBitsPerComponent(image) == 8);
    CHECK(CGImageGetAlphaInfo(image) == kCGImageAlphaLast);
    vImage_Buffer read = {0}; vImage_CGImageFormat wanted = rgba;
    CHECK(vImageBuffer_InitWithCGImage(&read, &wanted, NULL, image, kvImageNoFlags) == kvImageNoError);
    CHECK(read.width == W && read.height == H && read.data != NULL);
    if (read.data) EACH CHECK(AT(uint32_t, read, x, y) == AT(uint32_t, picture, x, y));
    free(read.data);
    // Asked for another layout, the pixels come converted.
    read = (vImage_Buffer){0}; wanted = argb;
    CHECK(vImageBuffer_InitWithCGImage(&read, &wanted, NULL, image, kvImageNoFlags) == kvImageNoError);
    if (read.data) EACH for (int c = 0; c < 4; c++) CHECK(AT(uint8_t, read, x * 4 + (c + 1) % 4, y) == AT(uint8_t, picture, x * 4 + c, y));
    free(read.data);
    CGImageRelease(image);

    // Core Video's formats.
    vImageCVImageFormatRef video = vImageCVImageFormat_Create(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, kCVImageBufferChromaLocation_Center, rgb, 0);
    CHECK(video != NULL);
    CHECK(vImageCVImageFormat_GetFormatCode(video) == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange && vImageCVImageFormat_GetChannelCount(video) == 3);
    const vImageBufferTypeCode *names = vImageCVImageFormat_GetChannelNames(video);
    CHECK(names && names[0] == kvImageBufferTypeCode_Luminance && names[1] == kvImageBufferTypeCode_Cb && names[2] == kvImageBufferTypeCode_Cr);
    CHECK(vImageCVImageFormat_GetColorSpace(video) == rgb && CFEqual(vImageCVImageFormat_GetChromaSiting(video), kCVImageBufferChromaLocation_Center));
    CHECK(vImageCVImageFormat_SetChromaSiting(video, kCVImageBufferChromaLocation_Left) == kvImageNoError && CFEqual(vImageCVImageFormat_GetChromaSiting(video), kCVImageBufferChromaLocation_Left));
    const vImageChannelDescription *luma = vImageCVImageFormat_GetChannelDescription(video, kvImageBufferTypeCode_Luminance), *blue = vImageCVImageFormat_GetChannelDescription(video, kvImageBufferTypeCode_Cb);
    CHECK(luma && luma->zero == 16 && luma->full == 235 && luma->min == 0 && luma->max == 255); CHECK(blue && blue->zero == 128 && blue->full == 240);
    CHECK(vImageCVImageFormat_GetChannelDescription(video, kvImageBufferTypeCode_Alpha) == NULL);
    vImageCVImageFormat_Retain(video); vImageCVImageFormat_Release(video);
    vImageCVImageFormatRef chunky = vImageCVImageFormat_Create(kCVPixelFormatType_32BGRA, NULL, NULL, rgb, 1);
    CHECK(chunky != NULL && vImageCVImageFormat_GetChannelCount(chunky) == 4 && vImageCVImageFormat_GetAlphaHint(chunky) == 1);
    CHECK(vImageCVImageFormat_SetAlphaHint(chunky, 0) == kvImageNoError && vImageCVImageFormat_GetAlphaHint(chunky) == 0);
    names = vImageCVImageFormat_GetChannelNames(chunky);
    CHECK(names && names[0] == kvImageBufferTypeCode_RGB_Blue && names[1] == kvImageBufferTypeCode_RGB_Green && names[2] == kvImageBufferTypeCode_RGB_Red && names[3] == kvImageBufferTypeCode_Alpha);
    CHECK(vImageCVImageFormat_Create(0x3f3f3f3f, NULL, NULL, rgb, 0) == NULL);

    // A pixel buffer's pixels as a vImage buffer, and back into a pixel buffer.
    CVPixelBufferRef pixels = NULL;
    CHECK(CVPixelBufferCreate(NULL, W, H, kCVPixelFormatType_32BGRA, NULL, &pixels) == kCVReturnSuccess && pixels != NULL);
    CVPixelBufferLockBaseAddress(pixels, 0);
    for (int y = 0; y < H; y++) { uint8_t *row = (uint8_t *)CVPixelBufferGetBaseAddress(pixels) + y * CVPixelBufferGetBytesPerRow(pixels);
        for (int x = 0; x < W; x++) { row[x * 4] = Value(x, y, 3); row[x * 4 + 1] = Value(x, y, 2); row[x * 4 + 2] = Value(x, y, 1); row[x * 4 + 3] = 255; } }
    CVPixelBufferUnlockBaseAddress(pixels, 0);
    read = (vImage_Buffer){0}; wanted = argb;
    CHECK(vImageBuffer_InitWithCVPixelBuffer(&read, &wanted, pixels, chunky, NULL, kvImageNoFlags) == kvImageNoError);
    CHECK(read.width == W && read.height == H && read.data != NULL);
    if (read.data) EACH { CHECK(AT(uint8_t, read, x * 4, y) == 255); for (int c = 1; c < 4; c++) CHECK(AT(uint8_t, read, x * 4 + c, y) == Value(x, y, c)); }
    CVPixelBufferRef copy = NULL;
    CHECK(CVPixelBufferCreate(NULL, W, H, kCVPixelFormatType_32BGRA, NULL, &copy) == kCVReturnSuccess);
    if (read.data && copy) {
        CHECK(vImageBuffer_CopyToCVPixelBuffer(&read, &argb, copy, chunky, NULL, kvImageNoFlags) == kvImageNoError);
        CVPixelBufferLockBaseAddress(copy, kCVPixelBufferLock_ReadOnly); CVPixelBufferLockBaseAddress(pixels, kCVPixelBufferLock_ReadOnly);
        for (int y = 0; y < H; y++) CHECK(memcmp((uint8_t *)CVPixelBufferGetBaseAddress(copy) + y * CVPixelBufferGetBytesPerRow(copy), (uint8_t *)CVPixelBufferGetBaseAddress(pixels) + y * CVPixelBufferGetBytesPerRow(pixels), W * 4) == 0);
        CVPixelBufferUnlockBaseAddress(copy, kCVPixelBufferLock_ReadOnly); CVPixelBufferUnlockBaseAddress(pixels, kCVPixelBufferLock_ReadOnly);
    }
    free(read.data);
    // Between a Core Graphics layout and a Core Video one.
    converter = vImageConverter_CreateForCVToCGImageFormat(chunky, &argb, NULL, kvImageNoFlags, &error); CHECK(converter != NULL && error == kvImageNoError);
    if (converter) { CHECK(vImageConverter_GetNumberOfSourceBuffers(converter) == 1); vImageConverter_Release(converter); }
    converter = vImageConverter_CreateForCVToCGImageFormat(video, &argb, NULL, kvImageNoFlags, &error); CHECK(converter != NULL);
    if (converter) {
        CHECK(vImageConverter_GetNumberOfSourceBuffers(converter) == 2 && vImageConverter_GetNumberOfDestinationBuffers(converter) == 1);
        const vImageBufferTypeCode *order = vImageConverter_GetSourceBufferOrder(converter);
        CHECK(order && order[0] == kvImageBufferTypeCode_Luminance && order[1] == kvImageBufferTypeCode_Chroma && order[2] == kvImageBufferTypeCode_EndOfList);
        vImageConverter_Release(converter);
    }
    CVPixelBufferRelease(pixels); CVPixelBufferRelease(copy);
    vImageCVImageFormat_Release(video); vImageCVImageFormat_Release(chunky);
    free(source.data); free(out.data); free(back.data); free(three.data); free(sixteen.data); free(reals.data); free(picture.data);
    CGColorSpaceRelease(rgb); CGColorSpaceRelease(gray);
}

int main(void) {
    @autoreleasepool { TestBuffers(); TestChannels(); TestDepths(); TestAlpha(); TestConvolution(); TestGeometry(); TestHistograms(); TestTransforms(); TestVideo(); TestImageFormats(); }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
