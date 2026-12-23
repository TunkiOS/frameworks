#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A code of any kind, by what it holds rather than how it looks.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIBarcodeDescriptor : NSObject <NSSecureCoding, NSCopying>
@end

enum __attribute__((enum_extensibility(open))) CIQRCodeErrorCorrectionLevel : NSInteger;
typedef enum CIQRCodeErrorCorrectionLevel CIQRCodeErrorCorrectionLevel;

/// How much of a QR code may be damaged.
enum __attribute__((swift_name("CIQRCodeDescriptor.ErrorCorrectionLevel"))) CIQRCodeErrorCorrectionLevel : NSInteger {
    /// About 7 in 100.
    CIQRCodeErrorCorrectionLevelL __attribute__((swift_name("levelL"))) = 'L',
    /// About 15 in 100.
    CIQRCodeErrorCorrectionLevelM __attribute__((swift_name("levelM"))) = 'M',
    /// About 25 in 100.
    CIQRCodeErrorCorrectionLevelQ __attribute__((swift_name("levelQ"))) = 'Q',
    /// About 30 in 100.
    CIQRCodeErrorCorrectionLevelH __attribute__((swift_name("levelH"))) = 'H'
};

/// A QR code.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIQRCodeDescriptor : CIBarcodeDescriptor {
@protected
    NSData *errorCorrectedPayload;
    NSInteger symbolVersion;
    uint8_t maskPattern;
    CIQRCodeErrorCorrectionLevel errorCorrectionLevel;
}
/// The code's bytes, with those that repair damage.
@property (readonly) NSData * _Nonnull errorCorrectedPayload;
/// The size of the code, from 1 to 40.
@property (readonly) NSInteger symbolVersion;
/// The number of the pattern laid over the data.
@property (readonly) uint8_t maskPattern;
/// How much of the code may be damaged.
@property (readonly) CIQRCodeErrorCorrectionLevel errorCorrectionLevel;
/// Describes a code; nil for a version or level that doesn't exist.
- (nullable instancetype)initWithPayload:(nonnull NSData *)errorCorrectedPayload symbolVersion:(NSInteger)symbolVersion maskPattern:(uint8_t)maskPattern errorCorrectionLevel:(CIQRCodeErrorCorrectionLevel)errorCorrectionLevel;
/// A new description; nil for a version or level that doesn't exist.
+ (nullable instancetype)descriptorWithPayload:(nonnull NSData *)errorCorrectedPayload symbolVersion:(NSInteger)symbolVersion maskPattern:(uint8_t)maskPattern errorCorrectionLevel:(CIQRCodeErrorCorrectionLevel)errorCorrectionLevel;
@end

/// An Aztec code.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIAztecCodeDescriptor : CIBarcodeDescriptor {
@protected
    NSData *errorCorrectedPayload;
    BOOL isCompact;
    NSInteger layerCount;
    NSInteger dataCodewordCount;
}
/// The code's bytes, with those that repair damage.
@property (readonly) NSData * _Nonnull errorCorrectedPayload;
/// Whether it is of the compact form.
@property (readonly) BOOL isCompact;
/// The number of layers around the center.
@property (readonly) NSInteger layerCount;
/// The number of words that hold data.
@property (readonly) NSInteger dataCodewordCount;
/// Describes a code; nil for less than 1 or more than 32 layers, or more than 2048 words.
- (nullable instancetype)initWithPayload:(nonnull NSData *)errorCorrectedPayload isCompact:(BOOL)isCompact layerCount:(NSInteger)layerCount dataCodewordCount:(NSInteger)dataCodewordCount;
/// A new description; nil for counts out of range.
+ (nullable instancetype)descriptorWithPayload:(nonnull NSData *)errorCorrectedPayload isCompact:(BOOL)isCompact layerCount:(NSInteger)layerCount dataCodewordCount:(NSInteger)dataCodewordCount;
@end

/// A PDF417 code.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIPDF417CodeDescriptor : CIBarcodeDescriptor {
@protected
    NSData *errorCorrectedPayload;
    BOOL isCompact;
    NSInteger rowCount;
    NSInteger columnCount;
}
/// The code's bytes, with those that repair damage.
@property (readonly) NSData * _Nonnull errorCorrectedPayload;
/// Whether it is of the compact form.
@property (readonly) BOOL isCompact;
/// The number of rows.
@property (readonly) NSInteger rowCount;
/// The number of columns.
@property (readonly) NSInteger columnCount;
/// Describes a code; nil unless it has 3 to 90 rows and 1 to 30 columns.
- (nullable instancetype)initWithPayload:(nonnull NSData *)errorCorrectedPayload isCompact:(BOOL)isCompact rowCount:(NSInteger)rowCount columnCount:(NSInteger)columnCount;
/// A new description; nil for counts out of range.
+ (nullable instancetype)descriptorWithPayload:(nonnull NSData *)errorCorrectedPayload isCompact:(BOOL)isCompact rowCount:(NSInteger)rowCount columnCount:(NSInteger)columnCount;
@end

enum __attribute__((enum_extensibility(open))) CIDataMatrixCodeECCVersion : NSInteger;
typedef enum CIDataMatrixCodeECCVersion CIDataMatrixCodeECCVersion;

/// The kind of error correction in a Data Matrix code.
enum __attribute__((swift_name("CIDataMatrixCodeDescriptor.ECCVersion"))) CIDataMatrixCodeECCVersion : NSInteger {
    /// ECC 0.
    CIDataMatrixCodeECCVersion000 __attribute__((swift_name("v000"))) = 0,
    /// ECC 50.
    CIDataMatrixCodeECCVersion050 __attribute__((swift_name("v050"))) = 50,
    /// ECC 80.
    CIDataMatrixCodeECCVersion080 __attribute__((swift_name("v080"))) = 80,
    /// ECC 100.
    CIDataMatrixCodeECCVersion100 __attribute__((swift_name("v100"))) = 100,
    /// ECC 140.
    CIDataMatrixCodeECCVersion140 __attribute__((swift_name("v140"))) = 140,
    /// ECC 200.
    CIDataMatrixCodeECCVersion200 __attribute__((swift_name("v200"))) = 200
};

/// A Data Matrix code.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIDataMatrixCodeDescriptor : CIBarcodeDescriptor {
@protected
    NSData *errorCorrectedPayload;
    NSInteger rowCount;
    NSInteger columnCount;
    CIDataMatrixCodeECCVersion eccVersion;
}
/// The code's bytes, with those that repair damage.
@property (readonly) NSData * _Nonnull errorCorrectedPayload;
/// The number of rows.
@property (readonly) NSInteger rowCount;
/// The number of columns.
@property (readonly) NSInteger columnCount;
/// The kind of error correction.
@property (readonly) CIDataMatrixCodeECCVersion eccVersion;
/// Describes a code. The counts aren't checked.
- (nullable instancetype)initWithPayload:(nonnull NSData *)errorCorrectedPayload rowCount:(NSInteger)rowCount columnCount:(NSInteger)columnCount eccVersion:(CIDataMatrixCodeECCVersion)eccVersion;
/// A new description. The counts aren't checked.
+ (nullable instancetype)descriptorWithPayload:(nonnull NSData *)errorCorrectedPayload rowCount:(NSInteger)rowCount columnCount:(NSInteger)columnCount eccVersion:(CIDataMatrixCodeECCVersion)eccVersion;
@end

@class NSUserActivity;

/// The code that led to an activity.
@interface NSUserActivity(CIBarcodeDescriptor)
/// The code that was scanned, or nil.
@property (readonly, copy, nonatomic, nullable) CIBarcodeDescriptor *detectedBarcodeDescriptor API_AVAILABLE(ios(11.3), macos(10.13.4), tvos(11.3));
@end

#endif

#ifdef __cplusplus
}
#endif
