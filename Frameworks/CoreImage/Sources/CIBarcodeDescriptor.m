// Descriptors of barcodes: the words of a code and its measures.
#import "Internal.h"

/// Archives a descriptor's numbers.
#define PUT(key) [coder encodeInteger:key forKey:@#key]
#define GET(key) [coder decodeIntegerForKey:@#key]
#define PAYLOAD [coder decodeObjectOfClass:NSData.class forKey:@"errorCorrectedPayload"]

@implementation CIBarcodeDescriptor
+ (BOOL)supportsSecureCoding { return YES; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (instancetype)initWithCoder:(NSCoder *)coder { return [super init]; }
@end

@implementation CIQRCodeDescriptor

@synthesize errorCorrectedPayload, symbolVersion, maskPattern, errorCorrectionLevel;

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithPayload:(NSData *)payload symbolVersion:(NSInteger)version maskPattern:(uint8_t)mask errorCorrectionLevel:(CIQRCodeErrorCorrectionLevel)level {
    // QUIRK: the mask isn't checked, though there are only eight. Seen on macOS 27; pinned by descriptorTests.
    BOOL known = level == CIQRCodeErrorCorrectionLevelL || level == CIQRCodeErrorCorrectionLevelM || level == CIQRCodeErrorCorrectionLevelQ || level == CIQRCodeErrorCorrectionLevelH;
    if (!payload || version < 1 || version > 40 || !known) return nil;
    if ((self = [super init])) {
        errorCorrectedPayload = [payload copy];
        symbolVersion = version;
        maskPattern = mask;
        errorCorrectionLevel = level;
    }
    return self;
}

+ (instancetype)descriptorWithPayload:(NSData *)payload symbolVersion:(NSInteger)version maskPattern:(uint8_t)mask errorCorrectionLevel:(CIQRCodeErrorCorrectionLevel)level {
    return [[self alloc] initWithPayload:payload symbolVersion:version maskPattern:mask errorCorrectionLevel:level];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:errorCorrectedPayload forKey:@"errorCorrectedPayload"];
    PUT(symbolVersion); PUT(maskPattern); PUT(errorCorrectionLevel);
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithPayload:PAYLOAD symbolVersion:GET(symbolVersion) maskPattern:GET(maskPattern) errorCorrectionLevel:GET(errorCorrectionLevel)];
}

@end

@implementation CIAztecCodeDescriptor

@synthesize errorCorrectedPayload, isCompact, layerCount, dataCodewordCount;

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithPayload:(NSData *)payload isCompact:(BOOL)compact layerCount:(NSInteger)layers dataCodewordCount:(NSInteger)words {
    // QUIRK: a compact code may have as many layers and words as a full one. Seen on macOS 27; pinned by descriptorTests.
    if (!payload || layers < 1 || layers > 32 || words < 1 || words > 2048) return nil;
    if ((self = [super init])) {
        errorCorrectedPayload = [payload copy];
        isCompact = compact;
        layerCount = layers;
        dataCodewordCount = words;
    }
    return self;
}

+ (instancetype)descriptorWithPayload:(NSData *)payload isCompact:(BOOL)compact layerCount:(NSInteger)layers dataCodewordCount:(NSInteger)words {
    return [[self alloc] initWithPayload:payload isCompact:compact layerCount:layers dataCodewordCount:words];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:errorCorrectedPayload forKey:@"errorCorrectedPayload"];
    PUT(isCompact); PUT(layerCount); PUT(dataCodewordCount);
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithPayload:PAYLOAD isCompact:GET(isCompact) != 0 layerCount:GET(layerCount) dataCodewordCount:GET(dataCodewordCount)];
}

@end

@implementation CIPDF417CodeDescriptor

@synthesize errorCorrectedPayload, isCompact, rowCount, columnCount;

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithPayload:(NSData *)payload isCompact:(BOOL)compact rowCount:(NSInteger)rows columnCount:(NSInteger)columns {
    if (!payload || rows < 3 || rows > 90 || columns < 1 || columns > 30) return nil;
    if ((self = [super init])) {
        errorCorrectedPayload = [payload copy];
        isCompact = compact;
        rowCount = rows;
        columnCount = columns;
    }
    return self;
}

+ (instancetype)descriptorWithPayload:(NSData *)payload isCompact:(BOOL)compact rowCount:(NSInteger)rows columnCount:(NSInteger)columns {
    return [[self alloc] initWithPayload:payload isCompact:compact rowCount:rows columnCount:columns];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:errorCorrectedPayload forKey:@"errorCorrectedPayload"];
    PUT(isCompact); PUT(rowCount); PUT(columnCount);
}

- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithPayload:PAYLOAD isCompact:GET(isCompact) != 0 rowCount:GET(rowCount) columnCount:GET(columnCount)]; }

@end

@implementation CIDataMatrixCodeDescriptor

@synthesize errorCorrectedPayload, rowCount, columnCount, eccVersion;

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithPayload:(NSData *)payload rowCount:(NSInteger)rows columnCount:(NSInteger)columns eccVersion:(CIDataMatrixCodeECCVersion)version {
    if (!payload) return nil;
    if ((self = [super init])) {
        errorCorrectedPayload = [payload copy];
        rowCount = rows;
        columnCount = columns;
        eccVersion = version;
    }
    return self;
}

+ (instancetype)descriptorWithPayload:(NSData *)payload rowCount:(NSInteger)rows columnCount:(NSInteger)columns eccVersion:(CIDataMatrixCodeECCVersion)version {
    return [[self alloc] initWithPayload:payload rowCount:rows columnCount:columns eccVersion:version];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:errorCorrectedPayload forKey:@"errorCorrectedPayload"];
    PUT(rowCount); PUT(columnCount); PUT(eccVersion);
}

- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithPayload:PAYLOAD rowCount:GET(rowCount) columnCount:GET(columnCount) eccVersion:GET(eccVersion)]; }

@end

@implementation NSUserActivity (CIBarcodeDescriptor)
// No activity here comes from a scanned code.
- (CIBarcodeDescriptor *)detectedBarcodeDescriptor { return nil; }
@end
