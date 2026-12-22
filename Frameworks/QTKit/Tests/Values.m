// The values part of QTKit, as a program compiled against the framework's headers sees it.
// With COMPARE_SYSTEM it runs against the system's QTKit and checks only what that one
// still answers: on macOS 27 its time arithmetic, NSValue and NSCoder additions, and
// data references are gone.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>
#import <objc/runtime.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { failures++; fprintf(stderr, "%s:%d: %s\n", __FILE__, __LINE__, #condition); } } while (0)

static BOOL is(QTTime time, long long value, long scale, long flags) {
    return time.timeValue == value && time.timeScale == scale && time.flags == flags;
}

static void checkObserved(void) {
    CHECK(sizeof(QTTime) == 24 && sizeof(QTTimeRange) == 48);
    CHECK(is(QTZeroTime, 0, 1, 0) && is(QTIndefiniteTime, 0, 1, kQTTimeIsIndefinite));
    CHECK(is(QTMakeTime(5, 600), 5, 600, 0) && is(QTMakeTime(5, 0), 0, 1, 1) && is(QTMakeTime(5, -3), 5, -3, 0) && is(QTMakeTime(0, 0), 0, 1, 0));
    CHECK(QTTimeIsIndefinite(QTIndefiniteTime) && !QTTimeIsIndefinite(QTZeroTime));

    NSTimeInterval seconds = -9;
    CHECK(QTGetTimeInterval(QTMakeTime(1, 4), &seconds) && seconds == 0.25);
    CHECK(!QTGetTimeInterval(QTIndefiniteTime, &seconds) && seconds == 0);

    TimeRecord record = { { 7, 7 }, 7, NULL };
    CHECK(QTGetTimeRecord(QTMakeTime((5LL << 32) + 9, 600), &record));
    CHECK(record.value.hi == 5 && record.value.lo == 9 && record.scale == 600 && record.base == NULL);
    CHECK(is(QTMakeTimeWithTimeRecord(record), (5LL << 32) + 9, 600, 0));
    CHECK(!QTGetTimeRecord(QTIndefiniteTime, &record) && record.value.hi == 0 && record.value.lo == 0 && record.scale == 1);
    record.scale = 0;
    CHECK(is(QTMakeTimeWithTimeRecord(record), 0, 1000000, 0));
    record.value.lo = 9;
    CHECK(is(QTMakeTimeWithTimeRecord(record), 0, 1, 1));

    CHECK([QTStringFromTime(QTMakeTime(-1501, 600)) isEqual:@"-0:00:00:02.301/600"]);
    CHECK([QTStringFromTime(QTMakeTime(90061LL * 600 + 7, 600)) isEqual:@"1:01:01:01.07/600"]);
    CHECK(QTStringFromTime(QTIndefiniteTime) == nil);
    CHECK(is(QTTimeFromString(@"1:01:01:01.7/600"), 54036607, 600, 0));
    CHECK(is(QTTimeFromString(@"0:00:00:02.900/600"), 2100, 600, 0));
    for (NSString *text in @[ @"", @"garbage", @"5/30", @"02.15/30", @"0:00:00:02:301/600" ])
        CHECK(is(QTTimeFromString(text), 0, 1, 0));

    QTTimeRange range = QTMakeTimeRange(QTMakeTime(0, 600), QTMakeTime(1200, 600));
    CHECK([QTStringFromTimeRange(range) isEqual:@"0:00:00:00.00/600~0:00:00:02.00/600"]);
    range = QTTimeRangeFromString(QTStringFromTimeRange(range));
    CHECK(is(range.time, 0, 600, 0) && is(range.duration, 1200, 600, 0));
    range = QTTimeRangeFromString(@"");
    CHECK(is(range.time, 0, 1, 0) && is(range.duration, 0, 1, 0));
    range = QTMakeTimeRange(QTIndefiniteTime, QTMakeTime(1, 600));
    CHECK(is(range.time, 0, 1, 1) && is(range.duration, 1, 600, 0));

    SMPTETime timecode = { .mType = kSMPTETimeType30, .mHours = 1, .mMinutes = 2, .mSeconds = 3, .mFrames = 4 };
    CHECK([QTStringFromSMPTETime(timecode) isEqual:@"01:02:03:04"]);
    timecode.mType = kSMPTETimeType2997Drop;
    CHECK([QTStringFromSMPTETime(timecode) isEqual:@"01:02:03;04"]);

    CHECK([QTStringForOSType('moov') isEqual:@"moov"] && [QTStringForOSType(0xA96E616D) isEqual:@"\u00A9nam"]);
    CHECK(QTOSTypeForString(@"moov") == 'moov' && QTOSTypeForString(@"mo") == 0x6D6F);
    CHECK(QTOSTypeForString(@"movies") == 'movi' && QTOSTypeForString(nil) == 0);

    CHECK([QTMetadataCommonKeyTitle isEqual:@"title"]);
    CHECK([QTMediaCharacteristicAudio isEqual:@"ears"] && [QTKitErrorDomain isEqual:@"QTKitErrorDomain"]);
    CHECK([QTMetadataItem conformsToProtocol:@protocol(NSMutableCopying)]);
    CHECK([QTDataReference conformsToProtocol:@protocol(NSSecureCoding)]);
    CHECK([[QTMovieView superclass] isEqual:[NSView class]] && [[QTMovieLayer superclass] isEqual:[CALayer class]]);
    CHECK([[[[QTMovieView alloc] initWithFrame:NSZeroRect].exposedBindings firstObject] isEqual:@"editable"]);
}

#ifndef COMPARE_SYSTEM
static void checkArithmetic(void) {
    CHECK(is(QTMakeTimeScaled(QTMakeTime(1, 3), 600), 200, 600, 0));
    CHECK(is(QTMakeTimeScaled(QTMakeTimeWithTimeInterval(1.5), 600), 900, 600, 0));
    CHECK(QTTimeCompare(QTMakeTime(1, 2), QTMakeTime(300, 600)) == NSOrderedSame);
    CHECK(QTTimeCompare(QTMakeTime(1, 3), QTMakeTime(1, 2)) == NSOrderedAscending);
    CHECK(QTTimeCompare(QTIndefiniteTime, QTMakeTime(1, 2)) == NSOrderedDescending);
    CHECK(is(QTTimeIncrement(QTMakeTime(1, 600), QTMakeTime(1, 30)), 21, 600, 0));
    CHECK(is(QTTimeDecrement(QTMakeTime(1, 600), QTMakeTime(1, 30)), -19, 600, 0));

    QTTimeRange first = QTMakeTimeRange(QTMakeTime(0, 600), QTMakeTime(2, 1));
    QTTimeRange second = QTMakeTimeRange(QTMakeTime(1, 1), QTMakeTime(3, 1));
    CHECK(is(first.duration, 1200, 600, 0) && is(QTTimeRangeEnd(first), 1200, 600, 0));
    CHECK(QTTimeInTimeRange(QTZeroTime, first) && !QTTimeInTimeRange(QTMakeTime(2, 1), first));
    CHECK(QTEqualTimeRanges(first, QTMakeTimeRange(QTZeroTime, QTMakeTime(2, 1))) && !QTEqualTimeRanges(first, second));
    CHECK(QTEqualTimeRanges(QTUnionTimeRange(first, second), QTMakeTimeRange(QTZeroTime, QTMakeTime(4, 1))));
    CHECK(QTEqualTimeRanges(QTIntersectionTimeRange(first, second), QTMakeTimeRange(QTMakeTime(1, 1), QTMakeTime(1, 1))));
}

static void checkAdditions(void) {
    NSValue *time = [NSValue valueWithQTTime:QTMakeTime(7, 600)];
    CHECK(is(time.QTTimeValue, 7, 600, 0) && strcmp(time.objCType, @encode(QTTime)) == 0);
    CHECK([time isEqual:[NSValue valueWithQTTime:QTMakeTime(7, 600)]] && is([@5 QTTimeValue], 0, 1, 0));
    QTTimeRange range = QTMakeTimeRange(QTMakeTime(1, 600), QTMakeTime(2, 600));
    CHECK(QTEqualTimeRanges([NSValue valueWithQTTimeRange:range].QTTimeRangeValue, range));
    SMPTETime timecode = { .mSubframes = 3, .mSubframeDivisor = 80, .mCounter = 9, .mType = kSMPTETimeType2997Drop,
                           .mFlags = kSMPTETimeValid, .mHours = -1, .mMinutes = 2, .mSeconds = 3, .mFrames = 4 };
    CHECK([NSValue valueWithSMPTETime:timecode].SMPTETimeValue.mFrames == 4);

    NSKeyedArchiver *archiver = [[NSKeyedArchiver alloc] initRequiringSecureCoding:YES];
    [archiver encodeQTTime:QTMakeTime(-7, 600) forKey:@"time"];
    [archiver encodeQTTime:QTIndefiniteTime forKey:@"indefinite"];
    [archiver encodeQTTimeRange:range forKey:@"range"];
    [archiver encodeSMPTETime:timecode forKey:@"timecode"];
    [archiver encodeObject:[QTDataReference dataReferenceWithReferenceToData:[NSData dataWithBytes:"abc" length:3]
                                                                        name:@"a.mov" MIMEType:@"video/quicktime"] forKey:@"reference"];
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:archiver.encodedData error:NULL];
    CHECK(is([unarchiver decodeQTTimeForKey:@"time"], -7, 600, 0) && is([unarchiver decodeQTTimeForKey:@"indefinite"], 0, 1, 1));
    CHECK(is([unarchiver decodeQTTimeForKey:@"none"], 0, 1, 0));
    CHECK(QTEqualTimeRanges([unarchiver decodeQTTimeRangeForKey:@"range"], range));
    SMPTETime decoded = [unarchiver decodeSMPTETimeForKey:@"timecode"];
    CHECK(memcmp(&decoded, &timecode, sizeof decoded) == 0);
    QTDataReference *reference = [unarchiver decodeObjectOfClass:[QTDataReference class] forKey:@"reference"];
    CHECK([reference.name isEqual:@"a.mov"] && [reference.MIMEType isEqual:@"video/quicktime"] && reference.referenceData.length == 3);
}

static void checkDataReferences(void) {
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"QTKit data reference.mov"].stringByResolvingSymlinksInPath;
    [[NSFileManager defaultManager] removeItemAtPath:path error:NULL];
    QTDataReference *missing = [QTDataReference dataReferenceWithReferenceToFile:path];
    CHECK([missing.referenceFile isEqual:path] && [missing.referenceURL isEqual:[NSURL fileURLWithPath:path]]);

    [[NSData data] writeToFile:path atomically:YES];
    QTDataReference *file = [QTDataReference dataReferenceWithReferenceToFile:path];
    CHECK([file.dataRefType isEqual:QTDataReferenceTypeFile] && [file.referenceFile isEqual:path] && file.referenceData == nil);
    // The alias record alone finds the file again, through data and through a handle.
    QTDataReference *again = [QTDataReference dataReferenceWithDataRefData:file.dataRefData type:QTDataReferenceTypeFile];
    CHECK([again.referenceFile.stringByResolvingSymlinksInPath isEqual:path]);
    again = [QTDataReference dataReferenceWithDataRef:file.dataRef type:QTDataReferenceTypeFile];
    CHECK([again.dataRefData isEqual:file.dataRefData] && file.dataRef == file.dataRef);
    [[NSFileManager defaultManager] removeItemAtPath:path error:NULL];

    NSURL *address = [NSURL URLWithString:@"http://example.com/a.mov"];
    QTDataReference *url = [QTDataReference dataReferenceWithReferenceToURL:address];
    CHECK([url.dataRefType isEqual:QTDataReferenceTypeURL] && [url.referenceURL isEqual:address] && url.referenceFile == nil);
    [url setDataRefType:QTDataReferenceTypeHandle];
    CHECK(url.referenceURL == nil && url.referenceData.length == address.absoluteString.length + 1);
    [url setDataRef:file.dataRef];
    CHECK([url.dataRefData isEqual:file.dataRefData]);
    CHECK([QTDataReference dataReferenceWithDataRef:NULL type:QTDataReferenceTypeURL] == nil);
}

static void checkExports(void) {
    // The system's framework leaves these without a value on macOS 27.
    CHECK([QTErrorRecordingSuccessfullyFinishedKey isEqual:QTErrorRecordingSuccesfullyFinishedKey]);
    CHECK([QTMetadataID3MetadataKeyAlbumTitle isEqual:@"TALB"]);
    Ivar format = class_getInstanceVariable(NSClassFromString(@"QTAudioCompressionOptions"), "_asbd");
    CHECK(format != NULL && strncmp(ivar_getTypeEncoding(format), "{AudioStreamBasicDescription", 28) == 0);
    CHECK([NSClassFromString(@"QTHUDTimeline") superclass] == NSClassFromString(@"QTHUDSlider"));
}
#endif

int main(void) {
    @autoreleasepool {
        checkObserved();
#ifndef COMPARE_SYSTEM
        checkArithmetic();
        checkAdditions();
        checkDataReferences();
        checkExports();
#endif
    }
    if (failures == 0) puts("QTKit values: all checks passed");
    return failures == 0 ? 0 : 1;
}
