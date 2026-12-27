#import <QuartzCore/QuartzCore.h>

// Names the system's library exports and no header of the SDK declares. SwiftUICore, which UIKit loads, is
// bound to them, so a program needs them here to start.
// QUIRK: the strings were read from the exported symbols of the system's library on macOS and Mac Catalyst
// 27.0; privateNames in Tests/ConstantTests.swift has them all, and is run against it too.

// Kinds of filter.
NSString * const kCAFilterAlphaThreshold = @"alphaThreshold";
NSString * const kCAFilterAverageColor = @"averageColor";
NSString * const kCAFilterBox = @"box";
NSString * const kCAFilterColorBrightness = @"colorBrightness";
NSString * const kCAFilterColorContrast = @"colorContrast";
NSString * const kCAFilterColorHueRotate = @"colorHueRotate";
NSString * const kCAFilterColorInvert = @"colorInvert";
NSString * const kCAFilterColorMatrix = @"colorMatrix";
NSString * const kCAFilterColorMonochrome = @"colorMonochrome";
NSString * const kCAFilterColorSaturate = @"colorSaturate";
NSString * const kCAFilterCurves = @"curves";
NSString * const kCAFilterGaussianBlur = @"gaussianBlur";
NSString * const kCAFilterLuminanceCurveMap = @"luminanceCurveMap";
NSString * const kCAFilterLuminanceToAlpha = @"luminanceToAlpha";
NSString * const kCAFilterMultiplyColor = @"multiplyColor";
NSString * const kCAFilterVariableBlur = @"variableBlur";
NSString * const kCAFilterVibrantColorMatrix = @"vibrantColorMatrix";

// Filters that say how a layer is put on what is behind it.
NSString * const kCAFilterClear = @"clear";
NSString * const kCAFilterColorBlendMode = @"colorBlendMode";
NSString * const kCAFilterColorBurnBlendMode = @"colorBurnBlendMode";
NSString * const kCAFilterColorDodgeBlendMode = @"colorDodgeBlendMode";
NSString * const kCAFilterCopy = @"copy";
NSString * const kCAFilterDarkenBlendMode = @"darkenBlendMode";
NSString * const kCAFilterDarkenSourceOver = @"darkenSourceOver";
NSString * const kCAFilterDestAtop = @"destAtop";
NSString * const kCAFilterDestIn = @"destIn";
NSString * const kCAFilterDestOut = @"destOut";
NSString * const kCAFilterDestOver = @"destOver";
NSString * const kCAFilterDifferenceBlendMode = @"differenceBlendMode";
NSString * const kCAFilterDivideBlendMode = @"divideBlendMode";
NSString * const kCAFilterExclusionBlendMode = @"exclusionBlendMode";
NSString * const kCAFilterHardLightBlendMode = @"hardLightBlendMode";
NSString * const kCAFilterHueBlendMode = @"hueBlendMode";
NSString * const kCAFilterLightenBlendMode = @"lightenBlendMode";
NSString * const kCAFilterLightenSourceOver = @"lightenSourceOver";
NSString * const kCAFilterLinearBurnBlendMode = @"linearBurnBlendMode";
NSString * const kCAFilterLinearDodgeBlendMode = @"linearDodgeBlendMode";
NSString * const kCAFilterLinearLightBlendMode = @"linearLightBlendMode";
NSString * const kCAFilterLuminosityBlendMode = @"luminosityBlendMode";
NSString * const kCAFilterMaximum = @"maximum";
NSString * const kCAFilterMultiplyBlendMode = @"multiplyBlendMode";
NSString * const kCAFilterOverlayBlendMode = @"overlayBlendMode";
NSString * const kCAFilterPinLightBlendMode = @"pinLightBlendMode";
NSString * const kCAFilterPlusD = @"plusD";
NSString * const kCAFilterPlusL = @"plusL";
NSString * const kCAFilterSaturationBlendMode = @"saturationBlendMode";
NSString * const kCAFilterScreenBlendMode = @"screenBlendMode";
NSString * const kCAFilterSoftLightBlendMode = @"softLightBlendMode";
NSString * const kCAFilterSourceAtop = @"sourceAtop";
NSString * const kCAFilterSourceIn = @"sourceIn";
NSString * const kCAFilterSourceOut = @"sourceOut";
NSString * const kCAFilterSubtractBlendMode = @"subtractBlendMode";
NSString * const kCAFilterXor = @"xor";

// The keys of filters' inputs.
NSString * const kCAFilterInputAlphaValues = @"inputAlphaValues";
NSString * const kCAFilterInputAmount = @"inputAmount";
NSString * const kCAFilterInputAngle = @"inputAngle";
NSString * const kCAFilterInputBias = @"inputBias";
NSString * const kCAFilterInputBlueValues = @"inputBlueValues";
NSString * const kCAFilterInputColor = @"inputColor";
NSString * const kCAFilterInputColorMatrix = @"inputColorMatrix";
NSString * const kCAFilterInputDither = @"inputDither";
NSString * const kCAFilterInputGreenValues = @"inputGreenValues";
NSString * const kCAFilterInputHardEdges = @"inputHardEdges";
NSString * const kCAFilterInputNormalizeEdges = @"inputNormalizeEdges";
NSString * const kCAFilterInputPremultipliedValues = @"inputPremultipliedValues";
NSString * const kCAFilterInputRadius = @"inputRadius";
NSString * const kCAFilterInputRedValues = @"inputRedValues";
NSString * const kCAFilterInputValues = @"inputValues";

// Formats, scaling and channels of a layer's contents.
NSString * const kCAContentsFormatA8 = @"A8";
NSString * const kCAContentsScalingRepeat = @"repeat";
NSString * const kCAContentsScalingStretch = @"stretch";
NSString * const kCALayerContentsSwizzleAAAA = @"AAAA";
NSString * const kCALayerContentsSwizzleRGBA = @"RGBA";

/// The layer that a layer is in, or nil.
extern CALayer *CALayerGetSuperlayer(CALayer *layer);
CALayer *CALayerGetSuperlayer(CALayer *layer) {
    return layer.superlayer;
}
