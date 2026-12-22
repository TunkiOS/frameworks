// Placeholder bodies for what HealthKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <HealthKit/HealthKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "HealthKit: %s is not implemented\n", name);
    abort();
}

NSNumber * _Nullable HKAppleSleepingBreathingDisturbancesClassificationForQuantity(HKQuantity * _Nonnull value) { Stop(__func__); }
HKQuantity * _Nonnull HKAppleSleepingBreathingDisturbancesMinimumQuantityForClassification(HKAppleSleepingBreathingDisturbancesClassification classification) { Stop(__func__); }
BOOL HKAppleWalkingSteadinessClassificationForQuantity(HKQuantity * _Nonnull value, HKAppleWalkingSteadinessClassification * _Nonnull classificationOut, NSError * _Nullable * _Nullable errorOut) { Stop(__func__); }
HKQuantity * _Nonnull HKAppleWalkingSteadinessMaximumQuantityForClassification(HKAppleWalkingSteadinessClassification classification) { Stop(__func__); }
HKQuantity * _Nonnull HKAppleWalkingSteadinessMinimumQuantityForClassification(HKAppleWalkingSteadinessClassification classification) { Stop(__func__); }
NSSet<NSNumber *> * _Nonnull HKCategoryValueSleepAnalysisAsleepValues(void) { Stop(__func__); }
NSNumber * _Nullable HKStateOfMindValenceClassificationForValence(double valence) { Stop(__func__); }

@implementation HKActivityMoveModeObject
- (HKActivityMoveMode)activityMoveMode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKActivitySummary
- (nonnull NSDateComponents *)dateComponentsForCalendar:(nonnull NSCalendar *)calendar { Stop(__func__); }
- (HKActivityMoveMode)activityMoveMode { Stop(__func__); }
- (void)setActivityMoveMode:(HKActivityMoveMode)value { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (void)setPaused:(BOOL)value { Stop(__func__); }
- (HKQuantity *)activeEnergyBurned { Stop(__func__); }
- (void)setActiveEnergyBurned:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)appleMoveTime { Stop(__func__); }
- (void)setAppleMoveTime:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)appleExerciseTime { Stop(__func__); }
- (void)setAppleExerciseTime:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)appleStandHours { Stop(__func__); }
- (void)setAppleStandHours:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)activeEnergyBurnedGoal { Stop(__func__); }
- (void)setActiveEnergyBurnedGoal:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)appleMoveTimeGoal { Stop(__func__); }
- (void)setAppleMoveTimeGoal:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)appleExerciseTimeGoal { Stop(__func__); }
- (void)setAppleExerciseTimeGoal:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)exerciseTimeGoal { Stop(__func__); }
- (void)setExerciseTimeGoal:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)appleStandHoursGoal { Stop(__func__); }
- (void)setAppleStandHoursGoal:(HKQuantity *)value { Stop(__func__); }
- (HKQuantity *)standHoursGoal { Stop(__func__); }
- (void)setStandHoursGoal:(HKQuantity *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKActivitySummaryQuery
- (void (^)(HKActivitySummaryQuery * _Nonnull __strong, NSArray<HKActivitySummary *> * _Nullable __strong, NSError * _Nullable))updateHandler { Stop(__func__); }
- (void)setUpdateHandler:(void (^)(HKActivitySummaryQuery * _Nonnull __strong, NSArray<HKActivitySummary *> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (nonnull instancetype)initWithPredicate:(nullable NSPredicate *)predicate resultsHandler:(nonnull void (^)(HKActivitySummaryQuery * _Nonnull __strong, NSArray<HKActivitySummary *> * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation HKActivitySummaryType
@end

@implementation HKAnchoredObjectQuery
- (void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))updateHandler { Stop(__func__); }
- (void)setUpdateHandler:(void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (nonnull instancetype)initWithType:(nonnull HKSampleType *)type predicate:(nullable NSPredicate *)predicate anchor:(nullable HKQueryAnchor *)anchor limit:(NSUInteger)limit resultsHandler:(nonnull void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (nonnull instancetype)initWithType:(nonnull HKSampleType *)type predicate:(nullable NSPredicate *)predicate anchor:(NSUInteger)anchor limit:(NSUInteger)limit completionHandler:(nonnull void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSUInteger, NSError * _Nullable))handler { Stop(__func__); }
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors anchor:(nullable HKQueryAnchor *)anchor limit:(NSInteger)limit resultsHandler:(nonnull void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation HKAttachment
- (NSUUID *)identifier { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (NSInteger)size { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKAttachmentStore
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore { Stop(__func__); }
- (void)addAttachmentToObject:(nonnull HKObject *)object name:(nonnull NSString *)name contentType:(nonnull UTType *)contentType URL:(nonnull NSURL *)URL metadata:(nullable NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(HKAttachment * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)removeAttachment:(nonnull HKAttachment *)attachment fromObject:(nonnull HKObject *)object completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)getAttachmentsForObject:(nonnull HKObject *)object completion:(nonnull void (^)(NSArray<HKAttachment *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (nonnull NSProgress *)getDataForAttachment:(nonnull HKAttachment *)attachment completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (nonnull NSProgress *)streamDataForAttachment:(nonnull HKAttachment *)attachment dataHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable __strong, BOOL))dataHandler { Stop(__func__); }
@end

@implementation HKAudiogramSample
- (NSArray<HKAudiogramSensitivityPoint *> *)sensitivityPoints { Stop(__func__); }
+ (nonnull instancetype)audiogramSampleWithSensitivityPoints:(nonnull NSArray<HKAudiogramSensitivityPoint *> *)sensitivityPoints startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)audiogramSampleWithSensitivityPoints:(nonnull NSArray<HKAudiogramSensitivityPoint *> *)sensitivityPoints startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKAudiogramSampleType
@end

@implementation HKAudiogramSensitivityPoint
- (HKQuantity *)frequency { Stop(__func__); }
- (HKQuantity *)leftEarSensitivity { Stop(__func__); }
- (HKQuantity *)rightEarSensitivity { Stop(__func__); }
- (NSArray<HKAudiogramSensitivityTest *> *)tests { Stop(__func__); }
+ (nullable instancetype)sensitivityPointWithFrequency:(nonnull HKQuantity *)frequency leftEarSensitivity:(nullable HKQuantity *)leftEarSensitivity rightEarSensitivity:(nullable HKQuantity *)rightEarSensitivity error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)sensitivityPointWithFrequency:(nonnull HKQuantity *)frequency tests:(nonnull NSArray<HKAudiogramSensitivityTest *> *)tests error:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKAudiogramSensitivityPointClampingRange
- (HKQuantity *)lowerBound { Stop(__func__); }
- (HKQuantity *)upperBound { Stop(__func__); }
+ (nullable instancetype)clampingRangeWithLowerBound:(nullable NSNumber *)lowerBound upperBound:(nullable NSNumber *)upperBound error:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKAudiogramSensitivityTest
- (HKQuantity *)sensitivity { Stop(__func__); }
- (HKAudiogramConductionType)type { Stop(__func__); }
- (BOOL)masked { Stop(__func__); }
- (HKAudiogramSensitivityTestSide)side { Stop(__func__); }
- (HKAudiogramSensitivityPointClampingRange *)clampingRange { Stop(__func__); }
- (nullable instancetype)initWithSensitivity:(nonnull HKQuantity *)sensitivity type:(HKAudiogramConductionType)type masked:(BOOL)masked side:(HKAudiogramSensitivityTestSide)side clampingRange:(nullable HKAudiogramSensitivityPointClampingRange *)clampingRange error:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKBiologicalSexObject
- (HKBiologicalSex)biologicalSex { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKBloodTypeObject
- (HKBloodType)bloodType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKCDADocument
- (NSData *)documentData { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)patientName { Stop(__func__); }
- (NSString *)authorName { Stop(__func__); }
- (NSString *)custodianName { Stop(__func__); }
@end

@implementation HKCDADocumentSample
- (HKCDADocument *)document { Stop(__func__); }
+ (nullable instancetype)CDADocumentSampleWithData:(nonnull NSData *)documentData startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata validationError:(NSError * _Nullable * _Nullable)validationError { Stop(__func__); }
@end

@implementation HKCategorySample
- (HKCategoryType *)categoryType { Stop(__func__); }
- (NSInteger)value { Stop(__func__); }
+ (nonnull instancetype)categorySampleWithType:(nonnull HKCategoryType *)type value:(NSInteger)value startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)categorySampleWithType:(nonnull HKCategoryType *)type value:(NSInteger)value startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate { Stop(__func__); }
+ (nonnull instancetype)categorySampleWithType:(nonnull HKCategoryType *)type value:(NSInteger)value startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKCategoryType
@end

@implementation HKCharacteristicType
@end

@implementation HKClinicalCoding
- (NSString *)system { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (NSString *)code { Stop(__func__); }
- (nonnull instancetype)initWithSystem:(nonnull NSString *)system version:(nullable NSString *)version code:(nonnull NSString *)code { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKClinicalRecord
- (HKClinicalType *)clinicalType { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (HKFHIRResource *)FHIRResource { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKClinicalType
@end

@implementation HKContactsLensSpecification
- (HKQuantity *)baseCurve { Stop(__func__); }
- (HKQuantity *)diameter { Stop(__func__); }
- (nonnull instancetype)initWithSphere:(nonnull HKQuantity *)sphere cylinder:(nullable HKQuantity *)cylinder axis:(nullable HKQuantity *)axis addPower:(nullable HKQuantity *)addPower baseCurve:(nullable HKQuantity *)baseCurve diameter:(nullable HKQuantity *)diameter { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKContactsPrescription
- (HKContactsLensSpecification *)rightEye { Stop(__func__); }
- (HKContactsLensSpecification *)leftEye { Stop(__func__); }
- (NSString *)brand { Stop(__func__); }
+ (nonnull instancetype)prescriptionWithRightEyeSpecification:(nullable HKContactsLensSpecification *)rightEyeSpecification leftEyeSpecification:(nullable HKContactsLensSpecification *)leftEyeSpecification brand:(nonnull NSString *)brand dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKCorrelation
- (HKCorrelationType *)correlationType { Stop(__func__); }
- (NSSet<__kindof HKSample *> *)objects { Stop(__func__); }
+ (nonnull instancetype)correlationWithType:(nonnull HKCorrelationType *)correlationType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate objects:(nonnull NSSet<HKSample *> *)objects { Stop(__func__); }
+ (nonnull instancetype)correlationWithType:(nonnull HKCorrelationType *)correlationType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate objects:(nonnull NSSet<HKSample *> *)objects metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)correlationWithType:(nonnull HKCorrelationType *)correlationType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate objects:(nonnull NSSet<HKSample *> *)objects device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (nonnull NSSet<__kindof HKSample *> *)objectsForType:(nonnull HKObjectType *)objectType { Stop(__func__); }
@end

@implementation HKCorrelationQuery
- (HKCorrelationType *)correlationType { Stop(__func__); }
- (NSDictionary<__kindof HKSampleType *,NSPredicate *> *)samplePredicates { Stop(__func__); }
- (nonnull instancetype)initWithType:(nonnull HKCorrelationType *)correlationType predicate:(nullable NSPredicate *)predicate samplePredicates:(nullable NSDictionary<HKSampleType *,NSPredicate *> *)samplePredicates completion:(nonnull void (^)(HKCorrelationQuery * _Nonnull __strong, NSArray<HKCorrelation *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation HKCorrelationType
@end

@implementation HKCumulativeQuantitySample
- (HKQuantity *)sumQuantity { Stop(__func__); }
@end

@implementation HKCumulativeQuantitySeriesSample
- (HKQuantity *)sum { Stop(__func__); }
@end

@implementation HKDeletedObject
- (NSUUID *)UUID { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKDevice
- (NSString *)name { Stop(__func__); }
- (NSString *)manufacturer { Stop(__func__); }
- (NSString *)model { Stop(__func__); }
- (NSString *)hardwareVersion { Stop(__func__); }
- (NSString *)firmwareVersion { Stop(__func__); }
- (NSString *)softwareVersion { Stop(__func__); }
- (NSString *)localIdentifier { Stop(__func__); }
- (NSString *)UDIDeviceIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithName:(nullable NSString *)name manufacturer:(NSString * _Nullable)manufacturer model:(NSString * _Nullable)model hardwareVersion:(NSString * _Nullable)hardwareVersion firmwareVersion:(NSString * _Nullable)firmwareVersion softwareVersion:(NSString * _Nullable)softwareVersion localIdentifier:(NSString * _Nullable)localIdentifier UDIDeviceIdentifier:(NSString * _Nullable)UDIDeviceIdentifier { Stop(__func__); }
+ (nonnull HKDevice *)localDevice { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKDiscreteQuantitySample
- (HKQuantity *)minimumQuantity { Stop(__func__); }
- (HKQuantity *)averageQuantity { Stop(__func__); }
- (HKQuantity *)maximumQuantity { Stop(__func__); }
- (HKQuantity *)mostRecentQuantity { Stop(__func__); }
- (NSDateInterval *)mostRecentQuantityDateInterval { Stop(__func__); }
@end

@implementation HKDocumentQuery
- (NSUInteger)limit { Stop(__func__); }
- (NSArray<NSSortDescriptor *> *)sortDescriptors { Stop(__func__); }
- (BOOL)includeDocumentData { Stop(__func__); }
- (nonnull instancetype)initWithDocumentType:(nonnull HKDocumentType *)documentType predicate:(nullable NSPredicate *)predicate limit:(NSUInteger)limit sortDescriptors:(nullable NSArray<NSSortDescriptor *> *)sortDescriptors includeDocumentData:(BOOL)includeDocumentData resultsHandler:(nonnull void (^)(HKDocumentQuery * _Nonnull __strong, NSArray<__kindof HKDocumentSample *> * _Nullable __strong, BOOL, NSError * _Nullable))resultsHandler { Stop(__func__); }
@end

@implementation HKDocumentSample
- (HKDocumentType *)documentType { Stop(__func__); }
@end

@implementation HKDocumentType
@end

@implementation HKElectrocardiogram
- (NSInteger)numberOfVoltageMeasurements { Stop(__func__); }
- (HKQuantity *)samplingFrequency { Stop(__func__); }
- (HKElectrocardiogramClassification)classification { Stop(__func__); }
- (HKQuantity *)averageHeartRate { Stop(__func__); }
- (HKElectrocardiogramSymptomsStatus)symptomsStatus { Stop(__func__); }
@end

@implementation HKElectrocardiogramQuery
- (nonnull instancetype)initWithElectrocardiogram:(nonnull HKElectrocardiogram *)electrocardiogram dataHandler:(nonnull void (^)(HKElectrocardiogramQuery * _Nonnull __strong, HKElectrocardiogramVoltageMeasurement * _Nullable __strong, BOOL, NSError * _Nullable))dataHandler { Stop(__func__); }
@end

@implementation HKElectrocardiogramType
@end

@implementation HKElectrocardiogramVoltageMeasurement
- (NSTimeInterval)timeSinceSampleStart { Stop(__func__); }
- (nullable HKQuantity *)quantityForLead:(HKElectrocardiogramLead)lead { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKFHIRResource
- (HKFHIRVersion *)FHIRVersion { Stop(__func__); }
- (HKFHIRResourceType)resourceType { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (NSURL *)sourceURL { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKFHIRVersion
- (NSInteger)majorVersion { Stop(__func__); }
- (NSInteger)minorVersion { Stop(__func__); }
- (NSInteger)patchVersion { Stop(__func__); }
- (HKFHIRRelease)FHIRRelease { Stop(__func__); }
- (NSString *)stringRepresentation { Stop(__func__); }
+ (nullable instancetype)versionFromVersionString:(nonnull NSString *)versionString error:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
+ (nonnull instancetype)primaryDSTU2Version { Stop(__func__); }
+ (nonnull instancetype)primaryR4Version { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKFitzpatrickSkinTypeObject
- (HKFitzpatrickSkinType)skinType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKGAD7Assessment
- (NSArray<NSNumber *> *)answers { Stop(__func__); }
- (HKGAD7AssessmentRisk)risk { Stop(__func__); }
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers { Stop(__func__); }
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKGlassesLensSpecification
- (HKQuantity *)vertexDistance { Stop(__func__); }
- (HKVisionPrism *)prism { Stop(__func__); }
- (HKQuantity *)farPupillaryDistance { Stop(__func__); }
- (HKQuantity *)nearPupillaryDistance { Stop(__func__); }
- (nonnull instancetype)initWithSphere:(nonnull HKQuantity *)sphere cylinder:(nullable HKQuantity *)cylinder axis:(nullable HKQuantity *)axis addPower:(nullable HKQuantity *)addPower vertexDistance:(nullable HKQuantity *)vertexDistance prism:(nullable HKVisionPrism *)prism farPupillaryDistance:(nullable HKQuantity *)farPupillaryDistance nearPupillaryDistance:(nullable HKQuantity *)nearPupillaryDistance { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKGlassesPrescription
- (HKGlassesLensSpecification *)rightEye { Stop(__func__); }
- (HKGlassesLensSpecification *)leftEye { Stop(__func__); }
+ (nonnull instancetype)prescriptionWithRightEyeSpecification:(nullable HKGlassesLensSpecification *)rightEyeSpecification leftEyeSpecification:(nullable HKGlassesLensSpecification *)leftEyeSpecification dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKHealthConceptIdentifier
- (HKHealthConceptDomain)domain { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKHealthStore
+ (BOOL)isHealthDataAvailable { Stop(__func__); }
- (BOOL)supportsHealthRecords { Stop(__func__); }
- (HKAuthorizationStatus)authorizationStatusForType:(nonnull HKObjectType *)type { Stop(__func__); }
- (void)requestAuthorizationToShareTypes:(nullable NSSet<HKSampleType *> *)typesToShare readTypes:(nullable NSSet<HKObjectType *> *)typesToRead completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)requestPerObjectReadAuthorizationForType:(nonnull HKObjectType *)objectType predicate:(nullable NSPredicate *)predicate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)getRequestStatusForAuthorizationToShareTypes:(nonnull NSSet<HKSampleType *> *)typesToShare readTypes:(nonnull NSSet<HKObjectType *> *)typesToRead completion:(nonnull void (^)(HKAuthorizationRequestStatus, NSError * _Nullable))completion { Stop(__func__); }
- (void)handleAuthorizationForExtensionWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (nonnull NSDate *)earliestPermittedSampleDate { Stop(__func__); }
- (void)getEarliestAuthorizedSampleDateForTypes:(nonnull NSSet<HKObjectType *> *)types completion:(nonnull void (^)(NSDictionary<HKObjectType *,NSDate *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)saveObject:(nonnull HKObject *)object withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)saveObjects:(nonnull NSArray<HKObject *> *)objects withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)deleteObject:(nonnull HKObject *)object withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)deleteObjects:(nonnull NSArray<HKObject *> *)objects withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)deleteObjectsOfType:(nonnull HKObjectType *)objectType predicate:(nonnull NSPredicate *)predicate withCompletion:(nonnull void (^)(BOOL, NSUInteger, NSError * _Nullable))completion { Stop(__func__); }
- (void)executeQuery:(nonnull HKQuery *)query { Stop(__func__); }
- (void)stopQuery:(nonnull HKQuery *)query { Stop(__func__); }
- (void)splitTotalEnergy:(nonnull HKQuantity *)totalEnergy startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate resultsHandler:(nonnull void (^)(HKQuantity * _Nullable __strong, HKQuantity * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
- (nullable NSDate *)dateOfBirthWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDateComponents *)dateOfBirthComponentsWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable HKBiologicalSexObject *)biologicalSexWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable HKBloodTypeObject *)bloodTypeWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable HKFitzpatrickSkinTypeObject *)fitzpatrickSkinTypeWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable HKWheelchairUseObject *)wheelchairUseWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable HKActivityMoveModeObject *)activityMoveModeWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)getReferenceSex:(nonnull HKReferenceSex *)referenceSex error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void (^)(HKWorkoutSession * _Nonnull))workoutSessionMirroringStartHandler { Stop(__func__); }
- (void)setWorkoutSessionMirroringStartHandler:(void (^)(HKWorkoutSession * _Nonnull))value { Stop(__func__); }
- (void)addSamples:(nonnull NSArray<HKSample *> *)samples toWorkout:(nonnull HKWorkout *)workout completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)pauseWorkoutSession:(nonnull HKWorkoutSession *)workoutSession { Stop(__func__); }
- (void)resumeWorkoutSession:(nonnull HKWorkoutSession *)workoutSession { Stop(__func__); }
- (void)startWatchAppWithWorkoutConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)enableBackgroundDeliveryForType:(nonnull HKObjectType *)type frequency:(HKUpdateFrequency)frequency withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)disableBackgroundDeliveryForType:(nonnull HKObjectType *)type withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)disableAllBackgroundDeliveryWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)preferredUnitsForQuantityTypes:(nonnull NSSet<HKQuantityType *> *)quantityTypes completion:(nonnull void (^)(NSDictionary<HKQuantityType *,HKUnit *> * _Nonnull __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)recalibrateEstimatesForSampleType:(nonnull HKSampleType *)sampleType atDate:(nonnull NSDate *)date completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)relateWorkoutEffortSample:(nonnull HKSample *)sample withWorkout:(nonnull HKWorkout *)workout activity:(nullable HKWorkoutActivity *)activity completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)unrelateWorkoutEffortSample:(nonnull HKSample *)sample fromWorkout:(nonnull HKWorkout *)workout activity:(nullable HKWorkoutActivity *)activity completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation HKHeartbeatSeriesBuilder
+ (NSUInteger)maximumCount { Stop(__func__); }
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore device:(nullable HKDevice *)device startDate:(nonnull NSDate *)startDate { Stop(__func__); }
- (void)addHeartbeatWithTimeIntervalSinceSeriesStartDate:(NSTimeInterval)timeIntervalSinceStart precededByGap:(BOOL)precededByGap completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)addMetadata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)finishSeriesWithCompletion:(nonnull void (^)(HKHeartbeatSeriesSample * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation HKHeartbeatSeriesQuery
- (nonnull instancetype)initWithHeartbeatSeries:(nonnull HKHeartbeatSeriesSample *)heartbeatSeries dataHandler:(nonnull void (^)(HKHeartbeatSeriesQuery * _Nonnull __strong, NSTimeInterval, BOOL, BOOL, NSError * _Nullable))dataHandler { Stop(__func__); }
@end

@implementation HKHeartbeatSeriesSample
@end

@implementation HKLensSpecification
- (HKQuantity *)sphere { Stop(__func__); }
- (HKQuantity *)cylinder { Stop(__func__); }
- (HKQuantity *)axis { Stop(__func__); }
- (HKQuantity *)addPower { Stop(__func__); }
@end

@implementation HKLiveWorkoutBuilder
- (id<HKLiveWorkoutBuilderDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<HKLiveWorkoutBuilderDelegate>)value { Stop(__func__); }
- (HKWorkoutSession *)workoutSession { Stop(__func__); }
- (BOOL)shouldCollectWorkoutEvents { Stop(__func__); }
- (void)setShouldCollectWorkoutEvents:(BOOL)value { Stop(__func__); }
- (HKLiveWorkoutDataSource *)dataSource { Stop(__func__); }
- (void)setDataSource:(HKLiveWorkoutDataSource *)value { Stop(__func__); }
- (NSTimeInterval)elapsedTime { Stop(__func__); }
- (HKWorkoutActivity *)currentWorkoutActivity { Stop(__func__); }
@end

@implementation HKLiveWorkoutDataSource
- (NSSet<HKQuantityType *> *)typesToCollect { Stop(__func__); }
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore workoutConfiguration:(nullable HKWorkoutConfiguration *)configuration { Stop(__func__); }
- (void)enableCollectionForType:(nonnull HKQuantityType *)quantityType predicate:(nullable NSPredicate *)predicate { Stop(__func__); }
- (void)disableCollectionForType:(nonnull HKQuantityType *)quantityType { Stop(__func__); }
@end

@implementation HKLiveWorkoutZoneUpdate
- (NSDate *)lastSampleProcessedDate { Stop(__func__); }
@end

@implementation HKMedicationConcept
- (HKHealthConceptIdentifier *)identifier { Stop(__func__); }
- (NSString *)displayText { Stop(__func__); }
- (HKMedicationGeneralForm)generalForm { Stop(__func__); }
- (NSSet<HKClinicalCoding *> *)relatedCodings { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKMedicationDoseEvent
- (HKMedicationDoseEventType *)medicationDoseEventType { Stop(__func__); }
- (HKMedicationDoseEventScheduleType)scheduleType { Stop(__func__); }
- (HKHealthConceptIdentifier *)medicationConceptIdentifier { Stop(__func__); }
- (NSDate *)scheduledDate { Stop(__func__); }
- (NSNumber *)scheduledDoseQuantity { Stop(__func__); }
- (NSNumber *)doseQuantity { Stop(__func__); }
- (HKMedicationDoseEventLogStatus)logStatus { Stop(__func__); }
- (HKUnit *)unit { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKMedicationDoseEventType
@end

@implementation HKObject
- (NSUUID *)UUID { Stop(__func__); }
- (HKSource *)source { Stop(__func__); }
- (HKSourceRevision *)sourceRevision { Stop(__func__); }
- (HKDevice *)device { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKObjectType
- (NSString *)identifier { Stop(__func__); }
+ (nullable HKQuantityType *)quantityTypeForIdentifier:(nonnull HKQuantityTypeIdentifier)identifier { Stop(__func__); }
+ (nullable HKCategoryType *)categoryTypeForIdentifier:(nonnull HKCategoryTypeIdentifier)identifier { Stop(__func__); }
+ (nullable HKCharacteristicType *)characteristicTypeForIdentifier:(nonnull HKCharacteristicTypeIdentifier)identifier { Stop(__func__); }
+ (nullable HKCorrelationType *)correlationTypeForIdentifier:(nonnull HKCorrelationTypeIdentifier)identifier { Stop(__func__); }
+ (nullable HKDocumentType *)documentTypeForIdentifier:(nonnull HKDocumentTypeIdentifier)identifier { Stop(__func__); }
+ (nullable HKScoredAssessmentType *)scoredAssessmentTypeForIdentifier:(nonnull HKScoredAssessmentTypeIdentifier)identifier { Stop(__func__); }
+ (nullable HKSeriesType *)seriesTypeForIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (nonnull HKWorkoutType *)workoutType { Stop(__func__); }
+ (nonnull HKActivitySummaryType *)activitySummaryType { Stop(__func__); }
+ (nonnull HKAudiogramSampleType *)audiogramSampleType { Stop(__func__); }
+ (nonnull HKElectrocardiogramType *)electrocardiogramType { Stop(__func__); }
+ (nonnull HKMedicationDoseEventType *)medicationDoseEventType { Stop(__func__); }
+ (nonnull HKPrescriptionType *)visionPrescriptionType { Stop(__func__); }
+ (nonnull HKStateOfMindType *)stateOfMindType { Stop(__func__); }
+ (nonnull HKUserAnnotatedMedicationType *)userAnnotatedMedicationType { Stop(__func__); }
- (BOOL)requiresPerObjectAuthorization { Stop(__func__); }
+ (nullable HKClinicalType *)clinicalTypeForIdentifier:(nonnull HKClinicalTypeIdentifier)identifier { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKObserverQuery
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType predicate:(nullable NSPredicate *)predicate updateHandler:(nonnull void (^)(HKObserverQuery * _Nonnull __strong, HKObserverQueryCompletionHandler _Nonnull __strong, NSError * _Nullable))updateHandler { Stop(__func__); }
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors updateHandler:(nonnull void (^)(HKObserverQuery * _Nonnull __strong, NSSet<HKSampleType *> * _Nullable __strong, HKObserverQueryCompletionHandler _Nonnull __strong, NSError * _Nullable))updateHandler { Stop(__func__); }
@end

@implementation HKPHQ9Assessment
- (NSArray<NSNumber *> *)answers { Stop(__func__); }
- (HKPHQ9AssessmentRisk)risk { Stop(__func__); }
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers { Stop(__func__); }
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKPrescriptionType
@end

@implementation HKQuantity
+ (nonnull instancetype)quantityWithUnit:(nonnull HKUnit *)unit doubleValue:(double)value { Stop(__func__); }
- (BOOL)isCompatibleWithUnit:(nonnull HKUnit *)unit { Stop(__func__); }
- (double)doubleValueForUnit:(nonnull HKUnit *)unit { Stop(__func__); }
- (NSComparisonResult)compare:(nonnull HKQuantity *)quantity { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKQuantitySample
- (HKQuantityType *)quantityType { Stop(__func__); }
- (HKQuantity *)quantity { Stop(__func__); }
- (NSInteger)count { Stop(__func__); }
+ (nonnull instancetype)quantitySampleWithType:(nonnull HKQuantityType *)quantityType quantity:(nonnull HKQuantity *)quantity startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate { Stop(__func__); }
+ (nonnull instancetype)quantitySampleWithType:(nonnull HKQuantityType *)quantityType quantity:(nonnull HKQuantity *)quantity startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)quantitySampleWithType:(nonnull HKQuantityType *)quantityType quantity:(nonnull HKQuantity *)quantity startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKQuantitySeriesSampleBuilder
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore quantityType:(nonnull HKQuantityType *)quantityType startDate:(nonnull NSDate *)startDate device:(nullable HKDevice *)device { Stop(__func__); }
- (HKQuantityType *)quantityType { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (HKDevice *)device { Stop(__func__); }
- (BOOL)insertQuantity:(nonnull HKQuantity *)quantity dateInterval:(nonnull NSDateInterval *)dateInterval error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)insertQuantity:(nonnull HKQuantity *)quantity date:(nonnull NSDate *)date error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)finishSeriesWithMetadata:(nullable NSDictionary<NSString *,id> *)metadata endDate:(nullable NSDate *)endDate completion:(nonnull void (^)(NSArray<__kindof HKQuantitySample *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)finishSeriesWithMetadata:(nullable NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(NSArray<__kindof HKQuantitySample *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)discard { Stop(__func__); }
@end

@implementation HKQuantitySeriesSampleQuery
- (BOOL)includeSample { Stop(__func__); }
- (void)setIncludeSample:(BOOL)value { Stop(__func__); }
- (BOOL)orderByQuantitySampleStartDate { Stop(__func__); }
- (void)setOrderByQuantitySampleStartDate:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithQuantityType:(nonnull HKQuantityType *)quantityType predicate:(nullable NSPredicate *)predicate quantityHandler:(nonnull void (^)(HKQuantitySeriesSampleQuery * _Nonnull __strong, HKQuantity * _Nullable __strong, NSDateInterval * _Nullable __strong, __kindof HKQuantitySample * _Nullable __strong, BOOL, NSError * _Nullable))quantityHandler { Stop(__func__); }
- (nonnull instancetype)initWithSample:(nonnull HKQuantitySample *)quantitySample quantityHandler:(nonnull void (^)(HKQuantitySeriesSampleQuery * _Nonnull __strong, HKQuantity * _Nullable __strong, NSDate * _Nullable __strong, BOOL, NSError * _Nullable))quantityHandler { Stop(__func__); }
@end

@implementation HKQuantityType
- (HKQuantityAggregationStyle)aggregationStyle { Stop(__func__); }
- (BOOL)isCompatibleWithUnit:(nonnull HKUnit *)unit { Stop(__func__); }
@end

@implementation HKQuery
- (HKObjectType *)objectType { Stop(__func__); }
- (HKSampleType *)sampleType { Stop(__func__); }
- (NSPredicate *)predicate { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsWithMetadataKey:(nonnull NSString *)key { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsWithMetadataKey:(nonnull NSString *)key allowedValues:(nonnull NSArray *)allowedValues { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsWithMetadataKey:(nonnull NSString *)key operatorType:(NSPredicateOperatorType)operatorType value:(nonnull id)value { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsFromSource:(nonnull HKSource *)source { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsFromSources:(nonnull NSSet<HKSource *> *)sources { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsFromSourceRevisions:(nonnull NSSet<HKSourceRevision *> *)sourceRevisions { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsFromDevices:(nonnull NSSet<HKDevice *> *)devices { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsWithDeviceProperty:(nonnull NSString *)key allowedValues:(nonnull NSSet<NSString *> *)allowedValues { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectWithUUID:(nonnull NSUUID *)UUID { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsWithUUIDs:(nonnull NSSet<NSUUID *> *)UUIDs { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsWithNoCorrelation { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsFromWorkout:(nonnull HKWorkout *)workout { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForObjectsAssociatedWithElectrocardiogram:(nonnull HKElectrocardiogram *)electrocardiogram { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutEffortSamplesRelatedToWorkout:(nonnull HKWorkout *)workout activity:(nullable HKWorkoutActivity *)activity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForSamplesWithStartDate:(nullable NSDate *)startDate endDate:(nullable NSDate *)endDate options:(HKQueryOptions)options { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForQuantitySamplesWithOperatorType:(NSPredicateOperatorType)operatorType quantity:(nonnull HKQuantity *)quantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForCategorySamplesWithOperatorType:(NSPredicateOperatorType)operatorType value:(NSInteger)value { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForCategorySamplesEqualToValues:(nonnull NSSet<NSNumber *> *)values { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithWorkoutActivityType:(HKWorkoutActivityType)workoutActivityType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalEnergyBurned:(nonnull HKQuantity *)totalEnergyBurned { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalDistance:(nonnull HKQuantity *)totalDistance { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalSwimmingStrokeCount:(nonnull HKQuantity *)totalSwimmingStrokeCount { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalFlightsClimbed:(nonnull HKQuantity *)totalFlightsClimbed { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType sumQuantity:(nonnull HKQuantity *)sumQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType minimumQuantity:(nonnull HKQuantity *)minimumQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType maximumQuantity:(nonnull HKQuantity *)maximumQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType averageQuantity:(nonnull HKQuantity *)averageQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithWorkoutActivityType:(HKWorkoutActivityType)workoutActivityType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithStartDate:(nullable NSDate *)startDate endDate:(nullable NSDate *)endDate options:(HKQueryOptions)options { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType sumQuantity:(nonnull HKQuantity *)sumQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType minimumQuantity:(nonnull HKQuantity *)minimumQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType maximumQuantity:(nonnull HKQuantity *)maximumQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType averageQuantity:(nonnull HKQuantity *)averageQuantity { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForWorkoutsWithActivityPredicate:(nonnull NSPredicate *)activityPredicate { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForActivitySummaryWithDateComponents:(nonnull NSDateComponents *)dateComponents { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForActivitySummariesBetweenStartDateComponents:(nonnull NSDateComponents *)startDateComponents endDateComponents:(nonnull NSDateComponents *)endDateComponents { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForClinicalRecordsWithFHIRResourceType:(nonnull HKFHIRResourceType)resourceType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForClinicalRecordsFromSource:(nonnull HKSource *)source FHIRResourceType:(nonnull HKFHIRResourceType)resourceType identifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForElectrocardiogramsWithClassification:(HKElectrocardiogramClassification)classification { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForElectrocardiogramsWithSymptomsStatus:(HKElectrocardiogramSymptomsStatus)symptomsStatus { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForVerifiableClinicalRecordsWithRelevantDateWithinDateInterval:(nonnull NSDateInterval *)dateInterval { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForStatesOfMindWithValence:(double)valence operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForStatesOfMindWithKind:(HKStateOfMindKind)kind { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForStatesOfMindWithLabel:(HKStateOfMindLabel)label { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForStatesOfMindWithAssociation:(HKStateOfMindAssociation)association { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithStatus:(HKMedicationDoseEventLogStatus)status { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithStatuses:(nonnull NSSet<NSNumber *> *)statuses { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithScheduledDate:(nonnull NSDate *)scheduledDate { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithScheduledDates:(nonnull NSSet<NSDate *> *)scheduledDates { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithScheduledStartDate:(nullable NSDate *)startDate endDate:(nullable NSDate *)endDate { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithMedicationConceptIdentifier:(nonnull HKHealthConceptIdentifier *)medicationConceptIdentifier { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithMedicationConceptIdentifiers:(nonnull NSSet<HKHealthConceptIdentifier *> *)medicationConceptIdentifiers { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForUserAnnotatedMedicationsWithIsArchived:(BOOL)isArchived { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForUserAnnotatedMedicationsWithHasSchedule:(BOOL)hasSchedule { Stop(__func__); }
@end

@implementation HKQueryAnchor
+ (nonnull instancetype)anchorFromValue:(NSUInteger)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKQueryDescriptor
- (HKSampleType *)sampleType { Stop(__func__); }
- (NSPredicate *)predicate { Stop(__func__); }
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType predicate:(nullable NSPredicate *)predicate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKSample
- (HKSampleType *)sampleType { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (BOOL)hasUndeterminedDuration { Stop(__func__); }
@end

@implementation HKSampleQuery
- (NSUInteger)limit { Stop(__func__); }
- (NSArray<NSSortDescriptor *> *)sortDescriptors { Stop(__func__); }
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType predicate:(nullable NSPredicate *)predicate limit:(NSUInteger)limit sortDescriptors:(nullable NSArray<NSSortDescriptor *> *)sortDescriptors resultsHandler:(nonnull void (^)(HKSampleQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors limit:(NSInteger)limit resultsHandler:(nonnull void (^)(HKSampleQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors limit:(NSInteger)limit sortDescriptors:(nonnull NSArray<NSSortDescriptor *> *)sortDescriptors resultsHandler:(nonnull void (^)(HKSampleQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
@end

@implementation HKSampleType
- (BOOL)isMaximumDurationRestricted { Stop(__func__); }
- (NSTimeInterval)maximumAllowedDuration { Stop(__func__); }
- (BOOL)isMinimumDurationRestricted { Stop(__func__); }
- (NSTimeInterval)minimumAllowedDuration { Stop(__func__); }
- (BOOL)allowsRecalibrationForEstimates { Stop(__func__); }
@end

@implementation HKScoredAssessment
- (NSInteger)score { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKScoredAssessmentType
@end

@implementation HKSeriesBuilder
- (void)discard { Stop(__func__); }
@end

@implementation HKSeriesSample
- (NSUInteger)count { Stop(__func__); }
@end

@implementation HKSeriesType
+ (nonnull instancetype)workoutRouteType { Stop(__func__); }
+ (nonnull instancetype)heartbeatSeriesType { Stop(__func__); }
@end

@implementation HKSource
- (NSString *)name { Stop(__func__); }
- (NSString *)bundleIdentifier { Stop(__func__); }
+ (nonnull HKSource *)defaultSource { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKSourceQuery
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType samplePredicate:(nullable NSPredicate *)objectPredicate completionHandler:(nonnull void (^)(HKSourceQuery * _Nonnull __strong, NSSet<HKSource *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation HKSourceRevision
- (HKSource *)source { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (NSString *)productType { Stop(__func__); }
- (NSOperatingSystemVersion)operatingSystemVersion { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull HKSource *)source version:(nullable NSString *)version productType:(nullable NSString *)productType operatingSystemVersion:(NSOperatingSystemVersion)operatingSystemVersion { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull HKSource *)source version:(nullable NSString *)version { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKStateOfMind
- (HKStateOfMindKind)kind { Stop(__func__); }
- (double)valence { Stop(__func__); }
- (HKStateOfMindValenceClassification)valenceClassification { Stop(__func__); }
- (NSArray<NSNumber *> *)labels { Stop(__func__); }
- (NSArray<NSNumber *> *)associations { Stop(__func__); }
+ (nonnull instancetype)stateOfMindWithDate:(nonnull NSDate *)date kind:(HKStateOfMindKind)kind valence:(double)valence labels:(nonnull NSArray<NSNumber *> *)labels associations:(nonnull NSArray<NSNumber *> *)associations { Stop(__func__); }
+ (nonnull instancetype)stateOfMindWithDate:(nonnull NSDate *)date kind:(HKStateOfMindKind)kind valence:(double)valence labels:(nonnull NSArray<NSNumber *> *)labels associations:(nonnull NSArray<NSNumber *> *)associations metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKStateOfMindType
@end

@implementation HKStatistics
- (HKQuantityType *)quantityType { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSArray<HKSource *> *)sources { Stop(__func__); }
- (nullable HKQuantity *)averageQuantityForSource:(nonnull HKSource *)source { Stop(__func__); }
- (nullable HKQuantity *)averageQuantity { Stop(__func__); }
- (nullable HKQuantity *)minimumQuantityForSource:(nonnull HKSource *)source { Stop(__func__); }
- (nullable HKQuantity *)minimumQuantity { Stop(__func__); }
- (nullable HKQuantity *)maximumQuantityForSource:(nonnull HKSource *)source { Stop(__func__); }
- (nullable HKQuantity *)maximumQuantity { Stop(__func__); }
- (nullable HKQuantity *)mostRecentQuantityForSource:(nonnull HKSource *)source { Stop(__func__); }
- (nullable HKQuantity *)mostRecentQuantity { Stop(__func__); }
- (nullable NSDateInterval *)mostRecentQuantityDateIntervalForSource:(nonnull HKSource *)source { Stop(__func__); }
- (nullable NSDateInterval *)mostRecentQuantityDateInterval { Stop(__func__); }
- (nullable HKQuantity *)sumQuantityForSource:(nonnull HKSource *)source { Stop(__func__); }
- (nullable HKQuantity *)sumQuantity { Stop(__func__); }
- (nullable HKQuantity *)duration { Stop(__func__); }
- (nullable HKQuantity *)durationForSource:(nonnull HKSource *)source { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKStatisticsCollection
- (nullable HKStatistics *)statisticsForDate:(nonnull NSDate *)date { Stop(__func__); }
- (void)enumerateStatisticsFromDate:(nonnull NSDate *)startDate toDate:(nonnull NSDate *)endDate withBlock:(nonnull void (^)(HKStatistics * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (nonnull NSArray<HKStatistics *> *)statistics { Stop(__func__); }
- (nonnull NSSet<HKSource *> *)sources { Stop(__func__); }
@end

@implementation HKStatisticsCollectionQuery
- (NSDate *)anchorDate { Stop(__func__); }
- (HKStatisticsOptions)options { Stop(__func__); }
- (NSDateComponents *)intervalComponents { Stop(__func__); }
- (void (^)(HKStatisticsCollectionQuery * _Nonnull __strong, HKStatisticsCollection * _Nullable __strong, NSError * _Nullable))initialResultsHandler { Stop(__func__); }
- (void)setInitialResultsHandler:(void (^)(HKStatisticsCollectionQuery * _Nonnull __strong, HKStatisticsCollection * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(HKStatisticsCollectionQuery * _Nonnull __strong, HKStatistics * _Nullable __strong, HKStatisticsCollection * _Nullable __strong, NSError * _Nullable))statisticsUpdateHandler { Stop(__func__); }
- (void)setStatisticsUpdateHandler:(void (^)(HKStatisticsCollectionQuery * _Nonnull __strong, HKStatistics * _Nullable __strong, HKStatisticsCollection * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (nonnull instancetype)initWithQuantityType:(nonnull HKQuantityType *)quantityType quantitySamplePredicate:(nullable NSPredicate *)quantitySamplePredicate options:(HKStatisticsOptions)options anchorDate:(nonnull NSDate *)anchorDate intervalComponents:(nonnull NSDateComponents *)intervalComponents { Stop(__func__); }
@end

@implementation HKStatisticsQuery
- (nonnull instancetype)initWithQuantityType:(nonnull HKQuantityType *)quantityType quantitySamplePredicate:(nullable NSPredicate *)quantitySamplePredicate options:(HKStatisticsOptions)options completionHandler:(nonnull void (^)(HKStatisticsQuery * _Nonnull __strong, HKStatistics * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation HKUnit
- (NSString *)unitString { Stop(__func__); }
+ (nonnull instancetype)unitFromString:(nonnull NSString *)string { Stop(__func__); }
+ (nonnull instancetype)unitFromMassFormatterUnit:(NSMassFormatterUnit)massFormatterUnit { Stop(__func__); }
+ (NSMassFormatterUnit)massFormatterUnitFromUnit:(nonnull HKUnit *)unit { Stop(__func__); }
+ (nonnull instancetype)unitFromLengthFormatterUnit:(NSLengthFormatterUnit)lengthFormatterUnit { Stop(__func__); }
+ (NSLengthFormatterUnit)lengthFormatterUnitFromUnit:(nonnull HKUnit *)unit { Stop(__func__); }
+ (nonnull instancetype)unitFromEnergyFormatterUnit:(NSEnergyFormatterUnit)energyFormatterUnit { Stop(__func__); }
+ (NSEnergyFormatterUnit)energyFormatterUnitFromUnit:(nonnull HKUnit *)unit { Stop(__func__); }
- (BOOL)isNull { Stop(__func__); }
+ (nonnull instancetype)gramUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)gramUnit { Stop(__func__); }
+ (nonnull instancetype)ounceUnit { Stop(__func__); }
+ (nonnull instancetype)poundUnit { Stop(__func__); }
+ (nonnull instancetype)stoneUnit { Stop(__func__); }
+ (nonnull instancetype)moleUnitWithMetricPrefix:(HKMetricPrefix)prefix molarMass:(double)gramsPerMole { Stop(__func__); }
+ (nonnull instancetype)moleUnitWithMolarMass:(double)gramsPerMole { Stop(__func__); }
+ (nonnull instancetype)meterUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)meterUnit { Stop(__func__); }
+ (nonnull instancetype)inchUnit { Stop(__func__); }
+ (nonnull instancetype)footUnit { Stop(__func__); }
+ (nonnull instancetype)yardUnit { Stop(__func__); }
+ (nonnull instancetype)mileUnit { Stop(__func__); }
+ (nonnull instancetype)literUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)literUnit { Stop(__func__); }
+ (nonnull instancetype)fluidOunceUSUnit { Stop(__func__); }
+ (nonnull instancetype)fluidOunceImperialUnit { Stop(__func__); }
+ (nonnull instancetype)pintUSUnit { Stop(__func__); }
+ (nonnull instancetype)pintImperialUnit { Stop(__func__); }
+ (nonnull instancetype)cupUSUnit { Stop(__func__); }
+ (nonnull instancetype)cupImperialUnit { Stop(__func__); }
+ (nonnull instancetype)pascalUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)pascalUnit { Stop(__func__); }
+ (nonnull instancetype)millimeterOfMercuryUnit { Stop(__func__); }
+ (nonnull instancetype)centimeterOfWaterUnit { Stop(__func__); }
+ (nonnull instancetype)atmosphereUnit { Stop(__func__); }
+ (nonnull instancetype)decibelAWeightedSoundPressureLevelUnit { Stop(__func__); }
+ (nonnull instancetype)inchesOfMercuryUnit { Stop(__func__); }
+ (nonnull instancetype)secondUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)secondUnit { Stop(__func__); }
+ (nonnull instancetype)minuteUnit { Stop(__func__); }
+ (nonnull instancetype)hourUnit { Stop(__func__); }
+ (nonnull instancetype)dayUnit { Stop(__func__); }
+ (nonnull instancetype)jouleUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)jouleUnit { Stop(__func__); }
+ (nonnull instancetype)kilocalorieUnit { Stop(__func__); }
+ (nonnull instancetype)smallCalorieUnit { Stop(__func__); }
+ (nonnull instancetype)largeCalorieUnit { Stop(__func__); }
+ (nonnull instancetype)calorieUnit { Stop(__func__); }
+ (nonnull instancetype)degreeCelsiusUnit { Stop(__func__); }
+ (nonnull instancetype)degreeFahrenheitUnit { Stop(__func__); }
+ (nonnull instancetype)kelvinUnit { Stop(__func__); }
+ (nonnull instancetype)siemenUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)siemenUnit { Stop(__func__); }
+ (nonnull instancetype)internationalUnit { Stop(__func__); }
+ (nonnull instancetype)countUnit { Stop(__func__); }
+ (nonnull instancetype)percentUnit { Stop(__func__); }
+ (nonnull instancetype)decibelHearingLevelUnit { Stop(__func__); }
- (nonnull HKUnit *)unitMultipliedByUnit:(nonnull HKUnit *)unit { Stop(__func__); }
- (nonnull HKUnit *)unitDividedByUnit:(nonnull HKUnit *)unit { Stop(__func__); }
- (nonnull HKUnit *)unitRaisedToPower:(NSInteger)power { Stop(__func__); }
- (nonnull HKUnit *)reciprocalUnit { Stop(__func__); }
+ (nonnull instancetype)hertzUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)hertzUnit { Stop(__func__); }
+ (nonnull instancetype)voltUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)voltUnit { Stop(__func__); }
+ (nonnull instancetype)wattUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)wattUnit { Stop(__func__); }
+ (nonnull instancetype)diopterUnit { Stop(__func__); }
+ (nonnull instancetype)prismDiopterUnit { Stop(__func__); }
+ (nonnull instancetype)radianAngleUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)radianAngleUnit { Stop(__func__); }
+ (nonnull instancetype)degreeAngleUnit { Stop(__func__); }
+ (nonnull instancetype)luxUnitWithMetricPrefix:(HKMetricPrefix)prefix { Stop(__func__); }
+ (nonnull instancetype)luxUnit { Stop(__func__); }
+ (nonnull instancetype)appleEffortScoreUnit { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKUserAnnotatedMedication
- (NSString *)nickname { Stop(__func__); }
- (BOOL)isArchived { Stop(__func__); }
- (BOOL)hasSchedule { Stop(__func__); }
- (HKMedicationConcept *)medication { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKUserAnnotatedMedicationQuery
- (nonnull instancetype)initWithPredicate:(nullable NSPredicate *)predicate limit:(NSUInteger)limit resultsHandler:(nonnull void (^)(HKUserAnnotatedMedicationQuery * _Nonnull __strong, __kindof HKUserAnnotatedMedication * _Nullable __strong, BOOL, NSError * _Nullable))resultsHandler { Stop(__func__); }
@end

@implementation HKUserAnnotatedMedicationType
@end

@implementation HKVerifiableClinicalRecord
- (NSArray<NSString *> *)recordTypes { Stop(__func__); }
- (NSString *)issuerIdentifier { Stop(__func__); }
- (HKVerifiableClinicalRecordSubject *)subject { Stop(__func__); }
- (NSDate *)issuedDate { Stop(__func__); }
- (NSDate *)relevantDate { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
- (NSArray<NSString *> *)itemNames { Stop(__func__); }
- (HKVerifiableClinicalRecordSourceType)sourceType { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (NSData *)JWSRepresentation { Stop(__func__); }
@end

@implementation HKVerifiableClinicalRecordQuery
- (NSArray<NSString *> *)recordTypes { Stop(__func__); }
- (NSArray<HKVerifiableClinicalRecordSourceType> *)sourceTypes { Stop(__func__); }
- (nonnull instancetype)initWithRecordTypes:(nonnull NSArray<NSString *> *)recordTypes predicate:(nullable NSPredicate *)predicate resultsHandler:(nonnull void (^)(HKVerifiableClinicalRecordQuery * _Nonnull __strong, NSArray<HKVerifiableClinicalRecord *> * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
- (nonnull instancetype)initWithRecordTypes:(nonnull NSArray<NSString *> *)recordTypes sourceTypes:(nonnull NSArray<HKVerifiableClinicalRecordSourceType> *)sourceTypes predicate:(nullable NSPredicate *)predicate resultsHandler:(nonnull void (^)(HKVerifiableClinicalRecordQuery * _Nonnull __strong, NSArray<HKVerifiableClinicalRecord *> * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
@end

@implementation HKVerifiableClinicalRecordSubject
- (NSString *)fullName { Stop(__func__); }
- (NSDateComponents *)dateOfBirthComponents { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKVisionPrescription
- (HKVisionPrescriptionType)prescriptionType { Stop(__func__); }
- (NSDate *)dateIssued { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
+ (nonnull instancetype)prescriptionWithType:(HKVisionPrescriptionType)type dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKVisionPrism
- (HKQuantity *)amount { Stop(__func__); }
- (HKQuantity *)angle { Stop(__func__); }
- (HKQuantity *)verticalAmount { Stop(__func__); }
- (HKQuantity *)horizontalAmount { Stop(__func__); }
- (HKPrismBase)verticalBase { Stop(__func__); }
- (HKPrismBase)horizontalBase { Stop(__func__); }
- (HKVisionEye)eye { Stop(__func__); }
- (nonnull instancetype)initWithAmount:(nonnull HKQuantity *)amount angle:(nonnull HKQuantity *)angle eye:(HKVisionEye)eye { Stop(__func__); }
- (nonnull instancetype)initWithVerticalAmount:(nonnull HKQuantity *)verticalAmount verticalBase:(HKPrismBase)verticalBase horizontalAmount:(nonnull HKQuantity *)horizontalAmount horizontalBase:(HKPrismBase)horizontalBase eye:(HKVisionEye)eye { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKWheelchairUseObject
- (HKWheelchairUse)wheelchairUse { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKWorkout
- (HKWorkoutActivityType)workoutActivityType { Stop(__func__); }
- (NSArray<HKWorkoutEvent *> *)workoutEvents { Stop(__func__); }
- (NSArray<HKWorkoutActivity *> *)workoutActivities { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (HKQuantity *)totalEnergyBurned { Stop(__func__); }
- (HKQuantity *)totalDistance { Stop(__func__); }
- (HKQuantity *)totalSwimmingStrokeCount { Stop(__func__); }
- (HKQuantity *)totalFlightsClimbed { Stop(__func__); }
- (NSDictionary<HKQuantityType *,HKStatistics *> *)allStatistics { Stop(__func__); }
- (nullable HKStatistics *)statisticsForType:(nonnull HKQuantityType *)quantityType { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate duration:(NSTimeInterval)duration totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate duration:(NSTimeInterval)duration totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance totalSwimmingStrokeCount:(nullable HKQuantity *)totalSwimmingStrokeCount device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance totalFlightsClimbed:(nullable HKQuantity *)totalFlightsClimbed device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
@end

@implementation HKWorkoutActivity
- (NSUUID *)UUID { Stop(__func__); }
- (HKWorkoutConfiguration *)workoutConfiguration { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (NSArray<HKWorkoutEvent *> *)workoutEvents { Stop(__func__); }
- (NSDictionary<HKQuantityType *,HKStatistics *> *)allStatistics { Stop(__func__); }
- (nullable HKStatistics *)statisticsForType:(nonnull HKQuantityType *)quantityType { Stop(__func__); }
- (nonnull instancetype)initWithWorkoutConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration startDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKWorkoutBuilder
- (HKDevice *)device { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (HKWorkoutConfiguration *)workoutConfiguration { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (NSArray<HKWorkoutEvent *> *)workoutEvents { Stop(__func__); }
- (NSArray<HKWorkoutActivity *> *)workoutActivities { Stop(__func__); }
- (NSDictionary<HKQuantityType *,HKStatistics *> *)allStatistics { Stop(__func__); }
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore configuration:(nonnull HKWorkoutConfiguration *)configuration device:(nullable HKDevice *)device { Stop(__func__); }
- (void)beginCollectionWithStartDate:(nonnull NSDate *)startDate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)addSamples:(nonnull NSArray<HKSample *> *)samples completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)addWorkoutEvents:(nonnull NSArray<HKWorkoutEvent *> *)workoutEvents completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)addMetadata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)addWorkoutActivity:(nonnull HKWorkoutActivity *)workoutActivity completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)updateActivityWithUUID:(nonnull NSUUID *)UUID endDate:(nonnull NSDate *)endDate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)updateActivityWithUUID:(nonnull NSUUID *)UUID addMedatata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)endCollectionWithEndDate:(nonnull NSDate *)endDate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)finishWorkoutWithCompletion:(nonnull void (^)(HKWorkout * _Nullable_result __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)discardWorkout { Stop(__func__); }
- (NSTimeInterval)elapsedTimeAtDate:(nonnull NSDate *)date { Stop(__func__); }
- (nullable HKStatistics *)statisticsForType:(nonnull HKQuantityType *)quantityType { Stop(__func__); }
- (nullable __kindof HKSeriesBuilder *)seriesBuilderForType:(nonnull HKSeriesType *)seriesType { Stop(__func__); }
@end

@implementation HKWorkoutConfiguration
- (HKWorkoutActivityType)activityType { Stop(__func__); }
- (void)setActivityType:(HKWorkoutActivityType)value { Stop(__func__); }
- (HKWorkoutSessionLocationType)locationType { Stop(__func__); }
- (void)setLocationType:(HKWorkoutSessionLocationType)value { Stop(__func__); }
- (HKWorkoutSwimmingLocationType)swimmingLocationType { Stop(__func__); }
- (void)setSwimmingLocationType:(HKWorkoutSwimmingLocationType)value { Stop(__func__); }
- (HKQuantity *)lapLength { Stop(__func__); }
- (void)setLapLength:(HKQuantity *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKWorkoutEffortRelationship
- (HKWorkout *)workout { Stop(__func__); }
- (HKWorkoutActivity *)activity { Stop(__func__); }
- (NSArray<HKSample *> *)samples { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKWorkoutEffortRelationshipQuery
- (nonnull instancetype)initWithPredicate:(nullable NSPredicate *)predicate anchor:(nullable HKQueryAnchor *)anchor options:(HKWorkoutEffortRelationshipQueryOptions)options resultsHandler:(nonnull void (^)(HKWorkoutEffortRelationshipQuery * _Nonnull __strong, NSArray<HKWorkoutEffortRelationship *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))resultsHandler { Stop(__func__); }
@end

@implementation HKWorkoutEvent
- (HKWorkoutEventType)type { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
- (NSDateInterval *)dateInterval { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutEventWithType:(HKWorkoutEventType)type date:(nonnull NSDate *)date { Stop(__func__); }
+ (nonnull instancetype)workoutEventWithType:(HKWorkoutEventType)type date:(nonnull NSDate *)date metadata:(nonnull NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
+ (nonnull instancetype)workoutEventWithType:(HKWorkoutEventType)type dateInterval:(nonnull NSDateInterval *)dateInterval metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation HKWorkoutRoute
@end

@implementation HKWorkoutRouteBuilder
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore device:(nullable HKDevice *)device { Stop(__func__); }
- (void)insertRouteData:(nonnull NSArray<CLLocation *> *)routeData completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)addMetadata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)finishRouteWithWorkout:(nonnull HKWorkout *)workout metadata:(nullable NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(HKWorkoutRoute * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation HKWorkoutRouteQuery
- (nonnull instancetype)initWithRoute:(nonnull HKWorkoutRoute *)workoutRoute dataHandler:(nonnull void (^)(HKWorkoutRouteQuery * _Nonnull __strong, NSArray<CLLocation *> * _Nullable __strong, BOOL, NSError * _Nullable))dataHandler { Stop(__func__); }
- (nonnull instancetype)initWithRoute:(nonnull HKWorkoutRoute *)workoutRoute dateInterval:(nonnull NSDateInterval *)dateInterval dataHandler:(nonnull void (^)(HKWorkoutRouteQuery * _Nonnull __strong, NSArray<CLLocation *> * _Nullable __strong, BOOL, NSError * _Nullable))dataHandler { Stop(__func__); }
@end

@implementation HKWorkoutSession
- (HKWorkoutActivityType)activityType { Stop(__func__); }
- (HKWorkoutSessionLocationType)locationType { Stop(__func__); }
- (HKWorkoutConfiguration *)workoutConfiguration { Stop(__func__); }
- (id<HKWorkoutSessionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<HKWorkoutSessionDelegate>)value { Stop(__func__); }
- (HKWorkoutSessionState)state { Stop(__func__); }
- (HKWorkoutSessionType)type { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (HKWorkoutActivity *)currentActivity { Stop(__func__); }
- (void)prepare { Stop(__func__); }
- (void)startActivityWithDate:(nullable NSDate *)date { Stop(__func__); }
- (void)stopActivityWithDate:(nullable NSDate *)date { Stop(__func__); }
- (void)end { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)resume { Stop(__func__); }
- (void)beginNewActivityWithConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration date:(nonnull NSDate *)date metadata:(nullable NSDictionary<NSString *,id> *)metadata { Stop(__func__); }
- (void)endCurrentActivityOnDate:(nonnull NSDate *)date { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation HKWorkoutType
@end
