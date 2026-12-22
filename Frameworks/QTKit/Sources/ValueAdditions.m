// QTKit's times in Foundation's values and coders. These are categories on classes the
// framework does not own.
#import <QTKit/QTKit.h>

@implementation NSValue (NSValueQTTimeExtensions)

+ (NSValue *)valueWithQTTime:(QTTime)time {
    return [self valueWithBytes:&time objCType:@encode(QTTime)];
}

- (QTTime)QTTimeValue {
    QTTime time = QTZeroTime;
    if (strcmp(self.objCType, @encode(QTTime)) == 0) [self getValue:&time size:sizeof time];
    return time;
}

@end

@implementation NSValue (NSValueQTTimeRangeExtensions)

+ (NSValue *)valueWithQTTimeRange:(QTTimeRange)range {
    return [self valueWithBytes:&range objCType:@encode(QTTimeRange)];
}

- (QTTimeRange)QTTimeRangeValue {
    QTTimeRange range = { QTZeroTime, QTZeroTime };
    if (strcmp(self.objCType, @encode(QTTimeRange)) == 0) [self getValue:&range size:sizeof range];
    return range;
}

@end

@implementation NSValue (NSValueQTSMPTETimeExtensions)

+ (NSValue *)valueWithSMPTETime:(SMPTETime)time {
    return [self valueWithBytes:&time objCType:@encode(SMPTETime)];
}

- (SMPTETime)SMPTETimeValue {
    SMPTETime time = {0};
    if (strcmp(self.objCType, @encode(SMPTETime)) == 0) [self getValue:&time size:sizeof time];
    return time;
}

@end

// An archived time is its fields in order, each a big-endian 64-bit integer.

static void encodeFields(NSCoder *coder, NSString *key, const int64_t *fields, size_t count) {
    int64_t bytes[count];
    for (size_t i = 0; i < count; i++) bytes[i] = (int64_t)CFSwapInt64HostToBig((uint64_t)fields[i]);
    [coder encodeBytes:(const uint8_t *)bytes length:sizeof bytes forKey:key];
}

static BOOL decodeFields(NSCoder *coder, NSString *key, int64_t *fields, size_t count) {
    NSUInteger length = 0;
    const uint8_t *bytes = [coder containsValueForKey:key] ? [coder decodeBytesForKey:key returnedLength:&length] : NULL;
    if (bytes == NULL || length != count * sizeof *fields) return NO;
    memcpy(fields, bytes, length);
    for (size_t i = 0; i < count; i++) fields[i] = (int64_t)CFSwapInt64BigToHost((uint64_t)fields[i]);
    return YES;
}

@implementation NSCoder (NSQTTimeCoding)

- (void)encodeQTTime:(QTTime)time forKey:(NSString *)key {
    encodeFields(self, key, (int64_t[]){ time.timeValue, time.timeScale, time.flags }, 3);
}

- (QTTime)decodeQTTimeForKey:(NSString *)key {
    int64_t fields[3];
    if (!decodeFields(self, key, fields, 3)) return QTZeroTime;
    return (QTTime){ fields[0], fields[1], fields[2] };
}

@end

@implementation NSCoder (NSQTTimeRangeCoding)

- (void)encodeQTTimeRange:(QTTimeRange)range forKey:(NSString *)key {
    encodeFields(self, key, (int64_t[]){
        range.time.timeValue, range.time.timeScale, range.time.flags,
        range.duration.timeValue, range.duration.timeScale, range.duration.flags,
    }, 6);
}

- (QTTimeRange)decodeQTTimeRangeForKey:(NSString *)key {
    int64_t fields[6];
    if (!decodeFields(self, key, fields, 6)) return (QTTimeRange){ QTZeroTime, QTZeroTime };
    return (QTTimeRange){ { fields[0], fields[1], fields[2] }, { fields[3], fields[4], fields[5] } };
}

@end

@implementation NSCoder (NSCoderQTSMPTETimeCoding)

- (void)encodeSMPTETime:(SMPTETime)time forKey:(NSString *)key {
    encodeFields(self, key, (int64_t[]){
        time.mSubframes, time.mSubframeDivisor, time.mCounter, time.mType, time.mFlags,
        time.mHours, time.mMinutes, time.mSeconds, time.mFrames,
    }, 9);
}

- (SMPTETime)decodeSMPTETimeForKey:(NSString *)key {
    int64_t fields[9];
    if (!decodeFields(self, key, fields, 9)) return (SMPTETime){0};
    return (SMPTETime){
        .mSubframes = (SInt16)fields[0], .mSubframeDivisor = (SInt16)fields[1], .mCounter = (UInt32)fields[2],
        .mType = (SMPTETimeType)fields[3], .mFlags = (SMPTETimeFlags)fields[4],
        .mHours = (SInt16)fields[5], .mMinutes = (SInt16)fields[6], .mSeconds = (SInt16)fields[7], .mFrames = (SInt16)fields[8],
    };
}

@end
