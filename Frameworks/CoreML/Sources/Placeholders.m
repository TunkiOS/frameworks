// Placeholder bodies for what CoreML declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreML/CoreML.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreML: %s is not implemented\n", name);
    abort();
}

NSArray<id<MLComputeDeviceProtocol>> * _Nonnull MLAllComputeDevices(void) { Stop(__func__); }

@implementation MLArrayBatchProvider
- (NSArray<id<MLFeatureProvider>> *)array { Stop(__func__); }
- (nonnull instancetype)initWithFeatureProviderArray:(nonnull NSArray<id<MLFeatureProvider>> *)array { Stop(__func__); }
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,NSArray *> *)dictionary error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSInteger)count { Stop(__func__); }
- (nonnull id<MLFeatureProvider>)featuresAtIndex:(NSInteger)index { Stop(__func__); }
@end

@implementation MLCPUComputeDevice
@end

@implementation MLComputePlan
+ (void)loadContentsOfURL:(nonnull NSURL *)url configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLComputePlan * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
+ (void)loadModelAsset:(nonnull MLModelAsset *)asset configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLComputePlan * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (nullable MLComputePlanCost *)estimatedCostOfMLProgramOperation:(nonnull MLModelStructureProgramOperation *)operation { Stop(__func__); }
- (nullable MLComputePlanDeviceUsage *)computeDeviceUsageForNeuralNetworkLayer:(nonnull MLModelStructureNeuralNetworkLayer *)layer { Stop(__func__); }
- (nullable MLComputePlanDeviceUsage *)computeDeviceUsageForMLProgramOperation:(nonnull MLModelStructureProgramOperation *)operation { Stop(__func__); }
- (MLModelStructure *)modelStructure { Stop(__func__); }
@end

@implementation MLComputePlanCost
- (double)weight { Stop(__func__); }
@end

@implementation MLComputePlanDeviceUsage
- (NSArray<id<MLComputeDeviceProtocol>> *)supportedComputeDevices { Stop(__func__); }
- (id<MLComputeDeviceProtocol>)preferredComputeDevice { Stop(__func__); }
@end

@implementation MLDictionaryConstraint
- (MLFeatureType)keyType { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLDictionaryFeatureProvider
- (NSDictionary<NSString *,MLFeatureValue *> *)dictionary { Stop(__func__); }
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable MLFeatureValue *)objectForKeyedSubscript:(nonnull NSString *)featureName { Stop(__func__); }
- (NSSet<NSString *> *)featureNames { Stop(__func__); }
- (nullable MLFeatureValue *)featureValueForName:(nonnull NSString *)featureName { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLFeatureDescription
- (NSString *)name { Stop(__func__); }
- (MLFeatureType)type { Stop(__func__); }
- (BOOL)isOptional { Stop(__func__); }
- (BOOL)isAllowedValue:(nonnull MLFeatureValue *)value { Stop(__func__); }
- (MLMultiArrayConstraint *)multiArrayConstraint { Stop(__func__); }
- (MLImageConstraint *)imageConstraint { Stop(__func__); }
- (MLDictionaryConstraint *)dictionaryConstraint { Stop(__func__); }
- (MLSequenceConstraint *)sequenceConstraint { Stop(__func__); }
- (MLStateConstraint *)stateConstraint { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLFeatureValue
- (MLFeatureType)type { Stop(__func__); }
- (BOOL)isUndefined { Stop(__func__); }
- (int64_t)int64Value { Stop(__func__); }
- (double)doubleValue { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (MLMultiArray *)multiArrayValue { Stop(__func__); }
- (NSDictionary<id,NSNumber *> *)dictionaryValue { Stop(__func__); }
- (CVPixelBufferRef)imageBufferValue { Stop(__func__); }
- (MLSequence *)sequenceValue { Stop(__func__); }
+ (nonnull instancetype)featureValueWithInt64:(int64_t)value { Stop(__func__); }
+ (nonnull instancetype)featureValueWithDouble:(double)value { Stop(__func__); }
+ (nonnull instancetype)featureValueWithString:(nonnull NSString *)value { Stop(__func__); }
+ (nonnull instancetype)featureValueWithMultiArray:(nonnull MLMultiArray *)value { Stop(__func__); }
+ (nonnull instancetype)featureValueWithPixelBuffer:(nonnull CVPixelBufferRef)value { Stop(__func__); }
+ (nonnull instancetype)featureValueWithSequence:(nonnull MLSequence *)sequence { Stop(__func__); }
+ (nonnull instancetype)undefinedFeatureValueWithType:(MLFeatureType)type { Stop(__func__); }
+ (nullable instancetype)featureValueWithDictionary:(nonnull NSDictionary<id,NSNumber *> *)value error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)isEqualToFeatureValue:(nonnull MLFeatureValue *)value { Stop(__func__); }
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url orientation:(CGImagePropertyOrientation)orientation pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithImageAtURL:(nonnull NSURL *)url orientation:(CGImagePropertyOrientation)orientation constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation pixelsWide:(NSInteger)pixelsWide pixelsHigh:(NSInteger)pixelsHigh pixelFormatType:(OSType)pixelFormatType options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)featureValueWithCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation constraint:(nonnull MLImageConstraint *)constraint options:(nullable NSDictionary<MLFeatureValueImageOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLGPUComputeDevice
- (id<MTLDevice>)metalDevice { Stop(__func__); }
@end

@implementation MLImageConstraint
- (NSInteger)pixelsHigh { Stop(__func__); }
- (NSInteger)pixelsWide { Stop(__func__); }
- (OSType)pixelFormatType { Stop(__func__); }
- (MLImageSizeConstraint *)sizeConstraint { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLImageSize
- (NSInteger)pixelsWide { Stop(__func__); }
- (NSInteger)pixelsHigh { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLImageSizeConstraint
- (MLImageSizeConstraintType)type { Stop(__func__); }
- (NSRange)pixelsWideRange { Stop(__func__); }
- (NSRange)pixelsHighRange { Stop(__func__); }
- (NSArray<MLImageSize *> *)enumeratedImageSizes { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLKey
- (NSString *)name { Stop(__func__); }
- (NSString *)scope { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLMetricKey
+ (MLMetricKey *)lossValue { Stop(__func__); }
+ (MLMetricKey *)epochIndex { Stop(__func__); }
+ (MLMetricKey *)miniBatchIndex { Stop(__func__); }
@end

@implementation MLModel
- (MLModelDescription *)modelDescription { Stop(__func__); }
- (MLModelConfiguration *)configuration { Stop(__func__); }
+ (nullable instancetype)modelWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)modelWithContentsOfURL:(nonnull NSURL *)url configuration:(nonnull MLModelConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (void)loadContentsOfURL:(nonnull NSURL *)url configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLModel * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input completionHandler:(nonnull void (^)(id<MLFeatureProvider> _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)predictionFromFeatures:(nonnull id<MLFeatureProvider>)input options:(nonnull MLPredictionOptions *)options completionHandler:(nonnull void (^)(id<MLFeatureProvider> _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable id<MLBatchProvider>)predictionsFromBatch:(nonnull id<MLBatchProvider>)inputBatch error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MLBatchProvider>)predictionsFromBatch:(nonnull id<MLBatchProvider>)inputBatch options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id)parameterValueForKey:(nonnull MLParameterKey *)key error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (void)loadModelAsset:(nonnull MLModelAsset *)asset configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLModel * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
+ (NSArray<id<MLComputeDeviceProtocol>> *)availableComputeDevices { Stop(__func__); }
+ (nullable NSURL *)compileModelAtURL:(nonnull NSURL *)modelURL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (void)compileModelAtURL:(nonnull NSURL *)modelURL completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (nonnull MLState *)newState { Stop(__func__); }
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)inputFeatures usingState:(nonnull MLState *)state error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MLFeatureProvider>)predictionFromFeatures:(nonnull id<MLFeatureProvider>)inputFeatures usingState:(nonnull MLState *)state options:(nonnull MLPredictionOptions *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)predictionFromFeatures:(nonnull id<MLFeatureProvider>)inputFeatures usingState:(nonnull MLState *)state options:(nonnull MLPredictionOptions *)options completionHandler:(nonnull void (^)(id<MLFeatureProvider> _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation MLModelAsset
+ (nullable instancetype)modelAssetWithSpecificationData:(nonnull NSData *)specificationData error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)modelAssetWithSpecificationData:(nonnull NSData *)specificationData blobMapping:(nonnull NSDictionary<NSURL *,NSData *> *)blobMapping error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)modelAssetWithURL:(nonnull NSURL *)compiledModelURL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)modelDescriptionWithCompletionHandler:(nonnull void (^)(MLModelDescription * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)modelDescriptionOfFunctionNamed:(nonnull NSString *)functionName completionHandler:(nonnull void (^)(MLModelDescription * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)functionNamesWithCompletionHandler:(nonnull void (^)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation MLModelConfiguration
- (NSString *)modelDisplayName { Stop(__func__); }
- (void)setModelDisplayName:(NSString *)value { Stop(__func__); }
- (MLComputeUnits)computeUnits { Stop(__func__); }
- (void)setComputeUnits:(MLComputeUnits)value { Stop(__func__); }
- (MLOptimizationHints *)optimizationHints { Stop(__func__); }
- (void)setOptimizationHints:(MLOptimizationHints *)value { Stop(__func__); }
- (BOOL)allowLowPrecisionAccumulationOnGPU { Stop(__func__); }
- (void)setAllowLowPrecisionAccumulationOnGPU:(BOOL)value { Stop(__func__); }
- (id<MTLDevice>)preferredMetalDevice { Stop(__func__); }
- (void)setPreferredMetalDevice:(id<MTLDevice>)value { Stop(__func__); }
- (NSDictionary<MLParameterKey *,id> *)parameters { Stop(__func__); }
- (void)setParameters:(NSDictionary<MLParameterKey *,id> *)value { Stop(__func__); }
- (NSString *)functionName { Stop(__func__); }
- (void)setFunctionName:(NSString *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLModelDescription
- (NSDictionary<NSString *,MLFeatureDescription *> *)inputDescriptionsByName { Stop(__func__); }
- (NSDictionary<NSString *,MLFeatureDescription *> *)outputDescriptionsByName { Stop(__func__); }
- (NSDictionary<NSString *,MLFeatureDescription *> *)stateDescriptionsByName { Stop(__func__); }
- (NSString *)predictedFeatureName { Stop(__func__); }
- (NSString *)predictedProbabilitiesName { Stop(__func__); }
- (NSDictionary<MLModelMetadataKey,id> *)metadata { Stop(__func__); }
- (NSArray<id> *)classLabels { Stop(__func__); }
- (BOOL)isUpdatable { Stop(__func__); }
- (NSDictionary<NSString *,MLFeatureDescription *> *)trainingInputDescriptionsByName { Stop(__func__); }
- (NSDictionary<MLParameterKey *,MLParameterDescription *> *)parameterDescriptionsByKey { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLModelStructure
+ (void)loadContentsOfURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(MLModelStructure * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
+ (void)loadModelAsset:(nonnull MLModelAsset *)asset completionHandler:(nonnull void (^)(MLModelStructure * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (MLModelStructureNeuralNetwork *)neuralNetwork { Stop(__func__); }
- (MLModelStructureProgram *)program { Stop(__func__); }
- (MLModelStructurePipeline *)pipeline { Stop(__func__); }
@end

@implementation MLModelStructureNeuralNetwork
- (NSArray<MLModelStructureNeuralNetworkLayer *> *)layers { Stop(__func__); }
@end

@implementation MLModelStructureNeuralNetworkLayer
- (NSString *)name { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (NSArray<NSString *> *)inputNames { Stop(__func__); }
- (NSArray<NSString *> *)outputNames { Stop(__func__); }
@end

@implementation MLModelStructurePipeline
- (NSArray<NSString *> *)subModelNames { Stop(__func__); }
- (NSArray<MLModelStructure *> *)subModels { Stop(__func__); }
@end

@implementation MLModelStructureProgram
- (NSDictionary<NSString *,MLModelStructureProgramFunction *> *)functions { Stop(__func__); }
@end

@implementation MLModelStructureProgramArgument
- (NSArray<MLModelStructureProgramBinding *> *)bindings { Stop(__func__); }
@end

@implementation MLModelStructureProgramBinding
- (NSString *)name { Stop(__func__); }
- (MLModelStructureProgramValue *)value { Stop(__func__); }
@end

@implementation MLModelStructureProgramBlock
- (NSArray<MLModelStructureProgramNamedValueType *> *)inputs { Stop(__func__); }
- (NSArray<NSString *> *)outputNames { Stop(__func__); }
- (NSArray<MLModelStructureProgramOperation *> *)operations { Stop(__func__); }
@end

@implementation MLModelStructureProgramFunction
- (NSArray<MLModelStructureProgramNamedValueType *> *)inputs { Stop(__func__); }
- (MLModelStructureProgramBlock *)block { Stop(__func__); }
@end

@implementation MLModelStructureProgramNamedValueType
- (NSString *)name { Stop(__func__); }
- (MLModelStructureProgramValueType *)type { Stop(__func__); }
@end

@implementation MLModelStructureProgramOperation
- (NSString *)operatorName { Stop(__func__); }
- (NSDictionary<NSString *,MLModelStructureProgramArgument *> *)inputs { Stop(__func__); }
- (NSArray<MLModelStructureProgramNamedValueType *> *)outputs { Stop(__func__); }
- (NSArray<MLModelStructureProgramBlock *> *)blocks { Stop(__func__); }
@end

@implementation MLModelStructureProgramValue
@end

@implementation MLModelStructureProgramValueType
@end

@implementation MLMultiArray
- (void *)dataPointer { Stop(__func__); }
- (MLMultiArrayDataType)dataType { Stop(__func__); }
- (NSArray<NSNumber *> *)shape { Stop(__func__); }
- (NSArray<NSNumber *> *)strides { Stop(__func__); }
- (NSInteger)count { Stop(__func__); }
- (CVPixelBufferRef)pixelBuffer { Stop(__func__); }
- (nullable instancetype)initWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)initWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType strides:(nonnull NSArray<NSNumber *> *)strides { Stop(__func__); }
- (nullable instancetype)initWithDataPointer:(nonnull void *)dataPointer shape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType strides:(nonnull NSArray<NSNumber *> *)strides deallocator:(void (^ _Nullable)(void * _Nonnull))deallocator error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)initWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer shape:(nonnull NSArray<NSNumber *> *)shape { Stop(__func__); }
- (void)getBytesWithHandler:(nonnull void (^)(const void * _Nonnull, NSInteger))handler { Stop(__func__); }
- (void)getMutableBytesWithHandler:(nonnull void (^)(void * _Nonnull, NSInteger, NSArray<NSNumber *> * _Nonnull))handler { Stop(__func__); }
+ (nonnull instancetype)multiArrayByConcatenatingMultiArrays:(nonnull NSArray<MLMultiArray *> *)multiArrays alongAxis:(NSInteger)axis dataType:(MLMultiArrayDataType)dataType { Stop(__func__); }
- (nonnull NSNumber *)objectAtIndexedSubscript:(NSInteger)idx { Stop(__func__); }
- (nonnull NSNumber *)objectForKeyedSubscript:(nonnull NSArray<NSNumber *> *)key { Stop(__func__); }
- (void)setObject:(nonnull NSNumber *)obj atIndexedSubscript:(NSInteger)idx { Stop(__func__); }
- (void)setObject:(nonnull NSNumber *)obj forKeyedSubscript:(nonnull NSArray<NSNumber *> *)key { Stop(__func__); }
- (void)transferToMultiArray:(nonnull MLMultiArray *)destinationMultiArray { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLMultiArrayConstraint
- (NSArray<NSNumber *> *)shape { Stop(__func__); }
- (MLMultiArrayDataType)dataType { Stop(__func__); }
- (MLMultiArrayShapeConstraint *)shapeConstraint { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLMultiArrayShapeConstraint
- (MLMultiArrayShapeConstraintType)type { Stop(__func__); }
- (NSArray<NSValue *> *)sizeRangeForDimension { Stop(__func__); }
- (NSArray<NSArray<NSNumber *> *> *)enumeratedShapes { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLNeuralEngineComputeDevice
- (NSInteger)totalCoreCount { Stop(__func__); }
@end

@implementation MLNumericConstraint
- (NSNumber *)minNumber { Stop(__func__); }
- (NSNumber *)maxNumber { Stop(__func__); }
- (NSSet<NSNumber *> *)enumeratedNumbers { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLOptimizationHints
- (MLReshapeFrequencyHint)reshapeFrequency { Stop(__func__); }
- (void)setReshapeFrequency:(MLReshapeFrequencyHint)value { Stop(__func__); }
- (MLSpecializationStrategy)specializationStrategy { Stop(__func__); }
- (void)setSpecializationStrategy:(MLSpecializationStrategy)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLParameterDescription
- (MLParameterKey *)key { Stop(__func__); }
- (id)defaultValue { Stop(__func__); }
- (MLNumericConstraint *)numericConstraint { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLParameterKey
+ (MLParameterKey *)learningRate { Stop(__func__); }
+ (MLParameterKey *)momentum { Stop(__func__); }
+ (MLParameterKey *)miniBatchSize { Stop(__func__); }
+ (MLParameterKey *)beta1 { Stop(__func__); }
+ (MLParameterKey *)beta2 { Stop(__func__); }
+ (MLParameterKey *)eps { Stop(__func__); }
+ (MLParameterKey *)epochs { Stop(__func__); }
+ (MLParameterKey *)shuffle { Stop(__func__); }
+ (MLParameterKey *)seed { Stop(__func__); }
+ (MLParameterKey *)numberOfNeighbors { Stop(__func__); }
+ (MLParameterKey *)linkedModelFileName { Stop(__func__); }
+ (MLParameterKey *)linkedModelSearchPath { Stop(__func__); }
+ (MLParameterKey *)weights { Stop(__func__); }
+ (MLParameterKey *)biases { Stop(__func__); }
- (nonnull MLParameterKey *)scopedTo:(nonnull NSString *)scope { Stop(__func__); }
@end

@implementation MLPredictionOptions
- (BOOL)usesCPUOnly { Stop(__func__); }
- (void)setUsesCPUOnly:(BOOL)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)outputBackings { Stop(__func__); }
- (void)setOutputBackings:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
@end

@implementation MLSequence
- (MLFeatureType)type { Stop(__func__); }
+ (nonnull instancetype)emptySequenceWithType:(MLFeatureType)type { Stop(__func__); }
+ (nonnull instancetype)sequenceWithStringArray:(nonnull NSArray<NSString *> *)stringValues { Stop(__func__); }
- (NSArray<NSString *> *)stringValues { Stop(__func__); }
+ (nonnull instancetype)sequenceWithInt64Array:(nonnull NSArray<NSNumber *> *)int64Values { Stop(__func__); }
- (NSArray<NSNumber *> *)int64Values { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLSequenceConstraint
- (MLFeatureDescription *)valueDescription { Stop(__func__); }
- (NSRange)countRange { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLState
- (void)getMultiArrayForStateNamed:(nonnull NSString *)stateName handler:(nonnull void (^)(MLMultiArray * _Nonnull))handler { Stop(__func__); }
@end

@implementation MLStateConstraint
- (NSArray<NSNumber *> *)bufferShape { Stop(__func__); }
- (MLMultiArrayDataType)dataType { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MLTask
- (NSString *)taskIdentifier { Stop(__func__); }
- (MLTaskState)state { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (void)resume { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation MLUpdateContext
- (MLUpdateTask *)task { Stop(__func__); }
- (MLModel<MLWritable> *)model { Stop(__func__); }
- (MLUpdateProgressEvent)event { Stop(__func__); }
- (NSDictionary<MLMetricKey *,id> *)metrics { Stop(__func__); }
- (NSDictionary<MLParameterKey *,id> *)parameters { Stop(__func__); }
@end

@implementation MLUpdateProgressHandlers
- (nonnull instancetype)initForEvents:(MLUpdateProgressEvent)interestedEvents progressHandler:(nullable void (^)(MLUpdateContext * _Nonnull))progressHandler completionHandler:(nonnull void (^)(MLUpdateContext * _Nonnull))completionHandler { Stop(__func__); }
@end

@implementation MLUpdateTask
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData configuration:(nullable MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLUpdateContext * _Nonnull))completionHandler error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData completionHandler:(nonnull void (^)(MLUpdateContext * _Nonnull))completionHandler error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData configuration:(nullable MLModelConfiguration *)configuration progressHandlers:(nonnull MLUpdateProgressHandlers *)progressHandlers error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData progressHandlers:(nonnull MLUpdateProgressHandlers *)progressHandlers error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)resumeWithParameters:(nonnull NSDictionary<MLParameterKey *,id> *)updateParameters { Stop(__func__); }
@end
