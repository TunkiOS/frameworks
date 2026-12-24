// Tests of Core Media through its public interface. They hold for the system's framework too: compiled without this one, the program tests
// that. The numbers are those of macOS 27.0.
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <mach/mach_time.h>
__asm__(".linker_option \"-framework\", \"CoreVideo\"\n.linker_option \"-framework\", \"CoreGraphics\"\n.linker_option \"-framework\", \"CoreAudio\"");
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

/// Whether a time is exactly these numbers.
static BOOL Is(CMTime time, int64_t value, int32_t scale) {
    return time.value == value && time.timescale == scale && time.flags == kCMTimeFlags_Valid && time.epoch == 0;
}
static BOOL IsType(CFTypeID type, NSString *name) { return [CFBridgingRelease(CFCopyTypeIDDescription(type)) isEqual:name]; }
static id Object(CFTypeRef object) { return (__bridge id)object; }
static CMTime T(int64_t value, int32_t scale) { return CMTimeMake(value, scale); }

static CMBlockBufferRef Block(size_t size) {
    CMBlockBufferRef buffer = NULL;
    CMBlockBufferCreateWithMemoryBlock(NULL, NULL, size, NULL, NULL, 0, size, kCMBlockBufferAssureMemoryNowFlag, &buffer);
    for (size_t index = 0; index < size; index++) CMBlockBufferFillDataBytes((char)index, buffer, index, 1);
    return buffer;
}

static CMVideoFormatDescriptionRef Video(OSType codec, int32_t width, int32_t height, NSDictionary *extensions) {
    CMVideoFormatDescriptionRef format = NULL;
    CMVideoFormatDescriptionCreate(NULL, codec, width, height, (__bridge CFDictionaryRef)extensions, &format);
    return format;
}

static void testTypes(void) {
    CHECK(IsType(CMBlockBufferGetTypeID(), @"CMBlockBuffer"));
    CHECK(IsType(CMSampleBufferGetTypeID(), @"CMSampleBuffer"));
    CHECK(IsType(CMBufferQueueGetTypeID(), @"CMBufferQueue"));
    CHECK(IsType(CMSimpleQueueGetTypeID(), @"CMSimpleQueue"));
    CHECK(IsType(CMFormatDescriptionGetTypeID(), @"CMFormatDescription"));
    CHECK(IsType(CMMemoryPoolGetTypeID(), @"FigMemoryPool"));
    CHECK(IsType(CMClockGetTypeID(), @"FigClock"));
    CHECK(IsType(CMTimebaseGetTypeID(), @"FigTimebase"));
    if (@available(macOS 14, iOS 17, macCatalyst 17, *)) {
        CHECK(IsType(CMTagCollectionGetTypeID(), @"CMTagCollection"));
        CHECK(IsType(CMTaggedBufferGroupGetTypeID(), @"CMTaggedBufferGroup"));
    }
}

static void testTimes(void) {
    CHECK(Is(CMTimeAdd(T(1, 2), T(1, 3)), 5, 6));
    CHECK(Is(CMTimeSubtract(T(1, 2), T(1, 3)), 1, 6));
    CHECK(Is(CMTimeMultiply(T(3, 30), 4), 12, 30));
    CHECK(CMTimeCompare(T(1, 2), T(2, 4)) == 0 && CMTimeCompare(T(1, 3), T(1, 2)) == -1);
    CHECK(CMTimeGetSeconds(T(3, 2)) == 1.5 && isnan(CMTimeGetSeconds(kCMTimeInvalid)) && isinf(CMTimeGetSeconds(kCMTimePositiveInfinity)));
    CHECK(Is(CMTimeMakeWithSeconds(1.5, 600), 900, 600));
    CHECK(CMTimeConvertScale(T(1, 3), 100, kCMTimeRoundingMethod_Default).value == 33);
    CHECK(CMTIME_HAS_BEEN_ROUNDED(CMTimeConvertScale(T(1, 3), 100, kCMTimeRoundingMethod_Default)));
    CHECK(CMTIME_IS_INVALID(CMTimeMake(1, 0)) && CMTIME_IS_INDEFINITE(kCMTimeIndefinite) && !CMTIME_IS_NUMERIC(kCMTimeIndefinite));
    CHECK(CMTIME_IS_POSITIVE_INFINITY(kCMTimePositiveInfinity) && CMTIME_IS_NEGATIVE_INFINITY(kCMTimeNegativeInfinity));
    CHECK(CMTIME_COMPARE_INLINE(T(1, 3), <, T(1, 2)) && !CMTIME_COMPARE_INLINE(T(1, 3), ==, T(1, 2)));
    NSDictionary *words = CFBridgingRelease(CMTimeCopyAsDictionary(T(7, 30), NULL));
    CHECK([words isEqual:(@{@"value" : @7, @"timescale" : @30, @"flags" : @1, @"epoch" : @0})]);
    CHECK(Is(CMTimeMakeFromDictionary((__bridge CFDictionaryRef)words), 7, 30));
    for (id key in words) {
        NSMutableDictionary *less = [words mutableCopy];
        [less removeObjectForKey:key];
        CHECK(CMTIME_IS_INVALID(CMTimeMakeFromDictionary((__bridge CFDictionaryRef)less)));
    }
    CHECK([CFBridgingRelease(CMTimeCopyDescription(NULL, T(3, 2))) isEqual:@"{3/2 = 1.500}"]);
}

static void testRanges(void) {
    CMTimeRange range = CMTimeRangeMake(T(1, 1), T(4, 1)), other = CMTimeRangeFromTimeToTime(T(3, 1), T(8, 1));
    CHECK(Is(CMTimeRangeGetEnd(range), 5, 1) && Is(other.duration, 5, 1));
    CHECK(CMTimeRangeEqual(CMTimeRangeGetUnion(range, other), CMTimeRangeMake(T(1, 1), T(7, 1))));
    CHECK(CMTimeRangeEqual(CMTimeRangeGetIntersection(range, other), CMTimeRangeMake(T(3, 1), T(2, 1))));
    CHECK(CMTimeRangeContainsTime(range, T(1, 1)) && !CMTimeRangeContainsTime(range, T(5, 1)));
    CHECK(CMTimeRangeContainsTimeRange(range, CMTimeRangeMake(T(2, 1), T(3, 1))) && !CMTimeRangeContainsTimeRange(range, other));
    CHECK(CMTimeCompare(CMTimeMapTimeFromRangeToRange(T(3, 1), range, CMTimeRangeMake(T(10, 1), T(8, 1))), T(14, 1)) == 0);
    CHECK(CMTimeCompare(CMTimeFoldIntoRange(T(6, 1), range), T(2, 1)) == 0);
    CHECK(CMTimeCompare(CMTimeClampToRange(T(9, 1), range), T(5, 1)) == 0);
    CHECK(CMTIMERANGE_IS_VALID(range) && CMTIMERANGE_IS_INVALID(kCMTimeRangeInvalid) && CMTIMERANGE_IS_EMPTY(kCMTimeRangeZero));
    CHECK(CMTIMERANGE_IS_INVALID(CMTimeRangeMake(T(1, 1), T(-1, 1))));
    CMTimeMapping mapping = CMTimeMappingMake(range, other), empty = CMTimeMappingMakeEmpty(range);
    CHECK(CMTIMEMAPPING_IS_VALID(mapping) && !CMTIMEMAPPING_IS_EMPTY(mapping) && CMTIMEMAPPING_IS_EMPTY(empty));
    CFDictionaryRef words = CMTimeMappingCopyAsDictionary(mapping, NULL);
    CHECK(CMTimeRangeEqual(CMTimeMappingMakeFromDictionary(words).target, other));
    CHECK(CMTimeRangeEqual(CMTimeRangeMakeFromDictionary(CFDictionaryGetValue(words, kCMTimeMappingSourceKey)), range));
}

static int allocated, freed;
static void *Allocate(void *context, size_t size) { allocated++; return malloc(size); }
static void Free(void *context, void *memory, size_t size) { freed += (int)size; free(memory); }

static void testBlockBuffers(void) {
    CMBlockBufferRef buffer = NULL, part = NULL;
    CHECK(CMBlockBufferCreateEmpty(NULL, 0, 0, &buffer) == noErr && CMBlockBufferIsEmpty(buffer) && CMBlockBufferGetDataLength(buffer) == 0);
    CHECK(CMBlockBufferCreateEmpty(NULL, 0, 0, NULL) == kCMBlockBufferBadPointerParameterErr);
    char first[] = "ABCDE", second[] = "fghij", bytes[32] = "", *pointer = NULL;
    CHECK(CMBlockBufferAppendMemoryBlock(buffer, first, 5, kCFAllocatorNull, NULL, 0, 5, 0) == noErr);
    CHECK(CMBlockBufferAppendMemoryBlock(buffer, second, 5, kCFAllocatorNull, NULL, 1, 3, 0) == noErr);
    size_t here = 0, total = 0;
    CHECK(CMBlockBufferGetDataPointer(buffer, 6, &here, &total, &pointer) == noErr && here == 2 && total == 8 && *pointer == 'h');
    CHECK(CMBlockBufferGetDataPointer(buffer, 8, &here, &total, &pointer) == kCMBlockBufferBadOffsetParameterErr);
    CHECK(CMBlockBufferIsRangeContiguous(buffer, 0, 5) && !CMBlockBufferIsRangeContiguous(buffer, 0, 6));
    CHECK(CMBlockBufferCopyDataBytes(buffer, 4, 4, bytes) == noErr && !strcmp(bytes, "Eghi"));
    CHECK(CMBlockBufferCopyDataBytes(buffer, 0, 9, bytes) == kCMBlockBufferBadLengthParameterErr);
    CHECK(CMBlockBufferAccessDataBytes(buffer, 1, 3, bytes, &pointer) == noErr && pointer == first + 1);
    CHECK(CMBlockBufferAccessDataBytes(buffer, 4, 2, bytes, &pointer) == noErr && pointer == bytes && !memcmp(bytes, "Eg", 2));
    CHECK(CMBlockBufferReplaceDataBytes("12", buffer, 4, 2) == noErr && first[4] == '1' && second[1] == '2');
    CHECK(CMBlockBufferCreateWithBufferReference(NULL, buffer, 3, 4, 0, &part) == noErr && CMBlockBufferGetDataLength(part) == 4);
    CMBlockBufferRef joined = NULL;
    CHECK(CMBlockBufferCreateContiguous(NULL, part, NULL, NULL, 0, 0, 0, &joined) == noErr && CMBlockBufferIsRangeContiguous(joined, 0, 4));
    CHECK(CMBlockBufferCopyDataBytes(joined, 0, 4, bytes) == noErr && !memcmp(bytes, "D12h", 4));

    CMBlockBufferCustomBlockSource source;
    source.version = kCMBlockBufferCustomBlockSourceVersion;
    source.AllocateBlock = Allocate;
    source.FreeBlock = Free;
    source.refCon = NULL;
    CMBlockBufferRef late = NULL;
    CHECK(CMBlockBufferCreateWithMemoryBlock(NULL, NULL, 10, NULL, &source, 2, 5, 0, &late) == noErr && allocated == 0);
    CHECK(CMBlockBufferGetDataPointer(late, 0, NULL, NULL, &pointer) == kCMBlockBufferUnallocatedBlockErr);
    CHECK(CMBlockBufferAssureBlockMemory(late) == noErr && allocated == 1);
    CFRelease(late);
    CHECK(freed == 10);
    source.version = 1;
    CHECK(CMBlockBufferCreateWithMemoryBlock(NULL, NULL, 10, NULL, &source, 0, 5, 0, &late) == kCMBlockBufferBadCustomBlockSourceErr);
    CHECK(CMBlockBufferCreateWithMemoryBlock(NULL, NULL, 10, NULL, NULL, 0, 0, 0, &late) == kCMBlockBufferBadLengthParameterErr);
}

static void testSimpleQueuesAndPools(void) {
    CMSimpleQueueRef queue = NULL;
    CHECK(CMSimpleQueueCreate(NULL, -1, &queue) == kCMSimpleQueueError_ParameterOutOfRange);
    CHECK(CMSimpleQueueCreate(NULL, 2, &queue) == noErr && CMSimpleQueueGetCapacity(queue) == 2);
    CHECK(CMSimpleQueueEnqueue(queue, (void *)1) == noErr && CMSimpleQueueGetFullness(queue) == 0.5);
    CHECK(CMSimpleQueueEnqueue(queue, (void *)2) == noErr && CMSimpleQueueEnqueue(queue, (void *)3) == kCMSimpleQueueError_QueueIsFull);
    CHECK(CMSimpleQueueGetHead(queue) == (void *)1 && CMSimpleQueueDequeue(queue) == (void *)1 && CMSimpleQueueGetCount(queue) == 1);
    CHECK(CMSimpleQueueReset(queue) == noErr && CMSimpleQueueDequeue(queue) == NULL);
    CMMemoryPoolRef pool = CMMemoryPoolCreate(NULL);
    CFAllocatorRef allocator = CMMemoryPoolGetAllocator(pool);
    void *memory = CFAllocatorAllocate(allocator, 5000, 0);
    CFAllocatorDeallocate(allocator, memory);
    void *again = CFAllocatorAllocate(allocator, 5000, 0);
    CHECK(memory == again);
    CMMemoryPoolInvalidate(pool);
    CFAllocatorDeallocate(allocator, again);
}

static void testAttachments(void) {
    CMBlockBufferRef buffer = Block(4), other = Block(4);
    CVPixelBufferRef picture = NULL;
    CVPixelBufferCreate(NULL, 4, 4, kCVPixelFormatType_32BGRA, NULL, &picture);
    CHECK(CMCopyDictionaryOfAttachments(NULL, buffer, kCMAttachmentMode_ShouldPropagate) == NULL);
    CHECK([CFBridgingRelease(CMCopyDictionaryOfAttachments(NULL, picture, kCMAttachmentMode_ShouldPropagate)) isEqual:@{}]);
    for (id bearer in @[ Object(buffer), Object(picture) ]) {
        CMAttachmentBearerRef one = (__bridge CMAttachmentBearerRef)bearer;
        CMAttachmentMode mode = 9;
        CMSetAttachment(one, CFSTR("a"), CFSTR("1"), kCMAttachmentMode_ShouldPropagate);
        CMSetAttachment(one, CFSTR("b"), CFSTR("2"), kCMAttachmentMode_ShouldNotPropagate);
        CHECK([Object(CMGetAttachment(one, CFSTR("a"), &mode)) isEqual:@"1"] && mode == kCMAttachmentMode_ShouldPropagate);
        CHECK([CFBridgingRelease(CMCopyDictionaryOfAttachments(NULL, one, kCMAttachmentMode_ShouldNotPropagate)) isEqual:@{@"b" : @"2"}]);
        CMPropagateAttachments(one, other);
        CHECK(CMGetAttachment(other, CFSTR("a"), NULL) != NULL && CMGetAttachment(other, CFSTR("b"), NULL) == NULL);
        CMRemoveAttachment(one, CFSTR("a"));
        CHECK(CMGetAttachment(one, CFSTR("a"), NULL) == NULL);
        CMRemoveAllAttachments(one);
        CHECK(CMGetAttachment(one, CFSTR("b"), NULL) == NULL);
    }
}

static Boolean IsFlags(CMTag tag, void *context) API_AVAILABLE(macos(14), ios(17)) { return CMTagHasFlagsValue(tag); }

static void testTags(void) API_AVAILABLE(macos(14), ios(17)) {
    CMTag video = kCMTagMediaTypeVideo, left = kCMTagStereoLeftEye, right = kCMTagStereoRightEye;
    CMTag layer = CMTagMakeWithSInt64Value(kCMTagCategory_VideoLayerID, 5);
    CHECK(CMTagGetCategory(video) == kCMTagCategory_MediaType && CMTagGetOSTypeValue(video) == kCMMediaType_Video && CMTagHasOSTypeValue(video));
    CHECK(CMTagGetSInt64Value(video) == kCMMediaType_Video && !CMTagHasSInt64Value(video));
    CHECK(CMTagGetFloat64Value(CMTagMakeWithFloat64Value('test', 1.5)) == 1.5);
    CHECK(CMTAG_IS_INVALID(kCMTagInvalid) && CMTAG_IS_VALID(left) && CMTagCategoryEqualToTagCategory(left, right) && !CMTagEqualToTag(left, right));
    CHECK(CMTagCompare(left, right) == kCFCompareLessThan && CMTagHash(left) != CMTagHash(right));
    CFDictionaryRef words = CMTagCopyAsDictionary(layer, NULL);
    CHECK([Object(words) isEqual:(@{@"category" : @(kCMTagCategory_VideoLayerID), @"flags" : @2, @"value" : @5})]);
    CHECK(CMTagEqualToTag(CMTagMakeFromDictionary(words), layer));
    CHECK([CFBridgingRelease(CMTagCopyDescription(NULL, layer)) isEqual:@"{category:'vlay' value:5 <int64>}"]);

    CMTagCollectionRef some = NULL, none = NULL, back = NULL;
    CMTag tags[] = {right, video, left, right}, out[4];
    CMItemCount count = 0;
    CHECK(CMTagCollectionCreate(NULL, tags, 4, &some) == noErr && CMTagCollectionGetCount(some) == 3);
    CHECK(CMTagCollectionCreate(NULL, NULL, 0, &none) == noErr && CMTagCollectionIsEmpty(none));
    CHECK(CMTagCollectionGetTags(some, out, 4, &count) == noErr && count == 3 && CMTagEqualToTag(out[0], left) && CMTagEqualToTag(out[2], video));
    CHECK(CMTagCollectionGetTags(some, out, 2, &count) == kCMTagCollectionError_ExhaustedBufferSize && count == 2);
    CHECK(CMTagCollectionGetCountOfCategory(some, kCMTagCategory_StereoView) == 2);
    CHECK(CMTagCollectionCountTagsWithFilterFunction(some, IsFlags, NULL) == 2);
    CHECK(CMTagEqualToTag(CMTagCollectionApplyUntil(some, IsFlags, NULL), left));
    CHECK(CMTagCollectionContainsTagsOfCollection(some, none) && CMTagCollectionContainsSpecifiedTags(some, tags, 0));
    CHECK(!CMTagCollectionContainsSpecifiedTags(some, NULL, 0));
    CMMutableTagCollectionRef mutable = NULL;
    CHECK(CMTagCollectionCreateMutableCopy(some, NULL, &mutable) == noErr && CFEqual(mutable, some));
    CHECK(CMTagCollectionRemoveTag(mutable, left) == noErr && CMTagCollectionRemoveTag(mutable, left) == kCMTagCollectionError_TagNotFound);
    CHECK(CMTagCollectionAddTag(mutable, layer) == noErr && CMTagCollectionContainsTag(mutable, layer));
    CHECK(CMTagCollectionCreateIntersection(some, mutable, &back) == noErr && CMTagCollectionGetCount(back) == 2);
    CHECK(CMTagCollectionCreateExclusiveOr(some, mutable, &back) == noErr && CMTagCollectionGetCount(back) == 2);
    CHECK(CMTagCollectionCreateFromDictionary(CMTagCollectionCopyAsDictionary(some, NULL), NULL, &back) == noErr && CFEqual(back, some));
    CHECK(CMTagCollectionCreateFromData(CMTagCollectionCopyAsData(some, NULL), NULL, &back) == noErr && CFEqual(back, some));

    CVPixelBufferRef first = NULL, second = NULL;
    CVPixelBufferCreate(NULL, 4, 4, kCVPixelFormatType_32BGRA, NULL, &first);
    CVPixelBufferCreate(NULL, 8, 4, kCVPixelFormatType_32BGRA, NULL, &second);
    CMTagCollectionRef forLeft = NULL, forRight = NULL;
    CMTag leftTags[] = {video, left}, rightTags[] = {video, right};
    CMTagCollectionCreate(NULL, leftTags, 2, &forLeft);
    CMTagCollectionCreate(NULL, rightTags, 2, &forRight);
    CFArrayRef collections = CFBridgingRetain(@[ Object(forLeft), Object(forRight) ]), pictures = CFBridgingRetain(@[ Object(first), Object(second) ]);
    CMTaggedBufferGroupRef group = NULL;
    CHECK(CMTaggedBufferGroupCreate(NULL, collections, pictures, &group) == noErr && CMTaggedBufferGroupGetCount(group) == 2);
    CFIndex index = -7;
    CHECK(CMTaggedBufferGroupGetCVPixelBufferForTag(group, right, &index) == second && index == 1);
    CHECK(CMTaggedBufferGroupGetCVPixelBufferForTag(group, video, NULL) == NULL);
    CHECK(CMTaggedBufferGroupGetNumberOfMatchesForTagCollection(group, none) == 2);
    CMFormatDescriptionRef format = NULL;
    CMSampleBufferRef sample = NULL;
    CHECK(CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup(NULL, group, &format) == noErr);
    CHECK(CMFormatDescriptionGetMediaType(format) == kCMMediaType_TaggedBufferGroup);
    CHECK(CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup(format, group));
    CHECK(CMSampleBufferCreateForTaggedBufferGroup(NULL, group, T(1, 10), T(1, 30), format, &sample) == noErr);
    CHECK(CMSampleBufferGetTaggedBufferGroup(sample) == group && CMSampleBufferDataIsReady(sample));
}

static void testVideoFormats(void) {
    CMVideoFormatDescriptionRef format = Video('avc1', 640, 480, nil), same = Video('avc1', 640, 480, nil);
    CHECK(CMFormatDescriptionGetMediaType(format) == kCMMediaType_Video && CMVideoFormatDescriptionGetCodecType(format) == 'avc1');
    CHECK(CMVideoFormatDescriptionGetDimensions(format).width == 640 && CMFormatDescriptionGetExtensions(format) == NULL);
    CHECK(CMFormatDescriptionEqual(format, same) && CFEqual(format, same) && !CFEqual(format, Video('avc1', 640, 481, nil)));
    CMFormatDescriptionRef bad = NULL;
    CHECK(CMFormatDescriptionCreate(NULL, 0, 0, NULL, &bad) == kCMFormatDescriptionError_InvalidParameter);
    CMFormatDescriptionRef one = Video('avc1', 4, 4, @{@"k" : @1, @"j" : @1}), two = Video('avc1', 4, 4, @{@"k" : @2, @"j" : @1});
    CHECK(!CMFormatDescriptionEqual(one, two) && CMFormatDescriptionEqualIgnoringExtensionKeys(one, two, CFSTR("k"), NULL));

    NSDictionary *clean = @{@"Width" : @704, @"Height" : @480, @"HorizontalOffset" : @4, @"VerticalOffset" : @-2};
    format = Video('avc1', 720, 486, @{@"CVCleanAperture" : clean, @"CVPixelAspectRatio" : @{@"HorizontalSpacing" : @10, @"VerticalSpacing" : @11}});
    CHECK(CGSizeEqualToSize(CMVideoFormatDescriptionGetPresentationDimensions(format, true, true), CGSizeMake(640, 480)));
    CHECK(CGRectEqualToRect(CMVideoFormatDescriptionGetCleanAperture(format, true), CGRectMake(12, 1, 704, 480)));
    CHECK(CGRectEqualToRect(CMVideoFormatDescriptionGetCleanAperture(format, false), CGRectMake(12, 5, 704, 480)));

    CVPixelBufferRef picture = NULL;
    CVPixelBufferCreate(NULL, 64, 48, kCVPixelFormatType_32BGRA, NULL, &picture);
    CHECK(CMVideoFormatDescriptionCreateForImageBuffer(NULL, picture, &format) == noErr);
    NSDictionary *extensions = Object(CMFormatDescriptionGetExtensions(format));
    CHECK([extensions[@"CVBytesPerRow"] isEqual:@256] && [extensions[@"Version"] isEqual:@2]);
    CHECK(CMVideoFormatDescriptionMatchesImageBuffer(format, picture));
    CVBufferSetAttachment(picture, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, kCVAttachmentMode_ShouldPropagate);
    CHECK(!CMVideoFormatDescriptionMatchesImageBuffer(format, picture));
}

static void testParameterSets(void) {
    const uint8_t sps[] = {0x67, 0x64, 0x00, 0x28, 0xac, 0xd9, 0x40, 0x78, 0x02, 0x27, 0xe5, 0xc0, 0x44, 0x00,
                           0x00, 0x03, 0x00, 0x04, 0x00, 0x00, 0x03, 0x00, 0xf0, 0x3c, 0x60, 0xc6, 0x58};
    const uint8_t pps[] = {0x68, 0xeb, 0xe3, 0xcb, 0x22, 0xc0}, *sets[] = {sps, pps}, *set = NULL;
    size_t sizes[] = {sizeof sps, sizeof pps}, size = 0, count = 0;
    int length = 0;
    CMFormatDescriptionRef format = NULL;
    CHECK(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 1, sets, sizes, 4, &format) == kCMFormatDescriptionBridgeError_InvalidParameter);
    CHECK(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, sets, sizes, 3, &format) == kCMFormatDescriptionBridgeError_InvalidParameter);
    CHECK(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, sets, sizes, 4, &format) == noErr);
    CMVideoDimensions dimensions = CMVideoFormatDescriptionGetDimensions(format);
    CHECK(dimensions.width == 1920 && dimensions.height == 1080);
    CHECK(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(format, 1, &set, &size, &count, &length) == noErr);
    CHECK(size == sizeof pps && count == 2 && length == 4 && !memcmp(set, pps, size));
    CHECK(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(format, 2, &set, &size, &count, &length) == kCMFormatDescriptionBridgeError_InvalidParameter);
}

static CMAudioFormatDescriptionRef Audio(AudioFormatID code, AudioFormatFlags flags, UInt32 bytes, UInt32 frames, UInt32 bits) {
    AudioStreamBasicDescription description = {44100, code, flags, bytes, frames, bytes, 2, bits, 0};
    CMAudioFormatDescriptionRef format = NULL;
    CMAudioFormatDescriptionCreate(NULL, &description, 0, NULL, 0, NULL, NULL, &format);
    return format;
}

static void testOtherFormats(void) {
    AudioStreamBasicDescription description = {44100, kAudioFormatLinearPCM, 9, 8, 1, 8, 2, 32, 0};
    AudioChannelLayout layout = {kAudioChannelLayoutTag_Stereo};
    CMAudioFormatDescriptionRef plain = NULL, full = NULL;
    size_t size = 0;
    CMAudioFormatDescriptionCreate(NULL, &description, 0, NULL, 0, NULL, NULL, &plain);
    CHECK(CMAudioFormatDescriptionCreate(NULL, &description, sizeof layout, &layout, 3, "abc", NULL, &full) == noErr);
    CHECK(!memcmp(CMAudioFormatDescriptionGetStreamBasicDescription(full), &description, sizeof description));
    CHECK(!memcmp(CMAudioFormatDescriptionGetMagicCookie(full, &size), "abc", 3) && size == 3);
    CHECK(CMAudioFormatDescriptionGetChannelLayout(full, &size)->mChannelLayoutTag == kAudioChannelLayoutTag_Stereo && size == 32);
    CHECK(CMAudioFormatDescriptionGetFormatList(plain, &size)->mChannelLayoutTag == kAudioChannelLayoutTag_Stereo && size == 48);
    CMAudioFormatDescriptionMask same = 0;
    CHECK(!CMAudioFormatDescriptionEqual(plain, full, kCMAudioFormatDescriptionMask_All, &same));
    CHECK(CMAudioFormatDescriptionEqual(plain, full, kCMAudioFormatDescriptionMask_StreamBasicDescription, NULL));
    CHECK(CMAudioFormatDescriptionGetStreamBasicDescription(Video('avc1', 4, 4, nil)) == NULL);

    CMFormatDescriptionRef code = NULL;
    CHECK(CMTimeCodeFormatDescriptionCreate(NULL, kCMTimeCodeFormatType_TimeCode32, T(1001, 30000), 30, kCMTimeCodeFlag_DropFrame, NULL, &code) == noErr);
    CHECK(Is(CMTimeCodeFormatDescriptionGetFrameDuration(code), 1001, 30000) && CMTimeCodeFormatDescriptionGetFrameQuanta(code) == 30);
    CHECK(CMTimeCodeFormatDescriptionGetTimeCodeFlags(code) == kCMTimeCodeFlag_DropFrame);

    NSDictionary *box = @{Object(kCMTextFormatDescriptionRect_Top) : @10, Object(kCMTextFormatDescriptionRect_Left) : @20,
                          Object(kCMTextFormatDescriptionRect_Bottom) : @50, Object(kCMTextFormatDescriptionRect_Right) : @100};
    NSDictionary *words = @{Object(kCMTextFormatDescriptionExtension_DisplayFlags) : @0x20,
                            Object(kCMTextFormatDescriptionExtension_HorizontalJustification) : @1,
                            Object(kCMTextFormatDescriptionExtension_VerticalJustification) : @-1,
                            Object(kCMTextFormatDescriptionExtension_DefaultTextBox) : box};
    CMFormatDescriptionRef text = NULL;
    CMFormatDescriptionCreate(NULL, kCMMediaType_Text, kCMTextFormatType_3GText, (__bridge CFDictionaryRef)words, &text);
    CMTextDisplayFlags flags = 0;
    CMTextJustificationValue across = 0, down = 0;
    CGRect rect;
    CHECK(CMTextFormatDescriptionGetDisplayFlags(text, &flags) == noErr && flags == 0x20);
    CHECK(CMTextFormatDescriptionGetJustification(text, &across, &down) == noErr && across == 1 && down == -1);
    CHECK(CMTextFormatDescriptionGetDefaultTextBox(text, true, 200, &rect) == noErr && CGRectEqualToRect(rect, CGRectMake(20, 10, 80, 40)));
    // Measured from below, the origin is still the upper corner.
    CHECK(CMTextFormatDescriptionGetDefaultTextBox(text, false, 200, &rect) == noErr && CGRectEqualToRect(rect, CGRectMake(20, 190, 80, 40)));
}

static void testMetadata(void) {
    CFStringRef identifier = NULL, space = NULL;
    CFTypeRef key = NULL;
    CHECK(CMMetadataCreateIdentifierForKeyAndKeySpace(NULL, CFSTR("a/b %c"), kCMMetadataKeySpace_QuickTimeMetadata, &identifier) == noErr);
    CHECK([Object(identifier) isEqual:@"mdta/a%2Fb%20%25c"]);
    CHECK(CMMetadataCreateKeyFromIdentifier(NULL, identifier, &key) == noErr && [Object(key) isEqual:@"a/b %c"]);
    CHECK(CMMetadataCreateKeySpaceFromIdentifier(NULL, CFSTR("id3/TIT2"), &space) == noErr && [Object(space) isEqual:@"org.id3"]);
    CHECK(CMMetadataCreateKeyFromIdentifier(NULL, CFSTR("abc"), &key) == kCMMetadataIdentifierError_NoKeyValueAvailable
          || CMMetadataCreateKeyFromIdentifier(NULL, CFSTR("abc"), &key) == kCMMetadataIdentifierError_BadIdentifier);
    CHECK(CMMetadataDataTypeRegistryDataTypeIsBaseDataType(kCMMetadataBaseDataType_UTF8));
    CFArrayRef parents = (__bridge CFArrayRef) @[ Object(kCMMetadataBaseDataType_UTF8) ];
    CHECK(CMMetadataDataTypeRegistryRegisterDataType(CFSTR("org.test.a"), CFSTR("A"), parents) == noErr);
    CHECK(CMMetadataDataTypeRegistryDataTypeConformsToDataType(CFSTR("org.test.a"), kCMMetadataBaseDataType_UTF8));
    CHECK([Object(CMMetadataDataTypeRegistryGetBaseDataTypeForConformingDataType(CFSTR("org.test.a"))) isEqual:Object(kCMMetadataBaseDataType_UTF8)]);
    NSDictionary *one = @{Object(kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier) : @"mdta/com.x.y",
                          Object(kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType) : Object(kCMMetadataBaseDataType_UTF8)};
    CMMetadataFormatDescriptionRef format = NULL;
    CHECK(CMMetadataFormatDescriptionCreateWithMetadataSpecifications(NULL, kCMMetadataFormatType_Boxed, (__bridge CFArrayRef) @[ one ], &format) == noErr);
    CHECK([Object(CMMetadataFormatDescriptionGetIdentifiers(format)) isEqual:@[ @"mdta/com.x.y" ]]);
    CHECK([[Object(CMMetadataFormatDescriptionGetKeyWithLocalID(format, 1)) objectForKey:@"MetadataKeyNamespace"] isEqual:@((unsigned)'mdta')]);
}

static OSStatus MakeReady(CMSampleBufferRef buffer, void *context) { ++*(int *)context; return noErr; }
static void Invalidated(CMSampleBufferRef buffer, uint64_t context) { ++*(int *)context; }
static OSStatus StopAtOne(CMSampleBufferRef buffer, CMItemCount index, void *context) { ++*(int *)context; return index == 1 ? 77 : noErr; }

static void testSampleBuffers(void) {
    CMBlockBufferRef data = Block(100);
    CMVideoFormatDescriptionRef format = Video('avc1', 64, 48, nil);
    CMSampleTimingInfo times[] = {{T(1, 30), T(12, 30), T(1, 30)}, {T(2, 30), T(10, 30), T(2, 30)}, {T(1, 30), T(11, 30), T(3, 30)}}, out[3];
    size_t sizes[] = {20, 30, 50};
    CMSampleBufferRef buffer = NULL, part = NULL;
    CHECK(CMSampleBufferCreate(NULL, data, true, NULL, NULL, format, 3, 2, times, 3, sizes, &buffer) == kCMSampleBufferError_InvalidEntryCount);
    CHECK(CMSampleBufferCreateReady(NULL, data, format, 3, 3, times, 3, sizes, &buffer) == noErr);
    CHECK(CMSampleBufferGetNumSamples(buffer) == 3 && CMSampleBufferIsValid(buffer) && CMSampleBufferDataIsReady(buffer));
    CHECK(Is(CMSampleBufferGetDuration(buffer), 4, 30) && Is(CMSampleBufferGetPresentationTimeStamp(buffer), 10, 30));
    CHECK(Is(CMSampleBufferGetDecodeTimeStamp(buffer), 1, 30) && CMSampleBufferGetTotalSampleSize(buffer) == 100);
    CMItemCount needed = 0;
    CHECK(CMSampleBufferGetSampleTimingInfoArray(buffer, 2, out, &needed) == kCMSampleBufferError_ArrayTooSmall && needed == 3);
    CHECK(CMSampleBufferCopySampleBufferForRange(NULL, buffer, CFRangeMake(1, 2), &part) == noErr);
    CHECK(CMSampleBufferGetNumSamples(part) == 2 && CMBlockBufferGetDataLength(CMSampleBufferGetDataBuffer(part)) == 80);
    CHECK(CMSampleBufferCopySampleBufferForRange(NULL, buffer, CFRangeMake(2, 2), &part) == kCMSampleBufferError_SampleIndexOutOfRange);
    int calls = 0;
    CHECK(CMSampleBufferCallForEachSample(buffer, StopAtOne, &calls) == 77 && calls == 2);
    CHECK(CMSampleBufferSetOutputPresentationTimeStamp(buffer, T(100, 1)) == noErr);
    CHECK(CMTimeCompare(CMSampleBufferGetOutputPresentationTimeStamp(buffer), T(100, 1)) == 0);

    CHECK(CMSampleBufferGetSampleAttachmentsArray(buffer, false) == NULL);
    CFArrayRef each = CMSampleBufferGetSampleAttachmentsArray(buffer, true);
    CHECK(CFArrayGetCount(each) == 3 && CMSampleBufferGetSampleAttachmentsArray(buffer, false) == each);
    CFDictionarySetValue((CFMutableDictionaryRef)CFArrayGetValueAtIndex(each, 1), kCMSampleAttachmentKey_NotSync, kCFBooleanTrue);
    CHECK(CMSampleBufferCreateCopy(NULL, buffer, &part) == noErr && CMSampleBufferGetDataBuffer(part) == data);
    CHECK([[Object(CMSampleBufferGetSampleAttachmentsArray(part, false)) objectAtIndex:1] isEqual:@{@"NotSync" : @YES}]);

    CMSampleTimingInfo time = {T(1, 30), T(10, 30), kCMTimeInvalid};
    size_t size = 10;
    CMSampleBufferCreateReady(NULL, data, format, 3, 1, &time, 1, &size, &buffer);
    CMSetAttachment(buffer, kCMSampleBufferAttachmentKey_TrimDurationAtStart, CMTimeCopyAsDictionary(T(1, 60), NULL), kCMAttachmentMode_ShouldPropagate);
    CHECK(Is(CMSampleBufferGetOutputDuration(buffer), 5, 60) && Is(CMSampleBufferGetOutputPresentationTimeStamp(buffer), 21, 60));

    int made = 0, gone = 0;
    CMSampleBufferCreate(NULL, data, false, MakeReady, &made, format, 1, 1, &time, 1, &size, &buffer);
    CHECK(!CMSampleBufferDataIsReady(buffer) && CMSampleBufferMakeDataReady(buffer) == noErr && made == 1 && CMSampleBufferDataIsReady(buffer));
    CHECK(CMSampleBufferMakeDataReady(buffer) == noErr && made == 1);
    CHECK(CMSampleBufferSetInvalidateCallback(buffer, Invalidated, (uint64_t)&gone) == noErr && CMSampleBufferInvalidate(buffer) == noErr);
    CHECK(gone == 1 && !CMSampleBufferIsValid(buffer) && CMSampleBufferMakeDataReady(buffer) == kCMSampleBufferError_Invalidated);
    CMSampleBufferCreate(NULL, data, false, NULL, NULL, format, 1, 1, &time, 1, &size, &buffer);
    OSStatus why = 0;
    CHECK(CMSampleBufferSetDataFailed(buffer, -5) == noErr && CMSampleBufferHasDataFailed(buffer, &why) && why == -5);
    CMSampleBufferRef other = NULL;
    CMSampleBufferCreate(NULL, data, false, NULL, NULL, format, 1, 1, &time, 1, &size, &buffer);
    CMSampleBufferCreate(NULL, data, false, NULL, NULL, format, 1, 1, &time, 1, &size, &other);
    CHECK(CMSampleBufferTrackDataReadiness(buffer, other) == noErr && !CMSampleBufferDataIsReady(buffer));
    CHECK(CMSampleBufferSetDataReady(other) == noErr && CMSampleBufferDataIsReady(buffer));

    CVPixelBufferRef picture = NULL;
    CVPixelBufferCreate(NULL, 64, 48, kCVPixelFormatType_32BGRA, NULL, &picture);
    CMVideoFormatDescriptionRef exact = NULL;
    CMVideoFormatDescriptionCreateForImageBuffer(NULL, picture, &exact);
    CHECK(CMSampleBufferCreateReadyWithImageBuffer(NULL, picture, exact, &time, &buffer) == noErr && CMSampleBufferGetImageBuffer(buffer) == picture);
    CHECK(CMSampleBufferCreateReadyWithImageBuffer(NULL, picture, format, &time, &buffer) == kCMSampleBufferError_InvalidMediaFormat);
}

static void testAudioSampleBuffers(void) {
    CMBlockBufferRef data = Block(100), kept = NULL;
    CMAudioFormatDescriptionRef pcm = Audio(kAudioFormatLinearPCM, 12, 4, 1, 16), aac = Audio('aac ', 2, 0, 1024, 0);
    CMSampleBufferRef buffer = NULL;
    CHECK(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, pcm, 25, T(5, 1), NULL, &buffer) == noErr);
    CHECK(Is(CMSampleBufferGetDuration(buffer), 25, 44100) && CMSampleBufferGetSampleSize(buffer, 0) == 4);
    size_t needed = 0;
    AudioBufferList list;
    CHECK(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(buffer, &needed, NULL, 0, NULL, NULL, 0, &kept) == noErr && needed == sizeof list);
    CHECK(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(buffer, NULL, &list, sizeof list, NULL, NULL, 0, &kept) == noErr && kept != NULL);
    CHECK(list.mNumberBuffers == 1 && list.mBuffers[0].mDataByteSize == 100 && ((char *)list.mBuffers[0].mData)[5] == 5);
    char frames[40];
    AudioBufferList copy = {1, {{2, sizeof frames, frames}}};
    CHECK(CMSampleBufferCopyPCMDataIntoAudioBufferList(buffer, 2, 10, &copy) == noErr && frames[0] == 8 && frames[39] == 47);
    CHECK(CMSampleBufferCopyPCMDataIntoAudioBufferList(buffer, 20, 10, &copy) == kCMSampleBufferError_SampleIndexOutOfRange);
    AudioStreamPacketDescription packets[] = {{0, 0, 30}, {30, 0, 20}, {50, 0, 50}};
    CHECK(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aac, 3, T(5, 1), packets, &buffer) == noErr);
    CHECK(Is(CMSampleBufferGetDuration(buffer), 3072, 44100) && CMSampleBufferGetSampleSize(buffer, 1) == 20);
    const AudioStreamPacketDescription *found = NULL;
    CHECK(CMSampleBufferGetAudioStreamPacketDescriptionsPtr(buffer, &found, &needed) == noErr && needed == 48 && found[1].mStartOffset == 30);
    CHECK(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aac, 3, T(5, 1), NULL, &buffer) == kCMSampleBufferError_RequiredParameterMissing);
}

static CMTime Seconds(CMBufferRef buffer, void *context) { return T([(__bridge NSNumber *)buffer intValue], 1); }
static CFComparisonResult Order(CMBufferRef first, CMBufferRef second, void *context) {
    return (CFComparisonResult)[(__bridge id)first compare:(__bridge id)second];
}
static void Triggered(void *context, CMBufferQueueTriggerToken token) { ++*(int *)context; }
static OSStatus Validate(CMBufferQueueRef queue, CMBufferRef buffer, void *context) { return [(__bridge NSNumber *)buffer intValue] == 13 ? -42 : noErr; }

static void testBufferQueues(void) {
    // The structure is packed, so a constant one would hold pointers that aren't aligned.
    CMBufferCallbacks callbacks;
    memset(&callbacks, 0, sizeof callbacks);
    callbacks.getDuration = Seconds;
    callbacks.getPresentationTimeStamp = Seconds;
    callbacks.compare = Order;
    CMBufferQueueRef queue = NULL;
    CHECK(CMBufferQueueCreate(NULL, 0, NULL, &queue) == kCMBufferQueueError_RequiredParameterMissing);
    CHECK(CMBufferQueueCreate(NULL, 4, &callbacks, &queue) == noErr && CMBufferQueueIsEmpty(queue));
    int fired = 0;
    CMBufferQueueTriggerToken token = NULL;
    CHECK(CMBufferQueueInstallTrigger(queue, Triggered, &fired, kCMBufferQueueTrigger_WhenDurationBecomesGreaterThan, T(6, 1), &token) == noErr);
    CHECK(CMBufferQueueInstallTrigger(queue, Triggered, &fired, kCMBufferQueueTrigger_WhenDurationBecomesGreaterThan, kCMTimeInvalid, NULL) ==
          kCMBufferQueueError_BadTriggerDuration);
    CHECK(CMBufferQueueSetValidationCallback(queue, Validate, NULL) == noErr && CMBufferQueueEnqueue(queue, (__bridge CFNumberRef) @13) == -42);
    for (NSNumber *number in @[ @5, @2, @9 ]) CHECK(CMBufferQueueEnqueue(queue, (__bridge CFNumberRef)number) == noErr);
    CHECK(fired == 1 && CMBufferQueueTestTrigger(queue, token) && CMBufferQueueGetBufferCount(queue) == 3);
    CHECK(Is(CMBufferQueueGetDuration(queue), 16, 1) && Is(CMBufferQueueGetMaxPresentationTimeStamp(queue), 9, 1));
    CHECK([Object(CMBufferQueueGetHead(queue)) isEqual:@2] && [CFBridgingRelease(CMBufferQueueDequeueAndRetain(queue)) isEqual:@2]);
    CHECK(CMBufferQueueMarkEndOfData(queue) == noErr && CMBufferQueueEnqueue(queue, (__bridge CFNumberRef) @1) == kCMBufferQueueError_EnqueueAfterEndOfData);
    CHECK(CMBufferQueueContainsEndOfData(queue) && !CMBufferQueueIsAtEndOfData(queue));
    CHECK(CMBufferQueueReset(queue) == noErr && CMBufferQueueIsEmpty(queue) && !CMBufferQueueContainsEndOfData(queue));
    CHECK(CMBufferQueueRemoveTrigger(queue, token) == noErr && CMBufferQueueRemoveTrigger(queue, token) == kCMBufferQueueError_InvalidTriggerToken);
    CHECK(CMBufferQueueGetCallbacksForUnsortedSampleBuffers()->compare == NULL);
    CHECK(CMBufferQueueGetCallbacksForSampleBuffersSortedByOutputPTS()->compare != NULL);
}

static void Fired(CFRunLoopTimerRef timer, void *context) { ++*(int *)context; }

static void testTimebases(void) {
    CMClockRef host = CMClockGetHostTimeClock();
    CMTime now = CMClockGetTime(host);
    CHECK(now.timescale == 1000000000 && fabs(CMTimeGetSeconds(CMTimeSubtract(CMClockMakeHostTimeFromSystemUnits(mach_absolute_time()), now))) < 1);
    CHECK(!CMClockMightDrift(host, host));
    if (@available(macOS 27, iOS 27, macCatalyst 27, *)) CHECK(!CMClockImplementsGetPreferredStartTimePattern(host));
    CMTimebaseRef timebase = NULL, second = NULL;
    CHECK(CMTimebaseCreateWithSourceClock(NULL, host, &timebase) == noErr && CMTimebaseGetRate(timebase) == 0 && Is(CMTimebaseGetTime(timebase), 0, 1));
    CHECK(CMTimebaseCreateWithSourceClock(NULL, NULL, &second) == kCMTimebaseError_MissingRequiredParameter);
    CHECK(CMTimebaseCopySourceClock(timebase) == host && CMTimebaseCopySourceTimebase(timebase) == NULL);
    CHECK(CMTimebaseSetTime(timebase, T(5, 1)) == noErr && Is(CMTimebaseGetTime(timebase), 5, 1));
    CHECK(CMTimebaseSetTime(timebase, kCMTimeInvalid) == kCMTimebaseError_MissingRequiredParameter);
    CHECK(CMTimebaseSetRateAndAnchorTime(timebase, 2, T(10, 1), T(1000, 1)) == noErr);
    CHECK(Is(CMSyncConvertTime(T(1001, 1), host, timebase), 12, 1));
    CHECK(CMTimeCompare(CMSyncConvertTime(T(12, 1), timebase, host), T(1001, 1)) == 0);
    CHECK(CMTimebaseCreateWithSourceTimebase(NULL, timebase, &second) == noErr && CMTimebaseCopyUltimateSourceClock(second) == host);
    CHECK(CMTimebaseSetRate(second, 0.5) == noErr && CMTimebaseGetEffectiveRate(second) == 1 && CMSyncGetRelativeRate(second, timebase) == 0.5);
    CHECK(CMTimebaseSetSourceTimebase(timebase, second) == kCMTimebaseError_InvalidParameter);
    CHECK(!CMSyncMightDrift(second, host));

    CMTimebaseSetRate(timebase, 0);
    __block int jumps = 0;
    id observer = [NSNotificationCenter.defaultCenter addObserverForName:Object(kCMTimebaseNotification_TimeJumped) object:Object(timebase) queue:nil
                                                              usingBlock:^(NSNotification *notification) { jumps++; }];
    CMTimebaseSetTime(timebase, T(3, 1));
    CMTimebaseNotificationBarrier(timebase);
    CHECK(jumps == 1);
    [NSNotificationCenter.defaultCenter removeObserver:observer];

    int fired = 0;
    CFRunLoopTimerContext context = {.info = &fired};
    CFRunLoopTimerRef timer = CFRunLoopTimerCreate(NULL, kCMTimebaseFarFutureCFAbsoluteTime, kCMTimebaseVeryLongCFTimeInterval, 0, 0, Fired, &context);
    CHECK(CMTimebaseSetTimerNextFireTime(timebase, timer, T(4, 1), 0) == kCMTimebaseError_InvalidParameter);
    CHECK(CMTimebaseAddTimer(timebase, timer, CFRunLoopGetCurrent()) == noErr);
    CHECK(!CFRunLoopContainsTimer(CFRunLoopGetCurrent(), timer, kCFRunLoopDefaultMode));
    CFRunLoopAddTimer(CFRunLoopGetCurrent(), timer, kCFRunLoopDefaultMode);
    CHECK(CMTimebaseSetTimerNextFireTime(timebase, timer, CMTimeAdd(CMTimebaseGetTime(timebase), T(1, 20)), 0) == noErr);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.1, false);
    CHECK(fired == 0);
    CMTimebaseSetRate(timebase, 1);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 1, true);
    CHECK(fired == 1);
    CHECK(CMTimebaseRemoveTimer(timebase, timer) == noErr && CMTimebaseRemoveTimer(timebase, timer) == kCMTimebaseError_InvalidParameter);
    CFRunLoopTimerInvalidate(timer);
}

int main(void) {
    @autoreleasepool {
        testTypes();
        testTimes();
        testRanges();
        testBlockBuffers();
        testSimpleQueuesAndPools();
        testAttachments();
        if (@available(macOS 14, iOS 17, macCatalyst 17, *)) testTags();
        testVideoFormats();
        testParameterSets();
        testOtherFormats();
        testMetadata();
        testSampleBuffers();
        testAudioSampleBuffers();
        testBufferQueues();
        testTimebases();
        printf("%d checks, %d failures\n", checks, failures);
    }
    return failures != 0;
}
