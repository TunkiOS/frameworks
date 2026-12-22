// The constants SensitiveContentAnalysis exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SensitiveContentAnalysis/SensitiveContentAnalysis.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");
__asm__(".linker_option \"-framework\", \"VideoToolbox\"");

const SCSensitiveContentType _Nonnull SCSensitiveContentTypeGoreOrViolence = @"GoreOrViolence";
const SCSensitiveContentType _Nonnull SCSensitiveContentTypeSexuallyExplicit = @"SexuallyExplicit";
