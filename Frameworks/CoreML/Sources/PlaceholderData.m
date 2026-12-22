// The constants CoreML exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CoreML/CoreML.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

const MLFeatureValueImageOption _Nonnull MLFeatureValueImageOptionCropAndScale = @"MLFeatureValueImageOptionCropAndScale";
const MLFeatureValueImageOption _Nonnull MLFeatureValueImageOptionCropRect = @"MLFeatureValueImageOptionCropRect";
const MLModelMetadataKey MLModelAuthorKey = @"MLModelAuthorKey";
const MLModelMetadataKey MLModelCreatorDefinedKey = @"MLModelCreatorDefinedKey";
const MLModelMetadataKey MLModelDescriptionKey = @"MLModelDescriptionKey";
NSString *const _Nonnull MLModelErrorDomain = @"com.apple.CoreML";
const MLModelMetadataKey MLModelLicenseKey = @"MLModelLicenseKey";
const MLModelMetadataKey MLModelVersionStringKey = @"MLModelVersionStringKey";
