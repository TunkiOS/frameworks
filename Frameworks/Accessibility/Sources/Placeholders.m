// Placeholder bodies for what Accessibility declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Accessibility/Accessibility.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Accessibility: %s is not implemented\n", name);
    abort();
}

BOOL AXAnimatedImagesEnabled(void) { Stop(__func__); }
BOOL AXApplicationAccessibilityEnabled(void) { Stop(__func__); }
BOOL AXAssistiveAccessEnabled(void) { Stop(__func__); }
NSString * _Nonnull AXNameFromColor(CGColorRef _Nonnull color) { Stop(__func__); }
void AXOpenSettingsFeature(AXSettingsFeature feature, void (^ _Nullable completionHandler)(NSError * _Nullable)) { Stop(__func__); }
Boolean AXOpenSettingsFeatureIsSupported(AXSettingsFeature feature) { Stop(__func__); }
BOOL AXPrefersActionSliderAlternative(void) { Stop(__func__); }
BOOL AXPrefersHorizontalTextLayout(void) { Stop(__func__); }
BOOL AXPrefersNonBlinkingTextInsertionIndicator(void) { Stop(__func__); }
BOOL AXReduceHighlightingEffectsEnabled(void) { Stop(__func__); }
BOOL AXShowBordersEnabled(void) { Stop(__func__); }

@implementation AXBrailleMap
- (CGSize)dimensions { Stop(__func__); }
- (void)setHeight:(float)status atPoint:(CGPoint)point { Stop(__func__); }
- (float)heightAtPoint:(CGPoint)point { Stop(__func__); }
- (void)presentImage:(nonnull CGImageRef)image { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AXBrailleTable
- (NSString *)identifier { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)providerIdentifier { Stop(__func__); }
- (NSString *)localizedProviderName { Stop(__func__); }
- (NSString *)language { Stop(__func__); }
- (NSSet<NSLocale *> *)locales { Stop(__func__); }
- (BOOL)isEightDot { Stop(__func__); }
+ (nonnull NSSet<NSLocale *> *)supportedLocales { Stop(__func__); }
+ (nullable AXBrailleTable *)defaultTableForLocale:(nonnull NSLocale *)locale { Stop(__func__); }
+ (nonnull NSSet<AXBrailleTable *> *)tablesForLocale:(nonnull NSLocale *)locale { Stop(__func__); }
+ (nonnull NSSet<AXBrailleTable *> *)languageAgnosticTables { Stop(__func__); }
- (nullable instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation AXBrailleTranslationResult
- (NSString *)resultString { Stop(__func__); }
- (NSArray<NSNumber *> *)locationMap { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation AXBrailleTranslator
- (nonnull instancetype)initWithBrailleTable:(nonnull AXBrailleTable *)brailleTable { Stop(__func__); }
- (nonnull AXBrailleTranslationResult *)translatePrintText:(nonnull NSString *)printText { Stop(__func__); }
- (nonnull AXBrailleTranslationResult *)backTranslateBraille:(nonnull NSString *)braille { Stop(__func__); }
@end

@implementation AXCategoricalDataAxisDescriptor
- (NSArray<NSString *> *)categoryOrder { Stop(__func__); }
- (void)setCategoryOrder:(NSArray<NSString *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title categoryOrder:(nonnull NSArray<NSString *> *)categoryOrder { Stop(__func__); }
- (nonnull instancetype)initWithAttributedTitle:(nonnull NSAttributedString *)attributedTitle categoryOrder:(nonnull NSArray<NSString *> *)categoryOrder { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedTitle { Stop(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { Stop(__func__); }
@end

@implementation AXChartDescriptor
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedTitle { Stop(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { Stop(__func__); }
- (NSString *)summary { Stop(__func__); }
- (void)setSummary:(NSString *)value { Stop(__func__); }
- (AXChartDescriptorContentDirection)contentDirection { Stop(__func__); }
- (void)setContentDirection:(AXChartDescriptorContentDirection)value { Stop(__func__); }
- (CGRect)contentFrame { Stop(__func__); }
- (void)setContentFrame:(CGRect)value { Stop(__func__); }
- (NSArray<AXDataSeriesDescriptor *> *)series { Stop(__func__); }
- (void)setSeries:(NSArray<AXDataSeriesDescriptor *> *)value { Stop(__func__); }
- (id<AXDataAxisDescriptor>)xAxis { Stop(__func__); }
- (void)setXAxis:(id<AXDataAxisDescriptor>)value { Stop(__func__); }
- (AXNumericDataAxisDescriptor *)yAxis { Stop(__func__); }
- (void)setYAxis:(AXNumericDataAxisDescriptor *)value { Stop(__func__); }
- (NSArray<id<AXDataAxisDescriptor>> *)additionalAxes { Stop(__func__); }
- (void)setAdditionalAxes:(NSArray<id<AXDataAxisDescriptor>> *)value { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nullable NSString *)title summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series { Stop(__func__); }
- (nonnull instancetype)initWithAttributedTitle:(nullable NSAttributedString *)attributedTitle summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nonnull AXNumericDataAxisDescriptor *)yAxis series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nullable NSString *)title summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis additionalAxes:(nullable NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series { Stop(__func__); }
- (nonnull instancetype)initWithAttributedTitle:(nullable NSAttributedString *)attributedTitle summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis additionalAxes:(nullable NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AXCustomContent
+ (nonnull instancetype)customContentWithLabel:(nonnull NSString *)label value:(nonnull NSString *)value { Stop(__func__); }
+ (nonnull instancetype)customContentWithAttributedLabel:(nonnull NSAttributedString *)label attributedValue:(nonnull NSAttributedString *)value { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (NSAttributedString *)attributedLabel { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedValue { Stop(__func__); }
- (AXCustomContentImportance)importance { Stop(__func__); }
- (void)setImportance:(AXCustomContentImportance)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AXDataPoint
- (AXDataPointValue *)xValue { Stop(__func__); }
- (void)setXValue:(AXDataPointValue *)value { Stop(__func__); }
- (AXDataPointValue *)yValue { Stop(__func__); }
- (void)setYValue:(AXDataPointValue *)value { Stop(__func__); }
- (NSArray<AXDataPointValue *> *)additionalValues { Stop(__func__); }
- (void)setAdditionalValues:(NSArray<AXDataPointValue *> *)value { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedLabel { Stop(__func__); }
- (void)setAttributedLabel:(NSAttributedString *)value { Stop(__func__); }
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue { Stop(__func__); }
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue additionalValues:(nullable NSArray<AXDataPointValue *> *)additionalValues { Stop(__func__); }
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue additionalValues:(nullable NSArray<AXDataPointValue *> *)additionalValues label:(nullable NSString *)label { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AXDataPointValue
- (double)number { Stop(__func__); }
- (void)setNumber:(double)value { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (void)setCategory:(NSString *)value { Stop(__func__); }
+ (nonnull instancetype)valueWithNumber:(double)number { Stop(__func__); }
+ (nonnull instancetype)valueWithCategory:(nonnull NSString *)category { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AXDataSeriesDescriptor
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedName { Stop(__func__); }
- (void)setAttributedName:(NSAttributedString *)value { Stop(__func__); }
- (BOOL)isContinuous { Stop(__func__); }
- (void)setIsContinuous:(BOOL)value { Stop(__func__); }
- (NSArray<AXDataPoint *> *)dataPoints { Stop(__func__); }
- (void)setDataPoints:(NSArray<AXDataPoint *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name isContinuous:(BOOL)isContinuous dataPoints:(nonnull NSArray<AXDataPoint *> *)dataPoints { Stop(__func__); }
- (nonnull instancetype)initWithAttributedName:(nonnull NSAttributedString *)attributedName isContinuous:(BOOL)isContinuous dataPoints:(nonnull NSArray<AXDataPoint *> *)dataPoints { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AXLiveAudioGraph
+ (void)start { Stop(__func__); }
+ (void)updateValue:(double)value { Stop(__func__); }
+ (void)stop { Stop(__func__); }
@end

@implementation AXMathExpression
@end

@implementation AXMathExpressionFenced
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions openString:(nonnull NSString *)openString closeString:(nonnull NSString *)closeString { Stop(__func__); }
- (NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
- (NSString *)openString { Stop(__func__); }
- (NSString *)closeString { Stop(__func__); }
@end

@implementation AXMathExpressionFraction
- (nonnull instancetype)initWithNumeratorExpression:(nonnull AXMathExpression *)numeratorExpression denimonatorExpression:(nonnull AXMathExpression *)denimonatorExpression { Stop(__func__); }
- (AXMathExpression *)numeratorExpression { Stop(__func__); }
- (AXMathExpression *)denimonatorExpression { Stop(__func__); }
@end

@implementation AXMathExpressionIdentifier
- (nonnull instancetype)initWithContent:(nonnull NSString *)content { Stop(__func__); }
- (NSString *)content { Stop(__func__); }
@end

@implementation AXMathExpressionMultiscript
- (nonnull instancetype)initWithBaseExpression:(nonnull AXMathExpression *)baseExpression prescriptExpressions:(nonnull NSArray<AXMathExpressionSubSuperscript *> *)prescriptExpressions postscriptExpressions:(nonnull NSArray<AXMathExpressionSubSuperscript *> *)postscriptExpressions { Stop(__func__); }
- (AXMathExpression *)baseExpression { Stop(__func__); }
- (NSArray<AXMathExpressionSubSuperscript *> *)prescriptExpressions { Stop(__func__); }
- (NSArray<AXMathExpressionSubSuperscript *> *)postscriptExpressions { Stop(__func__); }
@end

@implementation AXMathExpressionNumber
- (nonnull instancetype)initWithContent:(nonnull NSString *)content { Stop(__func__); }
- (NSString *)content { Stop(__func__); }
@end

@implementation AXMathExpressionOperator
- (nonnull instancetype)initWithContent:(nonnull NSString *)content { Stop(__func__); }
- (NSString *)content { Stop(__func__); }
@end

@implementation AXMathExpressionRoot
- (nonnull instancetype)initWithRadicandExpressions:(nonnull NSArray<AXMathExpression *> *)radicandExpressions rootIndexExpression:(nonnull AXMathExpression *)rootIndexExpression { Stop(__func__); }
- (NSArray<AXMathExpression *> *)radicandExpressions { Stop(__func__); }
- (AXMathExpression *)rootIndexExpression { Stop(__func__); }
@end

@implementation AXMathExpressionRow
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
- (NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
@end

@implementation AXMathExpressionSubSuperscript
- (nonnull instancetype)initWithBaseExpression:(nonnull NSArray<AXMathExpression *> *)baseExpression subscriptExpressions:(nonnull NSArray<AXMathExpression *> *)subscriptExpressions superscriptExpressions:(nonnull NSArray<AXMathExpression *> *)superscriptExpressions { Stop(__func__); }
- (AXMathExpression *)baseExpression { Stop(__func__); }
- (NSArray<AXMathExpression *> *)subscriptExpressions { Stop(__func__); }
- (NSArray<AXMathExpression *> *)superscriptExpressions { Stop(__func__); }
@end

@implementation AXMathExpressionTable
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
- (NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
@end

@implementation AXMathExpressionTableCell
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
- (NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
@end

@implementation AXMathExpressionTableRow
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
- (NSArray<AXMathExpression *> *)expressions { Stop(__func__); }
@end

@implementation AXMathExpressionText
- (nonnull instancetype)initWithContent:(nonnull NSString *)content { Stop(__func__); }
- (NSString *)content { Stop(__func__); }
@end

@implementation AXMathExpressionUnderOver
- (nonnull instancetype)initWithBaseExpression:(nonnull AXMathExpression *)baseExpression underExpression:(nonnull AXMathExpression *)underExpression overExpression:(nonnull AXMathExpression *)overExpression { Stop(__func__); }
- (AXMathExpression *)baseExpression { Stop(__func__); }
- (AXMathExpression *)underExpression { Stop(__func__); }
- (AXMathExpression *)overExpression { Stop(__func__); }
@end

@implementation AXNumericDataAxisDescriptor
- (AXNumericDataAxisDescriptorScale)scaleType { Stop(__func__); }
- (void)setScaleType:(AXNumericDataAxisDescriptorScale)value { Stop(__func__); }
- (double)lowerBound { Stop(__func__); }
- (void)setLowerBound:(double)value { Stop(__func__); }
- (double)upperBound { Stop(__func__); }
- (void)setUpperBound:(double)value { Stop(__func__); }
- (NSString * _Nonnull (^)(double))valueDescriptionProvider { Stop(__func__); }
- (void)setValueDescriptionProvider:(NSString * _Nonnull (^)(double))value { Stop(__func__); }
- (NSArray<NSNumber *> *)gridlinePositions { Stop(__func__); }
- (void)setGridlinePositions:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title lowerBound:(double)lowerbound upperBound:(double)upperBound gridlinePositions:(nullable NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(nonnull NSString * _Nonnull (^)(double))valueDescriptionProvider { Stop(__func__); }
- (nonnull instancetype)initWithAttributedTitle:(nonnull NSAttributedString *)attributedTitle lowerBound:(double)lowerbound upperBound:(double)upperBound gridlinePositions:(nullable NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(nonnull NSString * _Nonnull (^)(double))valueDescriptionProvider { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedTitle { Stop(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { Stop(__func__); }
@end

@implementation AXRequest
+ (AXRequest *)currentRequest { Stop(__func__); }
- (AXTechnology)technology { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
