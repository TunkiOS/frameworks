#import "Internal.h"
#import <ImageIO/ImageIO.h>

#pragma mark Formats

/// The names Core Video has for colors that are numbered. NULL for one without a name here.
static CFStringRef Primaries(NSInteger number) {
    switch (number) {
        case 1: return kCVImageBufferColorPrimaries_ITU_R_709_2;
        case 5: return kCVImageBufferColorPrimaries_EBU_3213;
        case 6: return kCVImageBufferColorPrimaries_SMPTE_C;
        case 9: return kCVImageBufferColorPrimaries_ITU_R_2020;
        case 12: return kCVImageBufferColorPrimaries_P3_D65;
        default: return NULL;
    }
}
static CFStringRef Transfer(NSInteger number) {
    switch (number) {
        case 1: case 6: return kCVImageBufferTransferFunction_ITU_R_709_2;
        case 13: return kCVImageBufferTransferFunction_sRGB;
        case 14: return kCVImageBufferTransferFunction_ITU_R_2020;
        case 16: return kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ;
        case 18: return kCVImageBufferTransferFunction_ITU_R_2100_HLG;
        default: return NULL;
    }
}
static CFStringRef Matrix(NSInteger number) {
    switch (number) {
        case 1: return kCVImageBufferYCbCrMatrix_ITU_R_709_2;
        case 5: case 6: return kCVImageBufferYCbCrMatrix_ITU_R_601_4;
        case 9: return kCVImageBufferYCbCrMatrix_ITU_R_2020;
        default: return NULL;
    }
}

CMFormatDescriptionRef AVFXCopyDescription(AVFXFormat *format) {
    if (!format) return NULL;
    CMFormatDescriptionRef made = NULL;
    if (format.type == kCMMediaType_Video) {
        NSMutableDictionary *more = [NSMutableDictionary dictionary];
        more[(__bridge NSString *)kCMFormatDescriptionExtension_PixelAspectRatio] = @{
            (__bridge NSString *)kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing: @(format.horizontalSpacing),
            (__bridge NSString *)kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing: @(format.verticalSpacing),
        };
        more[(__bridge NSString *)kCMFormatDescriptionExtension_ColorPrimaries] = (__bridge NSString *)Primaries(format.primaries);
        more[(__bridge NSString *)kCMFormatDescriptionExtension_TransferFunction] = (__bridge NSString *)Transfer(format.transfer);
        more[(__bridge NSString *)kCMFormatDescriptionExtension_YCbCrMatrix] = (__bridge NSString *)Matrix(format.matrix);
        if (format.settings && format.settingsName) {
            more[(__bridge NSString *)kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms] = @{format.settingsName: format.settings};
        }
        CMVideoFormatDescriptionCreate(NULL, format.codec, format.width, format.height, (__bridge CFDictionaryRef)more, &made);
    } else if (format.type == kCMMediaType_Audio) {
        AudioStreamBasicDescription sound = {0};
        [format getDescription:&sound];
        AudioChannelLayout layout = {.mChannelLayoutTag = format.channelLayout};
        NSData *cookie = format.settings;
        CMAudioFormatDescriptionCreate(NULL, &sound, layout.mChannelLayoutTag ? offsetof(AudioChannelLayout, mChannelDescriptions) : 0, layout.mChannelLayoutTag ? &layout : NULL,
                                       cookie.length, cookie.bytes, NULL, &made);
    } else {
        CMFormatDescriptionCreate(NULL, format.type, format.codec, NULL, &made);
    }
    return made;
}
AVFXFormat *AVFXFormatOf(CMFormatDescriptionRef description) {
    if (!description) return nil;
    if (CMFormatDescriptionGetMediaType(description) == kCMMediaType_Audio) {
        const AudioStreamBasicDescription *sound = CMAudioFormatDescriptionGetStreamBasicDescription(description);
        size_t length = 0;
        const void *cookie = CMAudioFormatDescriptionGetMagicCookie(description, &length);
        return sound ? [AVFXFormat sound:sound cookie:cookie ? [NSData dataWithBytes:cookie length:length] : nil] : nil;
    }
    if (CMFormatDescriptionGetMediaType(description) != kCMMediaType_Video) return nil;
    CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(description);
    NSDictionary *atoms = (__bridge NSDictionary *)CMFormatDescriptionGetExtension(description, kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms);
    id settings = nil;
    for (NSString *name in @[@"avcC", @"hvcC", @"av1C", @"vpcC", @"esds"]) if (atoms[name]) settings = atoms[name];
    // An atom that comes more than once is an array.
    if ([settings isKindOfClass:NSArray.class]) settings = [settings firstObject];
    return [AVFXFormat pictures:CMFormatDescriptionGetMediaSubType(description) width:size.width height:size.height settings:settings];
}

#pragma mark Pictures

CVPixelBufferRef AVFXCopyPixels(AVFXPicture *picture, NSDictionary *attributes) {
    if (!picture) return NULL;
    NSMutableDictionary *wanted = [NSMutableDictionary dictionaryWithDictionary:@{(__bridge NSString *)kCVPixelBufferIOSurfacePropertiesKey: @{}}];
    [wanted addEntriesFromDictionary:attributes ?: @{}];
    [wanted removeObjectsForKeys:@[(__bridge NSString *)kCVPixelBufferPixelFormatTypeKey, (__bridge NSString *)kCVPixelBufferWidthKey, (__bridge NSString *)kCVPixelBufferHeightKey]];
    CVPixelBufferRef pixels = NULL;
    if (CVPixelBufferCreate(NULL, picture.width, picture.height, picture.kind, (__bridge CFDictionaryRef)wanted, &pixels)) return NULL;
    CVPixelBufferLockBaseAddress(pixels, 0);
    BOOL isPlanar = CVPixelBufferIsPlanar(pixels);
    for (NSInteger plane = 0; plane < picture.planeCount; plane++) {
        void *bytes = isPlanar ? CVPixelBufferGetBaseAddressOfPlane(pixels, plane) : CVPixelBufferGetBaseAddress(pixels);
        size_t row = isPlanar ? CVPixelBufferGetBytesPerRowOfPlane(pixels, plane) : CVPixelBufferGetBytesPerRow(pixels);
        [picture copyPlane:plane to:bytes row:row rows:isPlanar ? CVPixelBufferGetHeightOfPlane(pixels, plane) : CVPixelBufferGetHeight(pixels)];
    }
    CVPixelBufferUnlockBaseAddress(pixels, 0);
    if (isPlanar) {
        CVBufferSetAttachment(pixels, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, kCVAttachmentMode_ShouldPropagate);
        CVBufferSetAttachment(pixels, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, kCVAttachmentMode_ShouldPropagate);
        CVBufferSetAttachment(pixels, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_ITU_R_709_2, kCVAttachmentMode_ShouldPropagate);
    }
    return pixels;
}
AVFXPicture *AVFXPictureOf(CVPixelBufferRef pixels) {
    if (!pixels) return nil;
    CVPixelBufferLockBaseAddress(pixels, kCVPixelBufferLock_ReadOnly);
    const void *planes[4] = {NULL};
    size_t rows[4] = {0}, count = MIN(CVPixelBufferGetPlaneCount(pixels), (size_t)4);
    if (count) {
        for (size_t plane = 0; plane < count; plane++) {
            planes[plane] = CVPixelBufferGetBaseAddressOfPlane(pixels, plane), rows[plane] = CVPixelBufferGetBytesPerRowOfPlane(pixels, plane);
        }
    } else {
        planes[0] = CVPixelBufferGetBaseAddress(pixels), rows[0] = CVPixelBufferGetBytesPerRow(pixels);
    }
    AVFXPicture *picture = [AVFXPicture width:CVPixelBufferGetWidth(pixels) height:CVPixelBufferGetHeight(pixels) kind:CVPixelBufferGetPixelFormatType(pixels) planes:planes rows:rows];
    CVPixelBufferUnlockBaseAddress(pixels, kCVPixelBufferLock_ReadOnly);
    return picture;
}
CGImageRef AVFXCopyImage(AVFXPicture *picture) {
    picture = [picture as:kCVPixelFormatType_32BGRA width:0 height:0];
    if (!picture) return NULL;
    size_t row = picture.width * 4;
    NSMutableData *data = [NSMutableData dataWithLength:row * picture.height];
    [picture copyPlane:0 to:data.mutableBytes row:row rows:picture.height];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceITUR_709);
    CGImageRef image = CGImageCreate(picture.width, picture.height, 8, 32, row, space, (CGBitmapInfo)kCGImageAlphaNoneSkipFirst | kCGBitmapByteOrder32Little, provider, NULL, false, kCGRenderingIntentDefault);
    CGColorSpaceRelease(space);
    CGDataProviderRelease(provider);
    return image;
}

#pragma mark Samples

CMSampleBufferRef AVFXCopySampleBuffer(AVFXSample *sample, CMFormatDescriptionRef description) {
    if (!sample) return NULL;
    CMSampleTimingInfo timing = {sample.duration, sample.time, sample.decodeTime};
    CMSampleBufferRef made = NULL;
    if (sample.picture) {
        CVPixelBufferRef pixels = AVFXCopyPixels(sample.picture, nil);
        if (!pixels) return NULL;
        CMVideoFormatDescriptionRef format = NULL;
        CMVideoFormatDescriptionCreateForImageBuffer(NULL, pixels, &format);
        if (format) {
            CMSampleBufferCreateReadyWithImageBuffer(NULL, pixels, format, &timing, &made);
            CFRelease(format);
        }
        CVPixelBufferRelease(pixels);
        return made;
    }
    NSData *data = sample.data;
    CMFormatDescriptionRef format = description ? (CMFormatDescriptionRef)CFRetain(description) : AVFXCopyDescription(sample.format);
    CMBlockBufferRef block = NULL;
    if (!CMBlockBufferCreateWithMemoryBlock(NULL, NULL, data.length, NULL, NULL, 0, data.length, kCMBlockBufferAssureMemoryNowFlag, &block)) {
        if (data.length) CMBlockBufferReplaceDataBytes(data.bytes, block, 0, data.length);
        NSArray<NSNumber *> *lengths = sample.sizes;
        size_t *sizes = calloc(MAX(lengths.count, 1), sizeof(size_t));
        for (NSUInteger index = 0; index < lengths.count; index++) sizes[index] = lengths[index].unsignedLongValue;
        CMSampleBufferCreateReady(NULL, block, format, sample.count, 1, &timing, lengths.count, sizes, &made);
        free(sizes);
        CFRelease(block);
    }
    if (format) CFRelease(format);
    if (made && sample.format.type == kCMMediaType_Video) {
        CFMutableDictionaryRef notes = (CFMutableDictionaryRef)CFArrayGetValueAtIndex(CMSampleBufferGetSampleAttachmentsArray(made, true), 0);
        if (!sample.isSync) CFDictionarySetValue(notes, kCMSampleAttachmentKey_NotSync, kCFBooleanTrue);
        CFDictionarySetValue(notes, kCMSampleAttachmentKey_DependsOnOthers, sample.isSync ? kCFBooleanFalse : kCFBooleanTrue);
        if (sample.isHidden) CFDictionarySetValue(notes, kCMSampleAttachmentKey_DoNotDisplay, kCFBooleanTrue);
    }
    return made;
}
AVFXSample *AVFXSampleOf(CMSampleBufferRef buffer) {
    CMBlockBufferRef block = CMSampleBufferGetDataBuffer(buffer);
    CMItemCount count = CMSampleBufferGetNumSamples(buffer);
    if (!block || count <= 0) return nil;
    NSMutableData *data = [NSMutableData dataWithLength:CMBlockBufferGetDataLength(block)];
    if (CMBlockBufferCopyDataBytes(block, 0, data.length, data.mutableBytes)) return nil;
    CMItemCount sizeCount = 0;
    CMSampleBufferGetSampleSizeArray(buffer, 0, NULL, &sizeCount);
    size_t *sizes = calloc(MAX(sizeCount, 1), sizeof(size_t));
    CMSampleBufferGetSampleSizeArray(buffer, sizeCount, sizes, NULL);
    CMSampleTimingInfo timing = {kCMTimeInvalid, kCMTimeInvalid, kCMTimeInvalid};
    CMSampleBufferGetSampleTimingInfo(buffer, 0, &timing);
    CFArrayRef notes = CMSampleBufferGetSampleAttachmentsArray(buffer, false);
    BOOL isSync = !notes || !CFArrayGetCount(notes) || CFDictionaryGetValue(CFArrayGetValueAtIndex(notes, 0), kCMSampleAttachmentKey_NotSync) != kCFBooleanTrue;
    AVFXSample *sample = [AVFXSample data:data format:AVFXFormatOf(CMSampleBufferGetFormatDescription(buffer)) count:count sizes:sizes sizeCount:sizeCount
                                       at:timing.presentationTimeStamp decodedAt:timing.decodeTimeStamp lasting:timing.duration isSync:isSync];
    free(sizes);
    return sample;
}
