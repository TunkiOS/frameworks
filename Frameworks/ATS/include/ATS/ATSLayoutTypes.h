#pragma once
#include <os/availability.h>
#include <ATS/SFNTLayoutTypes.h>
#include <ATS/ATSTypes.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kATSUseGlyphAdvance = 2147483647,
    kATSUseLineHeight = 2147483647,
    kATSNoTracking = (int)2147483648U
};

enum {
    kATSUseCaretOrigins = 0,
    kATSUseDeviceOrigins = 1,
    kATSUseFractionalOrigins = 2,
    kATSUseOriginFlags = 3
};
typedef UInt32 ATSULayoutOperationSelector;

enum {
    kATSULayoutOperationNone = 0,
    kATSULayoutOperationJustification = 1,
    kATSULayoutOperationMorph = 2,
    kATSULayoutOperationKerningAdjustment = 4,
    kATSULayoutOperationBaselineAdjustment = 8,
    kATSULayoutOperationTrackingAdjustment = 16,
    kATSULayoutOperationPostLayoutAdjustment = 32,
    kATSULayoutOperationAppleReserved = (UInt32)4294967232U
};
typedef UInt32 ATSULayoutOperationCallbackStatus;

enum {
    kATSULayoutOperationCallbackStatusHandled = 0,
    kATSULayoutOperationCallbackStatusContinue = 1
};
typedef UInt32 ATSLineLayoutOptions;

enum {
    kATSLineNoLayoutOptions = 0,
    kATSLineIsDisplayOnly = 1,
    kATSLineHasNoHangers = 2,
    kATSLineHasNoOpticalAlignment = 4,
    kATSLineKeepSpacesOutOfMargin = 8,
    kATSLineNoSpecialJustification = 16,
    kATSLineLastNoJustification = 32,
    kATSLineFractDisable = 64,
    kATSLineImposeNoAngleForEnds = 128,
    kATSLineFillOutToWidth = 256,
    kATSLineTabAdjustEnabled = 512,
    kATSLineIgnoreFontLeading = 1024,
    kATSLineApplyAntiAliasing = 2048,
    kATSLineNoAntiAliasing = 4096,
    kATSLineDisableNegativeJustification = 8192,
    kATSLineDisableAutoAdjustDisplayPos = 16384,
    kATSLineUseQDRendering = 32768,
    kATSLineDisableAllJustification = 65536,
    kATSLineDisableAllGlyphMorphing = 131072,
    kATSLineDisableAllKerningAdjustments = 262144,
    kATSLineDisableAllBaselineAdjustments = 524288,
    kATSLineDisableAllTrackingAdjustments = 1048576,
    kATSLineDisableAllLayoutOperations = kATSLineDisableAllJustification | kATSLineDisableAllGlyphMorphing | kATSLineDisableAllKerningAdjustments | kATSLineDisableAllBaselineAdjustments | kATSLineDisableAllTrackingAdjustments,
    kATSLineUseDeviceMetrics = 16777216,
    kATSLineBreakToNearestCharacter = 33554432,
    kATSLineAppleReserved = (UInt32)4242538496U
};
typedef UInt32 ATSStyleRenderingOptions;

enum {
    kATSStyleNoOptions = 0,
    kATSStyleNoHinting = 1,
    kATSStyleApplyAntiAliasing = 2,
    kATSStyleNoAntiAliasing = 4,
    kATSStyleAppleReserved = (UInt32)4294967288U,
    kATSStyleApplyHints = kATSStyleNoOptions
};
typedef UInt32 ATSGlyphInfoFlags;

enum {
    kATSGlyphInfoAppleReserved = 536608744,
    kATSGlyphInfoIsAttachment = (UInt32)2147483648U,
    kATSGlyphInfoIsLTHanger = 1073741824,
    kATSGlyphInfoIsRBHanger = 536870912,
    kATSGlyphInfoTerminatorGlyph = 524288,
    kATSGlyphInfoIsWhiteSpace = 262144,
    kATSGlyphInfoHasImposedWidth = 16,
    kATSGlyphInfoByteSizeMask = 7
};

#pragma pack(push, 2)
struct ATSLayoutRecord {
    ATSGlyphRef glyphID;
    ATSGlyphInfoFlags flags;
    ByteCount originalOffset;
    Fixed realPos;
};
#pragma pack(pop)
typedef struct ATSLayoutRecord ATSLayoutRecord;

struct ATSTrapezoid {
    FixedPoint upperLeft;
    FixedPoint upperRight;
    FixedPoint lowerRight;
    FixedPoint lowerLeft;
};
typedef struct ATSTrapezoid ATSTrapezoid;

#pragma pack(push, 2)
struct ATSJustWidthDeltaEntryOverride {
    Fixed beforeGrowLimit;
    Fixed beforeShrinkLimit;
    Fixed afterGrowLimit;
    Fixed afterShrinkLimit;
    JustificationFlags growFlags;
    JustificationFlags shrinkFlags;
};
#pragma pack(pop)
typedef struct ATSJustWidthDeltaEntryOverride ATSJustWidthDeltaEntryOverride;
typedef ATSJustWidthDeltaEntryOverride ATSJustPriorityWidthDeltaOverrides[4];

#ifdef __cplusplus
}
#endif
