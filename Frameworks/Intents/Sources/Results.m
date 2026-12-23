#import "Values.h"

// What an app makes of the values it is asked for.

@implementation INBooleanResolutionResult

+ (instancetype)successWithResolvedValue:(BOOL)resolvedValue { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedValue)]; }
+ (instancetype)confirmationRequiredWithValueToConfirm:(NSNumber *)valueToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:valueToConfirm]; }
@end

@implementation INCallCapabilityResolutionResult

+ (instancetype)successWithResolvedCallCapability:(INCallCapability)resolvedCallCapability { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedCallCapability)]; }
+ (instancetype)confirmationRequiredWithCallCapabilityToConfirm:(INCallCapability)callCapabilityToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(callCapabilityToConfirm)]; }
@end

@implementation INCallDestinationTypeResolutionResult

+ (instancetype)successWithResolvedCallDestinationType:(INCallDestinationType)resolvedCallDestinationType { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedCallDestinationType)]; }
+ (instancetype)confirmationRequiredWithCallDestinationTypeToConfirm:(INCallDestinationType)callDestinationTypeToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(callDestinationTypeToConfirm)]; }
@end

@implementation INCallRecordResolutionResult

+ (instancetype)successWithResolvedCallRecord:(INCallRecord *)resolvedCallRecord { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedCallRecord]; }
+ (instancetype)disambiguationWithCallRecordsToDisambiguate:(NSArray<INCallRecord *> *)callRecordsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:callRecordsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithCallRecordToConfirm:(INCallRecord *)callRecordToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:callRecordToConfirm]; }
@end

@implementation INCallRecordTypeOptionsResolutionResult

+ (instancetype)successWithResolvedCallRecordTypeOptions:(INCallRecordTypeOptions)resolvedCallRecordTypeOptions { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedCallRecordTypeOptions)]; }
+ (instancetype)confirmationRequiredWithCallRecordTypeOptionsToConfirm:(INCallRecordTypeOptions)callRecordTypeOptionsToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(callRecordTypeOptionsToConfirm)]; }
@end

@implementation INCallRecordTypeResolutionResult

+ (instancetype)successWithResolvedCallRecordType:(INCallRecordType)resolvedCallRecordType { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedCallRecordType)]; }
+ (instancetype)confirmationRequiredWithCallRecordTypeToConfirm:(INCallRecordType)callRecordTypeToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(callRecordTypeToConfirm)]; }
@end

@implementation INCurrencyAmountResolutionResult

+ (instancetype)successWithResolvedCurrencyAmount:(INCurrencyAmount *)resolvedCurrencyAmount { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedCurrencyAmount]; }
+ (instancetype)disambiguationWithCurrencyAmountsToDisambiguate:(NSArray<INCurrencyAmount *> *)currencyAmountsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:currencyAmountsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithCurrencyAmountToConfirm:(INCurrencyAmount *)currencyAmountToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:currencyAmountToConfirm]; }
@end

@implementation INDateComponentsResolutionResult

+ (instancetype)successWithResolvedDateComponents:(NSDateComponents *)resolvedDateComponents { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedDateComponents]; }
+ (instancetype)disambiguationWithDateComponentsToDisambiguate:(NSArray<NSDateComponents *> *)dateComponentsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:dateComponentsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithDateComponentsToConfirm:(NSDateComponents *)dateComponentsToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:dateComponentsToConfirm]; }
@end

@implementation INDoubleResolutionResult

+ (instancetype)successWithResolvedValue:(double)resolvedValue { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedValue)]; }
+ (instancetype)confirmationRequiredWithValueToConfirm:(NSNumber *)valueToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:valueToConfirm]; }
@end

@implementation INEnergyResolutionResult

+ (instancetype)successWithResolvedEnergy:(NSMeasurement<NSUnitEnergy *> *)resolvedEnergy { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedEnergy]; }
+ (instancetype)disambiguationWithEnergyToDisambiguate:(NSArray<NSMeasurement<NSUnitEnergy *> *> *)energyToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:energyToDisambiguate]; }
+ (instancetype)confirmationRequiredWithEnergyToConfirm:(NSMeasurement<NSUnitEnergy *> *)energyToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:energyToConfirm]; }
@end

@implementation INEnumResolutionResult

+ (instancetype)successWithResolvedValue:(NSInteger)resolvedValue { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedValue)]; }
+ (instancetype)confirmationRequiredWithValueToConfirm:(NSInteger)valueToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(valueToConfirm)]; }
@end

@implementation INFileResolutionResult

+ (instancetype)successWithResolvedFile:(INFile *)resolvedFile { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedFile]; }
+ (instancetype)disambiguationWithFilesToDisambiguate:(NSArray<INFile *> *)filesToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:filesToDisambiguate]; }
+ (instancetype)confirmationRequiredWithFileToConfirm:(INFile *)fileToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:fileToConfirm]; }
@end

@implementation INIntegerResolutionResult

+ (instancetype)successWithResolvedValue:(NSInteger)resolvedValue { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedValue)]; }
+ (instancetype)confirmationRequiredWithValueToConfirm:(NSNumber *)valueToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:valueToConfirm]; }
@end

@implementation INLengthResolutionResult

+ (instancetype)successWithResolvedLength:(NSMeasurement<NSUnitLength *> *)resolvedLength { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedLength]; }
+ (instancetype)disambiguationWithLengthsToDisambiguate:(NSArray<NSMeasurement<NSUnitLength *> *> *)lengthsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:lengthsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithLengthToConfirm:(NSMeasurement<NSUnitLength *> *)lengthToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:lengthToConfirm]; }
@end

@implementation INMassResolutionResult

+ (instancetype)successWithResolvedMass:(NSMeasurement<NSUnitMass *> *)resolvedMass { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedMass]; }
+ (instancetype)disambiguationWithMassToDisambiguate:(NSArray<NSMeasurement<NSUnitMass *> *> *)massToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:massToDisambiguate]; }
+ (instancetype)confirmationRequiredWithMassToConfirm:(NSMeasurement<NSUnitMass *> *)massToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:massToConfirm]; }
@end

@implementation INObjectResolutionResult

+ (instancetype)successWithResolvedObject:(INObject *)resolvedObject { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedObject]; }
+ (instancetype)disambiguationWithObjectsToDisambiguate:(NSArray<INObject *> *)objectsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:objectsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithObjectToConfirm:(INObject *)objectToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:objectToConfirm]; }
@end

@implementation INOutgoingMessageTypeResolutionResult

+ (instancetype)successWithResolvedOutgoingMessageType:(INOutgoingMessageType)resolvedOutgoingMessageType { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedOutgoingMessageType)]; }
+ (instancetype)confirmationRequiredWithOutgoingMessageTypeToConfirm:(INOutgoingMessageType)outgoingMessageTypeToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(outgoingMessageTypeToConfirm)]; }
@end

@implementation INPaymentMethodResolutionResult

+ (instancetype)successWithResolvedPaymentMethod:(INPaymentMethod *)resolvedPaymentMethod { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedPaymentMethod]; }
+ (instancetype)disambiguationWithPaymentMethodsToDisambiguate:(NSArray<INPaymentMethod *> *)paymentMethodsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:paymentMethodsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithPaymentMethodToConfirm:(INPaymentMethod *)paymentMethodToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:paymentMethodToConfirm]; }
@end

@implementation INPersonResolutionResult

+ (instancetype)successWithResolvedPerson:(INPerson *)resolvedPerson { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedPerson]; }
+ (instancetype)disambiguationWithPeopleToDisambiguate:(NSArray<INPerson *> *)peopleToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:peopleToDisambiguate]; }
+ (instancetype)confirmationRequiredWithPersonToConfirm:(INPerson *)personToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:personToConfirm]; }
@end

@implementation INPlacemarkResolutionResult

+ (instancetype)successWithResolvedPlacemark:(CLPlacemark *)resolvedPlacemark { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedPlacemark]; }
+ (instancetype)disambiguationWithPlacemarksToDisambiguate:(NSArray<CLPlacemark *> *)placemarksToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:placemarksToDisambiguate]; }
+ (instancetype)confirmationRequiredWithPlacemarkToConfirm:(CLPlacemark *)placemarkToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:placemarkToConfirm]; }
@end

@implementation INSpeedResolutionResult

+ (instancetype)successWithResolvedSpeed:(NSMeasurement<NSUnitSpeed *> *)resolvedSpeed { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedSpeed]; }
+ (instancetype)disambiguationWithSpeedToDisambiguate:(NSArray<NSMeasurement<NSUnitSpeed *> *> *)speedToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:speedToDisambiguate]; }
+ (instancetype)confirmationRequiredWithSpeedToConfirm:(NSMeasurement<NSUnitSpeed *> *)speedToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:speedToConfirm]; }
@end

@implementation INStringResolutionResult

+ (instancetype)successWithResolvedString:(NSString *)resolvedString { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedString]; }
+ (instancetype)disambiguationWithStringsToDisambiguate:(NSArray<NSString *> *)stringsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:stringsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithStringToConfirm:(NSString *)stringToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:stringToConfirm]; }
@end

@implementation INTemperatureResolutionResult

+ (instancetype)successWithResolvedTemperature:(NSMeasurement<NSUnitTemperature *> *)resolvedTemperature { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedTemperature]; }
+ (instancetype)disambiguationWithTemperaturesToDisambiguate:(NSArray<NSMeasurement<NSUnitTemperature *> *> *)temperaturesToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:temperaturesToDisambiguate]; }
+ (instancetype)confirmationRequiredWithTemperatureToConfirm:(NSMeasurement<NSUnitTemperature *> *)temperatureToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:temperatureToConfirm]; }
@end

@implementation INTimeIntervalResolutionResult

+ (instancetype)successWithResolvedTimeInterval:(NSTimeInterval)resolvedTimeInterval { return [[self alloc] initWithOutcome:INOutcomeSuccess value:@(resolvedTimeInterval)]; }
+ (instancetype)confirmationRequiredWithTimeIntervalToConfirm:(NSTimeInterval)timeIntervalToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:@(timeIntervalToConfirm)]; }
@end

@implementation INURLResolutionResult

+ (instancetype)successWithResolvedURL:(NSURL *)resolvedURL { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedURL]; }
+ (instancetype)disambiguationWithURLsToDisambiguate:(NSArray<NSURL *> *)urlsToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:urlsToDisambiguate]; }
+ (instancetype)confirmationRequiredWithURLToConfirm:(NSURL *)urlToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:urlToConfirm]; }
@end

@implementation INVolumeResolutionResult

+ (instancetype)successWithResolvedVolume:(NSMeasurement<NSUnitVolume *> *)resolvedVolume { return [[self alloc] initWithOutcome:INOutcomeSuccess value:resolvedVolume]; }
+ (instancetype)disambiguationWithVolumeToDisambiguate:(NSArray<NSMeasurement<NSUnitVolume *> *> *)volumeToDisambiguate { return [[self alloc] initWithOutcome:INOutcomeDisambiguation value:volumeToDisambiguate]; }
+ (instancetype)confirmationRequiredWithVolumeToConfirm:(NSMeasurement<NSUnitVolume *> *)volumeToConfirm { return [[self alloc] initWithOutcome:INOutcomeConfirmation value:volumeToConfirm]; }
@end
