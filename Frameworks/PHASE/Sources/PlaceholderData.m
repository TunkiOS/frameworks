// The constants PHASE exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <PHASE/PHASE.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");

const NSErrorDomain PHASEAssetErrorDomain = @"PHASEAssetErrorDomain";
const NSErrorDomain PHASEErrorDomain = @"PHASEErrorDomain";
const NSErrorDomain PHASESoundEventErrorDomain = @"PHASESoundEventErrorDomain";
const PHASESpatialCategory _Nonnull PHASESpatialCategoryDirectPathTransmission = @"PHASEDirectPathTransmission";
const PHASESpatialCategory _Nonnull PHASESpatialCategoryEarlyReflections = @"PHASEEarlyReflections";
const PHASESpatialCategory _Nonnull PHASESpatialCategoryLateReverb = @"PHASELateReverb";
