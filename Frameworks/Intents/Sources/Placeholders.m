// Placeholder bodies for what Intents declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Intents/Intents.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UserNotifications\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Intents: %s is not implemented\n", name);
    abort();
}


@implementation INAirline
- (nonnull instancetype)initWithName:(nullable NSString *)name iataCode:(nullable NSString *)iataCode icaoCode:(nullable NSString *)icaoCode { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)iataCode { Stop(__func__); }
- (NSString *)icaoCode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INAirport
- (nonnull instancetype)initWithName:(nullable NSString *)name iataCode:(nullable NSString *)iataCode icaoCode:(nullable NSString *)icaoCode { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)iataCode { Stop(__func__); }
- (NSString *)icaoCode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INAirportGate
- (nonnull instancetype)initWithAirport:(nonnull INAirport *)airport terminal:(nullable NSString *)terminal gate:(nullable NSString *)gate { Stop(__func__); }
- (INAirport *)airport { Stop(__func__); }
- (NSString *)terminal { Stop(__func__); }
- (NSString *)gate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INAnswerCallIntent
- (nonnull instancetype)initWithAudioRoute:(INCallAudioRoute)audioRoute callIdentifier:(nullable NSString *)callIdentifier { Stop(__func__); }
- (INCallAudioRoute)audioRoute { Stop(__func__); }
- (NSString *)callIdentifier { Stop(__func__); }
@end

@implementation INAnswerCallIntentResponse
- (nonnull instancetype)initWithCode:(INAnswerCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INAnswerCallIntentResponseCode)code { Stop(__func__); }
- (NSArray<INCallRecord *> *)callRecords { Stop(__func__); }
- (void)setCallRecords:(NSArray<INCallRecord *> *)value { Stop(__func__); }
@end

@implementation INBoatReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat boatTrip:(nullable INBoatTrip *)boatTrip { Stop(__func__); }
- (INSeat *)reservedSeat { Stop(__func__); }
- (INBoatTrip *)boatTrip { Stop(__func__); }
@end

@implementation INBoatTrip
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider boatName:(nullable NSString *)boatName boatNumber:(nullable NSString *)boatNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureBoatTerminalLocation:(nonnull CLPlacemark *)departureBoatTerminalLocation arrivalBoatTerminalLocation:(nonnull CLPlacemark *)arrivalBoatTerminalLocation { Stop(__func__); }
- (NSString *)provider { Stop(__func__); }
- (NSString *)boatName { Stop(__func__); }
- (NSString *)boatNumber { Stop(__func__); }
- (INDateComponentsRange *)tripDuration { Stop(__func__); }
- (CLPlacemark *)departureBoatTerminalLocation { Stop(__func__); }
- (CLPlacemark *)arrivalBoatTerminalLocation { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INBooleanResolutionResult
+ (nonnull instancetype)successWithResolvedValue:(BOOL)resolvedValue { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(nullable NSNumber *)valueToConfirm { Stop(__func__); }
@end

@implementation INBusReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat busTrip:(nullable INBusTrip *)busTrip { Stop(__func__); }
- (INSeat *)reservedSeat { Stop(__func__); }
- (INBusTrip *)busTrip { Stop(__func__); }
@end

@implementation INBusTrip
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider busName:(nullable NSString *)busName busNumber:(nullable NSString *)busNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureBusStopLocation:(nonnull CLPlacemark *)departureBusStopLocation departurePlatform:(nullable NSString *)departurePlatform arrivalBusStopLocation:(nonnull CLPlacemark *)arrivalBusStopLocation arrivalPlatform:(nullable NSString *)arrivalPlatform { Stop(__func__); }
- (NSString *)provider { Stop(__func__); }
- (NSString *)busName { Stop(__func__); }
- (NSString *)busNumber { Stop(__func__); }
- (INDateComponentsRange *)tripDuration { Stop(__func__); }
- (CLPlacemark *)departureBusStopLocation { Stop(__func__); }
- (NSString *)departurePlatform { Stop(__func__); }
- (CLPlacemark *)arrivalBusStopLocation { Stop(__func__); }
- (NSString *)arrivalPlatform { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INCallCapabilityResolutionResult
+ (nonnull instancetype)successWithResolvedCallCapability:(INCallCapability)resolvedCallCapability { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithCallCapabilityToConfirm:(INCallCapability)callCapabilityToConfirm { Stop(__func__); }
@end

@implementation INCallDestinationTypeResolutionResult
+ (nonnull instancetype)successWithResolvedCallDestinationType:(INCallDestinationType)resolvedCallDestinationType { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithCallDestinationTypeToConfirm:(INCallDestinationType)callDestinationTypeToConfirm { Stop(__func__); }
@end

@implementation INCallGroup
- (nonnull instancetype)initWithGroupName:(nullable NSString *)groupName groupId:(nullable NSString *)groupId { Stop(__func__); }
- (NSString *)groupName { Stop(__func__); }
- (NSString *)groupId { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INCallRecord
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen participants:(nullable NSArray<INPerson *> *)participants numberOfCalls:(nullable NSNumber *)numberOfCalls isCallerIdBlocked:(nullable NSNumber *)isCallerIdBlocked { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen numberOfCalls:(nullable NSNumber *)numberOfCalls { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSDate *)dateCreated { Stop(__func__); }
- (INCallRecordType)callRecordType { Stop(__func__); }
- (NSNumber *)callDuration { Stop(__func__); }
- (NSNumber *)unseen { Stop(__func__); }
- (INCallCapability)callCapability { Stop(__func__); }
- (NSNumber *)numberOfCalls { Stop(__func__); }
- (NSNumber *)isCallerIdBlocked { Stop(__func__); }
- (NSArray<INPerson *> *)participants { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated caller:(nullable INPerson *)caller callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated caller:(nullable INPerson *)caller callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen numberOfCalls:(nullable NSNumber *)numberOfCalls { Stop(__func__); }
- (INPerson *)caller { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INCallRecordFilter
- (nonnull instancetype)initWithParticipants:(nullable NSArray<INPerson *> *)participants callTypes:(INCallRecordTypeOptions)callTypes callCapability:(INCallCapability)callCapability { Stop(__func__); }
- (NSArray<INPerson *> *)participants { Stop(__func__); }
- (INCallRecordTypeOptions)callTypes { Stop(__func__); }
- (INCallCapability)callCapability { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INCallRecordResolutionResult
+ (nonnull instancetype)successWithResolvedCallRecord:(nonnull INCallRecord *)resolvedCallRecord { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithCallRecordsToDisambiguate:(nonnull NSArray<INCallRecord *> *)callRecordsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithCallRecordToConfirm:(nullable INCallRecord *)callRecordToConfirm { Stop(__func__); }
@end

@implementation INCallRecordTypeOptionsResolutionResult
+ (nonnull instancetype)successWithResolvedCallRecordTypeOptions:(INCallRecordTypeOptions)resolvedCallRecordTypeOptions { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithCallRecordTypeOptionsToConfirm:(INCallRecordTypeOptions)callRecordTypeOptionsToConfirm { Stop(__func__); }
@end

@implementation INCallRecordTypeResolutionResult
+ (nonnull instancetype)successWithResolvedCallRecordType:(INCallRecordType)resolvedCallRecordType { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithCallRecordTypeToConfirm:(INCallRecordType)callRecordTypeToConfirm { Stop(__func__); }
@end

@implementation INCurrencyAmount
- (nonnull instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount currencyCode:(nonnull NSString *)currencyCode { Stop(__func__); }
- (NSDecimalNumber *)amount { Stop(__func__); }
- (NSString *)currencyCode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INCurrencyAmountResolutionResult
+ (nonnull instancetype)successWithResolvedCurrencyAmount:(nonnull INCurrencyAmount *)resolvedCurrencyAmount { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithCurrencyAmountsToDisambiguate:(nonnull NSArray<INCurrencyAmount *> *)currencyAmountsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithCurrencyAmountToConfirm:(nullable INCurrencyAmount *)currencyAmountToConfirm { Stop(__func__); }
@end

@implementation INDateComponentsRange
- (nonnull instancetype)initWithStartDateComponents:(nullable NSDateComponents *)startDateComponents endDateComponents:(nullable NSDateComponents *)endDateComponents { Stop(__func__); }
- (nonnull instancetype)initWithStartDateComponents:(nullable NSDateComponents *)startDateComponents endDateComponents:(nullable NSDateComponents *)endDateComponents recurrenceRule:(nullable id)recurrenceRule { Stop(__func__); }
- (NSDateComponents *)startDateComponents { Stop(__func__); }
- (NSDateComponents *)endDateComponents { Stop(__func__); }
- (id)recurrenceRule { Stop(__func__); }
- (nonnull instancetype)initWithEKRecurrenceRule:(nonnull EKRecurrenceRule *)recurrenceRule { Stop(__func__); }
- (nullable EKRecurrenceRule *)EKRecurrenceRule { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INDateComponentsResolutionResult
+ (nonnull instancetype)successWithResolvedDateComponents:(nonnull NSDateComponents *)resolvedDateComponents { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithDateComponentsToDisambiguate:(nonnull NSArray<NSDateComponents *> *)dateComponentsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithDateComponentsToConfirm:(nullable NSDateComponents *)dateComponentsToConfirm { Stop(__func__); }
@end

@implementation INDoubleResolutionResult
+ (nonnull instancetype)successWithResolvedValue:(double)resolvedValue { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(nullable NSNumber *)valueToConfirm { Stop(__func__); }
@end

@implementation INEditMessageIntent
- (nonnull instancetype)initWithMessageIdentifier:(nullable NSString *)messageIdentifier editedContent:(nullable NSString *)editedContent { Stop(__func__); }
- (NSString *)messageIdentifier { Stop(__func__); }
- (NSString *)editedContent { Stop(__func__); }
@end

@implementation INEditMessageIntentResponse
- (nonnull instancetype)initWithCode:(INEditMessageIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INEditMessageIntentResponseCode)code { Stop(__func__); }
@end

@implementation INEnergyResolutionResult
+ (nonnull instancetype)successWithResolvedEnergy:(nonnull NSMeasurement<NSUnitEnergy *> *)resolvedEnergy { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithEnergyToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitEnergy *> *> *)energyToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithEnergyToConfirm:(nullable NSMeasurement<NSUnitEnergy *> *)energyToConfirm { Stop(__func__); }
@end

@implementation INEnumResolutionResult
+ (nonnull instancetype)successWithResolvedValue:(NSInteger)resolvedValue { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(NSInteger)valueToConfirm { Stop(__func__); }
@end

@implementation INExtension
- (nullable id)handlerForIntent:(nonnull INIntent *)intent { Stop(__func__); }
@end

@implementation INFile
+ (nonnull INFile *)fileWithData:(nonnull NSData *)data filename:(nonnull NSString *)filename typeIdentifier:(nullable NSString *)typeIdentifier { Stop(__func__); }
+ (nonnull INFile *)fileWithFileURL:(nonnull NSURL *)fileURL filename:(nullable NSString *)filename typeIdentifier:(nullable NSString *)typeIdentifier { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (NSString *)filename { Stop(__func__); }
- (void)setFilename:(NSString *)value { Stop(__func__); }
- (NSString *)typeIdentifier { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
- (BOOL)removedOnCompletion { Stop(__func__); }
- (void)setRemovedOnCompletion:(BOOL)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INFileResolutionResult
+ (nonnull instancetype)successWithResolvedFile:(nonnull INFile *)resolvedFile { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithFilesToDisambiguate:(nonnull NSArray<INFile *> *)filesToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithFileToConfirm:(nullable INFile *)fileToConfirm { Stop(__func__); }
@end

@implementation INFlight
- (nonnull instancetype)initWithAirline:(nonnull INAirline *)airline flightNumber:(nonnull NSString *)flightNumber boardingTime:(nullable INDateComponentsRange *)boardingTime flightDuration:(nonnull INDateComponentsRange *)flightDuration departureAirportGate:(nonnull INAirportGate *)departureAirportGate arrivalAirportGate:(nonnull INAirportGate *)arrivalAirportGate { Stop(__func__); }
- (INAirline *)airline { Stop(__func__); }
- (NSString *)flightNumber { Stop(__func__); }
- (INDateComponentsRange *)boardingTime { Stop(__func__); }
- (INDateComponentsRange *)flightDuration { Stop(__func__); }
- (INAirportGate *)departureAirportGate { Stop(__func__); }
- (INAirportGate *)arrivalAirportGate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INFlightReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat flight:(nonnull INFlight *)flight { Stop(__func__); }
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservedSeat:(nullable INSeat *)reservedSeat flight:(nonnull INFlight *)flight { Stop(__func__); }
- (INSeat *)reservedSeat { Stop(__func__); }
- (INFlight *)flight { Stop(__func__); }
@end

@implementation INFocusStatus
- (nonnull instancetype)initWithIsFocused:(nullable NSNumber *)isFocused { Stop(__func__); }
- (NSNumber *)isFocused { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INFocusStatusCenter
+ (INFocusStatusCenter *)defaultCenter { Stop(__func__); }
- (INFocusStatus *)focusStatus { Stop(__func__); }
- (INFocusStatusAuthorizationStatus)authorizationStatus { Stop(__func__); }
- (void)requestAuthorizationWithCompletionHandler:(void (^ _Nullable)(INFocusStatusAuthorizationStatus))completionHandler { Stop(__func__); }
@end

@implementation INGetReservationDetailsIntent
- (nonnull instancetype)initWithReservationContainerReference:(nullable INSpeakableString *)reservationContainerReference reservationItemReferences:(nullable NSArray<INSpeakableString *> *)reservationItemReferences { Stop(__func__); }
- (INSpeakableString *)reservationContainerReference { Stop(__func__); }
- (NSArray<INSpeakableString *> *)reservationItemReferences { Stop(__func__); }
@end

@implementation INGetReservationDetailsIntentResponse
- (nonnull instancetype)initWithCode:(INGetReservationDetailsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INGetReservationDetailsIntentResponseCode)code { Stop(__func__); }
- (NSArray<INReservation *> *)reservations { Stop(__func__); }
- (void)setReservations:(NSArray<INReservation *> *)value { Stop(__func__); }
@end

@implementation INHangUpCallIntent
- (nonnull instancetype)initWithCallIdentifier:(nullable NSString *)callIdentifier { Stop(__func__); }
- (NSString *)callIdentifier { Stop(__func__); }
@end

@implementation INHangUpCallIntentResponse
- (nonnull instancetype)initWithCode:(INHangUpCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INHangUpCallIntentResponseCode)code { Stop(__func__); }
@end

@implementation INImage
+ (nonnull instancetype)imageNamed:(nonnull NSString *)name { Stop(__func__); }
+ (nonnull instancetype)imageWithImageData:(nonnull NSData *)imageData { Stop(__func__); }
+ (nullable instancetype)imageWithURL:(nonnull NSURL *)URL { Stop(__func__); }
+ (nullable instancetype)imageWithURL:(nonnull NSURL *)URL width:(double)width height:(double)height { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INIntegerResolutionResult
+ (nonnull instancetype)successWithResolvedValue:(NSInteger)resolvedValue { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(nullable NSNumber *)valueToConfirm { Stop(__func__); }
@end

@implementation INIntent
- (NSString *)identifier { Stop(__func__); }
- (NSString *)intentDescription { Stop(__func__); }
- (NSString *)suggestedInvocationPhrase { Stop(__func__); }
- (void)setSuggestedInvocationPhrase:(NSString *)value { Stop(__func__); }
- (INIntentDonationMetadata *)donationMetadata { Stop(__func__); }
- (void)setDonationMetadata:(INIntentDonationMetadata *)value { Stop(__func__); }
- (void)setImage:(INImage * _Nullable)image forParameterNamed:(nonnull NSString *)parameterName { Stop(__func__); }
- (INImage * _Nullable)imageForParameterNamed:(nonnull NSString *)parameterName { Stop(__func__); }
- (INImage * _Nullable)keyImage { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INIntentDonationMetadata
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INIntentResolutionResult
+ (nonnull instancetype)needsValue { Stop(__func__); }
+ (nonnull instancetype)notRequired { Stop(__func__); }
+ (nonnull instancetype)unsupported { Stop(__func__); }
+ (nonnull instancetype)unsupportedWithReason:(NSInteger)reason { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithItemToConfirm:(nonnull id)itemToConfirm forReason:(NSInteger)reason { Stop(__func__); }
@end

@implementation INIntentResponse
- (NSUserActivity *)userActivity { Stop(__func__); }
- (void)setUserActivity:(NSUserActivity *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INInteraction
- (nonnull instancetype)initWithIntent:(nonnull INIntent *)intent response:(nullable INIntentResponse *)response { Stop(__func__); }
- (void)donateInteractionWithCompletion:(void (^ _Nullable)(NSError * _Nullable))completion { Stop(__func__); }
+ (void)deleteAllInteractionsWithCompletion:(void (^ _Nullable)(NSError * _Nullable))completion { Stop(__func__); }
+ (void)deleteInteractionsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completion:(void (^ _Nullable)(NSError * _Nullable))completion { Stop(__func__); }
+ (void)deleteInteractionsWithGroupIdentifier:(nonnull NSString *)groupIdentifier completion:(void (^ _Nullable)(NSError * _Nullable))completion { Stop(__func__); }
- (INIntent *)intent { Stop(__func__); }
- (INIntentResponse *)intentResponse { Stop(__func__); }
- (INIntentHandlingStatus)intentHandlingStatus { Stop(__func__); }
- (INInteractionDirection)direction { Stop(__func__); }
- (void)setDirection:(INInteractionDirection)value { Stop(__func__); }
- (NSDateInterval *)dateInterval { Stop(__func__); }
- (void)setDateInterval:(NSDateInterval *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)groupIdentifier { Stop(__func__); }
- (void)setGroupIdentifier:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation INLengthResolutionResult
+ (nonnull instancetype)successWithResolvedLength:(nonnull NSMeasurement<NSUnitLength *> *)resolvedLength { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithLengthsToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitLength *> *> *)lengthsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithLengthToConfirm:(nullable NSMeasurement<NSUnitLength *> *)lengthToConfirm { Stop(__func__); }
@end

@implementation INLodgingReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL lodgingBusinessLocation:(nonnull CLPlacemark *)lodgingBusinessLocation reservationDuration:(nonnull INDateComponentsRange *)reservationDuration numberOfAdults:(nullable NSNumber *)numberOfAdults numberOfChildren:(nullable NSNumber *)numberOfChildren { Stop(__func__); }
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions lodgingBusinessLocation:(nonnull CLPlacemark *)lodgingBusinessLocation reservationDuration:(nonnull INDateComponentsRange *)reservationDuration numberOfAdults:(nullable NSNumber *)numberOfAdults numberOfChildren:(nullable NSNumber *)numberOfChildren { Stop(__func__); }
- (CLPlacemark *)lodgingBusinessLocation { Stop(__func__); }
- (INDateComponentsRange *)reservationDuration { Stop(__func__); }
- (NSNumber *)numberOfAdults { Stop(__func__); }
- (NSNumber *)numberOfChildren { Stop(__func__); }
@end

@implementation INMassResolutionResult
+ (nonnull instancetype)successWithResolvedMass:(nonnull NSMeasurement<NSUnitMass *> *)resolvedMass { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithMassToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitMass *> *> *)massToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithMassToConfirm:(nullable NSMeasurement<NSUnitMass *> *)massToConfirm { Stop(__func__); }
@end

@implementation INMessageLinkMetadata
- (nonnull instancetype)initWithSiteName:(nullable NSString *)siteName summary:(nullable NSString *)summary title:(nullable NSString *)title openGraphType:(nullable NSString *)openGraphType linkURL:(nullable NSURL *)linkURL { Stop(__func__); }
- (NSString *)siteName { Stop(__func__); }
- (void)setSiteName:(NSString *)value { Stop(__func__); }
- (NSString *)summary { Stop(__func__); }
- (void)setSummary:(NSString *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)openGraphType { Stop(__func__); }
- (void)setOpenGraphType:(NSString *)value { Stop(__func__); }
- (NSURL *)linkURL { Stop(__func__); }
- (void)setLinkURL:(NSURL *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INMessageReaction
- (nonnull instancetype)initWithReactionType:(INMessageReactionType)reactionType reactionDescription:(nullable NSString *)reactionDescription emoji:(nullable NSString *)emoji { Stop(__func__); }
- (INMessageReactionType)reactionType { Stop(__func__); }
- (NSString *)reactionDescription { Stop(__func__); }
- (NSString *)emoji { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INObject
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString pronunciationHint:(nullable NSString *)pronunciationHint { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString subtitleString:(nullable NSString *)subtitleString displayImage:(nullable INImage *)displayImage { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString pronunciationHint:(nullable NSString *)pronunciationHint subtitleString:(nullable NSString *)subtitleString displayImage:(nullable INImage *)displayImage { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)displayString { Stop(__func__); }
- (NSString *)pronunciationHint { Stop(__func__); }
- (NSString *)subtitleString { Stop(__func__); }
- (void)setSubtitleString:(NSString *)value { Stop(__func__); }
- (INImage *)displayImage { Stop(__func__); }
- (void)setDisplayImage:(INImage *)value { Stop(__func__); }
- (NSArray<INSpeakableString *> *)alternativeSpeakableMatches { Stop(__func__); }
- (void)setAlternativeSpeakableMatches:(NSArray<INSpeakableString *> *)value { Stop(__func__); }
- (NSString *)spokenPhrase { Stop(__func__); }
- (NSString *)vocabularyIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INObjectCollection
- (NSArray<INObjectSection<id> *> *)sections { Stop(__func__); }
- (NSArray<id> *)allItems { Stop(__func__); }
- (BOOL)usesIndexedCollation { Stop(__func__); }
- (void)setUsesIndexedCollation:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithSections:(nonnull NSArray<INObjectSection<id> *> *)sections { Stop(__func__); }
- (nonnull instancetype)initWithItems:(nonnull NSArray<id> *)items { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INObjectResolutionResult
+ (nonnull instancetype)successWithResolvedObject:(nonnull INObject *)resolvedObject { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithObjectsToDisambiguate:(nonnull NSArray<INObject *> *)objectsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithObjectToConfirm:(nullable INObject *)objectToConfirm { Stop(__func__); }
@end

@implementation INObjectSection
- (NSString *)title { Stop(__func__); }
- (NSArray<id> *)items { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nullable NSString *)title items:(nonnull NSArray<id> *)items { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INOutgoingMessageTypeResolutionResult
+ (nonnull instancetype)successWithResolvedOutgoingMessageType:(INOutgoingMessageType)resolvedOutgoingMessageType { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithOutgoingMessageTypeToConfirm:(INOutgoingMessageType)outgoingMessageTypeToConfirm { Stop(__func__); }
@end

@implementation INPaymentMethod
- (nonnull instancetype)initWithType:(INPaymentMethodType)type name:(nullable NSString *)name identificationHint:(nullable NSString *)identificationHint icon:(nullable INImage *)icon { Stop(__func__); }
- (INPaymentMethodType)type { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (INImage *)icon { Stop(__func__); }
- (NSString *)identificationHint { Stop(__func__); }
+ (nonnull instancetype)applePayPaymentMethod { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INPaymentMethodResolutionResult
+ (nonnull instancetype)successWithResolvedPaymentMethod:(nonnull INPaymentMethod *)resolvedPaymentMethod { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithPaymentMethodsToDisambiguate:(nonnull NSArray<INPaymentMethod *> *)paymentMethodsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithPaymentMethodToConfirm:(nullable INPaymentMethod *)paymentMethodToConfirm { Stop(__func__); }
@end

@implementation INPerson
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier relationship:(nullable INPersonRelationship)relationship { Stop(__func__); }
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isMe:(BOOL)isMe { Stop(__func__); }
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isMe:(BOOL)isMe suggestionType:(INPersonSuggestionType)suggestionType { Stop(__func__); }
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isContactSuggestion:(BOOL)isContactSuggestion suggestionType:(INPersonSuggestionType)suggestionType { Stop(__func__); }
- (INPersonHandle *)personHandle { Stop(__func__); }
- (NSPersonNameComponents *)nameComponents { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (INImage *)image { Stop(__func__); }
- (NSString *)contactIdentifier { Stop(__func__); }
- (NSString *)customIdentifier { Stop(__func__); }
- (INPersonRelationship)relationship { Stop(__func__); }
- (BOOL)isContactSuggestion { Stop(__func__); }
- (BOOL)isMe { Stop(__func__); }
- (NSArray<INPersonHandle *> *)aliases { Stop(__func__); }
- (INPersonSuggestionType)suggestionType { Stop(__func__); }
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier aliases:(nullable NSArray<INPersonHandle *> *)aliases suggestionType:(INPersonSuggestionType)suggestionType { Stop(__func__); }
- (NSString *)handle { Stop(__func__); }
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle nameComponents:(nonnull NSPersonNameComponents *)nameComponents contactIdentifier:(nullable NSString *)contactIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle displayName:(nullable NSString *)displayName contactIdentifier:(nullable NSString *)contactIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSString *)spokenPhrase { Stop(__func__); }
- (NSString *)pronunciationHint { Stop(__func__); }
- (NSString *)vocabularyIdentifier { Stop(__func__); }
- (NSArray<id<INSpeakable>> *)alternativeSpeakableMatches { Stop(__func__); }
@end

@implementation INPersonHandle
- (NSString *)value { Stop(__func__); }
- (INPersonHandleType)type { Stop(__func__); }
- (INPersonHandleLabel)label { Stop(__func__); }
- (nonnull instancetype)initWithValue:(nullable NSString *)value type:(INPersonHandleType)type label:(nullable INPersonHandleLabel)label { Stop(__func__); }
- (nonnull instancetype)initWithValue:(nullable NSString *)value type:(INPersonHandleType)type { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INPersonResolutionResult
+ (nonnull instancetype)successWithResolvedPerson:(nonnull INPerson *)resolvedPerson { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithPeopleToDisambiguate:(nonnull NSArray<INPerson *> *)peopleToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithPersonToConfirm:(nullable INPerson *)personToConfirm { Stop(__func__); }
@end

@implementation INPlacemarkResolutionResult
+ (nonnull instancetype)successWithResolvedPlacemark:(nonnull CLPlacemark *)resolvedPlacemark { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithPlacemarksToDisambiguate:(nonnull NSArray<CLPlacemark *> *)placemarksToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithPlacemarkToConfirm:(nullable CLPlacemark *)placemarkToConfirm { Stop(__func__); }
@end

@implementation INRentalCar
- (nonnull instancetype)initWithRentalCompanyName:(nonnull NSString *)rentalCompanyName type:(nullable NSString *)type make:(nullable NSString *)make model:(nullable NSString *)model rentalCarDescription:(nullable NSString *)rentalCarDescription { Stop(__func__); }
- (NSString *)rentalCompanyName { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (NSString *)make { Stop(__func__); }
- (NSString *)model { Stop(__func__); }
- (NSString *)rentalCarDescription { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INRentalCarReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL rentalCar:(nonnull INRentalCar *)rentalCar rentalDuration:(nonnull INDateComponentsRange *)rentalDuration pickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation { Stop(__func__); }
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions rentalCar:(nonnull INRentalCar *)rentalCar rentalDuration:(nonnull INDateComponentsRange *)rentalDuration pickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation { Stop(__func__); }
- (INRentalCar *)rentalCar { Stop(__func__); }
- (INDateComponentsRange *)rentalDuration { Stop(__func__); }
- (CLPlacemark *)pickupLocation { Stop(__func__); }
- (CLPlacemark *)dropOffLocation { Stop(__func__); }
@end

@implementation INReservation
- (INSpeakableString *)itemReference { Stop(__func__); }
- (NSString *)reservationNumber { Stop(__func__); }
- (NSDate *)bookingTime { Stop(__func__); }
- (INReservationStatus)reservationStatus { Stop(__func__); }
- (NSString *)reservationHolderName { Stop(__func__); }
- (NSArray<INReservationAction *> *)actions { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INReservationAction
- (nonnull instancetype)initWithType:(INReservationActionType)type validDuration:(nonnull INDateComponentsRange *)validDuration userActivity:(nonnull NSUserActivity *)userActivity { Stop(__func__); }
- (INReservationActionType)type { Stop(__func__); }
- (INDateComponentsRange *)validDuration { Stop(__func__); }
- (NSUserActivity *)userActivity { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INRestaurantReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservationDuration:(nonnull INDateComponentsRange *)reservationDuration partySize:(nullable NSNumber *)partySize restaurantLocation:(nonnull CLPlacemark *)restaurantLocation { Stop(__func__); }
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservationDuration:(nonnull INDateComponentsRange *)reservationDuration partySize:(nullable NSNumber *)partySize restaurantLocation:(nonnull CLPlacemark *)restaurantLocation { Stop(__func__); }
- (INDateComponentsRange *)reservationDuration { Stop(__func__); }
- (NSNumber *)partySize { Stop(__func__); }
- (CLPlacemark *)restaurantLocation { Stop(__func__); }
@end

@implementation INSeat
- (nonnull instancetype)initWithSeatSection:(nullable NSString *)seatSection seatRow:(nullable NSString *)seatRow seatNumber:(nullable NSString *)seatNumber seatingType:(nullable NSString *)seatingType { Stop(__func__); }
- (NSString *)seatSection { Stop(__func__); }
- (NSString *)seatRow { Stop(__func__); }
- (NSString *)seatNumber { Stop(__func__); }
- (NSString *)seatingType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INSendMessageAttachment
+ (nonnull INSendMessageAttachment *)attachmentWithAudioMessageFile:(nonnull INFile *)audioMessageFile { Stop(__func__); }
- (INFile *)audioMessageFile { Stop(__func__); }
@end

@implementation INSendMessageIntent
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender attachments:(nullable NSArray<INSendMessageAttachment *> *)attachments { Stop(__func__); }
- (NSArray<INPerson *> *)recipients { Stop(__func__); }
- (INOutgoingMessageType)outgoingMessageType { Stop(__func__); }
- (NSString *)content { Stop(__func__); }
- (INSpeakableString *)speakableGroupName { Stop(__func__); }
- (NSString *)conversationIdentifier { Stop(__func__); }
- (NSString *)serviceName { Stop(__func__); }
- (INPerson *)sender { Stop(__func__); }
- (NSArray<INSendMessageAttachment *> *)attachments { Stop(__func__); }
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients content:(nullable NSString *)content groupName:(nullable NSString *)groupName serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender { Stop(__func__); }
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender { Stop(__func__); }
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender { Stop(__func__); }
- (NSString *)groupName { Stop(__func__); }
@end

@implementation INSendMessageIntentDonationMetadata
- (BOOL)mentionsCurrentUser { Stop(__func__); }
- (void)setMentionsCurrentUser:(BOOL)value { Stop(__func__); }
- (BOOL)isReplyToCurrentUser { Stop(__func__); }
- (void)setReplyToCurrentUser:(BOOL)value { Stop(__func__); }
- (BOOL)notifyRecipientAnyway { Stop(__func__); }
- (void)setNotifyRecipientAnyway:(BOOL)value { Stop(__func__); }
- (NSUInteger)recipientCount { Stop(__func__); }
- (void)setRecipientCount:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation INSendMessageIntentResponse
- (nonnull instancetype)initWithCode:(INSendMessageIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INSendMessageIntentResponseCode)code { Stop(__func__); }
- (NSArray<id> *)sentMessages { Stop(__func__); }
- (void)setSentMessages:(NSArray<id> *)value { Stop(__func__); }
@end

@implementation INSendMessageRecipientResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INSendMessageRecipientUnsupportedReason)reason { Stop(__func__); }
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult { Stop(__func__); }
@end

@implementation INShareFocusStatusIntent
- (nonnull instancetype)initWithFocusStatus:(nullable INFocusStatus *)focusStatus { Stop(__func__); }
- (INFocusStatus *)focusStatus { Stop(__func__); }
@end

@implementation INShareFocusStatusIntentResponse
- (nonnull instancetype)initWithCode:(INShareFocusStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INShareFocusStatusIntentResponseCode)code { Stop(__func__); }
@end

@implementation INShortcut
- (INIntent *)intent { Stop(__func__); }
- (NSUserActivity *)userActivity { Stop(__func__); }
- (nullable instancetype)initWithIntent:(nonnull INIntent *)intent { Stop(__func__); }
- (nonnull instancetype)initWithUserActivity:(nonnull NSUserActivity *)userActivity { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation INSpeakableString
- (nonnull instancetype)initWithVocabularyIdentifier:(nonnull NSString *)vocabularyIdentifier spokenPhrase:(nonnull NSString *)spokenPhrase pronunciationHint:(nullable NSString *)pronunciationHint { Stop(__func__); }
- (nonnull instancetype)initWithSpokenPhrase:(nonnull NSString *)spokenPhrase { Stop(__func__); }
- (NSString *)spokenPhrase { Stop(__func__); }
- (NSString *)pronunciationHint { Stop(__func__); }
- (NSString *)vocabularyIdentifier { Stop(__func__); }
- (NSArray<id<INSpeakable>> *)alternativeSpeakableMatches { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INSpeedResolutionResult
+ (nonnull instancetype)successWithResolvedSpeed:(nonnull NSMeasurement<NSUnitSpeed *> *)resolvedSpeed { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithSpeedToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitSpeed *> *> *)speedToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithSpeedToConfirm:(nullable NSMeasurement<NSUnitSpeed *> *)speedToConfirm { Stop(__func__); }
@end

@implementation INStartCallCallRecordToCallBackResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INStartCallCallRecordToCallBackUnsupportedReason)reason { Stop(__func__); }
- (nonnull instancetype)initWithCallRecordResolutionResult:(nonnull INCallRecordResolutionResult *)callRecordResolutionResult { Stop(__func__); }
@end

@implementation INStartCallIntent
- (nonnull instancetype)initWithCallRecordFilter:(nullable INCallRecordFilter *)callRecordFilter callRecordToCallBack:(nullable INCallRecord *)callRecordToCallBack audioRoute:(INCallAudioRoute)audioRoute destinationType:(INCallDestinationType)destinationType contacts:(nullable NSArray<INPerson *> *)contacts callCapability:(INCallCapability)callCapability { Stop(__func__); }
- (INCallRecordFilter *)callRecordFilter { Stop(__func__); }
- (INCallRecord *)callRecordToCallBack { Stop(__func__); }
- (INCallAudioRoute)audioRoute { Stop(__func__); }
- (INCallDestinationType)destinationType { Stop(__func__); }
- (NSArray<INPerson *> *)contacts { Stop(__func__); }
- (INCallCapability)callCapability { Stop(__func__); }
@end

@implementation INSticker
- (nonnull instancetype)initWithType:(INStickerType)type emoji:(nullable NSString *)emoji { Stop(__func__); }
- (INStickerType)type { Stop(__func__); }
- (NSString *)emoji { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INStringResolutionResult
+ (nonnull instancetype)successWithResolvedString:(nonnull NSString *)resolvedString { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithStringsToDisambiguate:(nonnull NSArray<NSString *> *)stringsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithStringToConfirm:(nullable NSString *)stringToConfirm { Stop(__func__); }
@end

@implementation INTemperatureResolutionResult
+ (nonnull instancetype)successWithResolvedTemperature:(nonnull NSMeasurement<NSUnitTemperature *> *)resolvedTemperature { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithTemperaturesToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitTemperature *> *> *)temperaturesToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithTemperatureToConfirm:(nullable NSMeasurement<NSUnitTemperature *> *)temperatureToConfirm { Stop(__func__); }
@end

@implementation INTicketedEvent
- (nonnull instancetype)initWithCategory:(INTicketedEventCategory)category name:(nonnull NSString *)name eventDuration:(nonnull INDateComponentsRange *)eventDuration location:(nullable CLPlacemark *)location { Stop(__func__); }
- (INTicketedEventCategory)category { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (INDateComponentsRange *)eventDuration { Stop(__func__); }
- (CLPlacemark *)location { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INTicketedEventReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat event:(nonnull INTicketedEvent *)event { Stop(__func__); }
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservedSeat:(nullable INSeat *)reservedSeat event:(nonnull INTicketedEvent *)event { Stop(__func__); }
- (INTicketedEvent *)event { Stop(__func__); }
- (INSeat *)reservedSeat { Stop(__func__); }
@end

@implementation INTimeIntervalResolutionResult
+ (nonnull instancetype)successWithResolvedTimeInterval:(NSTimeInterval)resolvedTimeInterval { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithTimeIntervalToConfirm:(NSTimeInterval)timeIntervalToConfirm { Stop(__func__); }
@end

@implementation INTrainReservation
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat trainTrip:(nonnull INTrainTrip *)trainTrip { Stop(__func__); }
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservedSeat:(nullable INSeat *)reservedSeat trainTrip:(nonnull INTrainTrip *)trainTrip { Stop(__func__); }
- (INSeat *)reservedSeat { Stop(__func__); }
- (INTrainTrip *)trainTrip { Stop(__func__); }
@end

@implementation INTrainTrip
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider trainName:(nullable NSString *)trainName trainNumber:(nullable NSString *)trainNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureStationLocation:(nonnull CLPlacemark *)departureStationLocation departurePlatform:(nullable NSString *)departurePlatform arrivalStationLocation:(nonnull CLPlacemark *)arrivalStationLocation arrivalPlatform:(nullable NSString *)arrivalPlatform { Stop(__func__); }
- (NSString *)provider { Stop(__func__); }
- (NSString *)trainName { Stop(__func__); }
- (NSString *)trainNumber { Stop(__func__); }
- (INDateComponentsRange *)tripDuration { Stop(__func__); }
- (CLPlacemark *)departureStationLocation { Stop(__func__); }
- (NSString *)departurePlatform { Stop(__func__); }
- (CLPlacemark *)arrivalStationLocation { Stop(__func__); }
- (NSString *)arrivalPlatform { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation INURLResolutionResult
+ (nonnull instancetype)successWithResolvedURL:(nonnull NSURL *)resolvedURL { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithURLsToDisambiguate:(nonnull NSArray<NSURL *> *)urlsToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithURLToConfirm:(nullable NSURL *)urlToConfirm { Stop(__func__); }
@end

@implementation INUnsendMessagesIntent
- (nonnull instancetype)initWithMessageIdentifiers:(nullable NSArray<NSString *> *)messageIdentifiers { Stop(__func__); }
- (NSArray<NSString *> *)messageIdentifiers { Stop(__func__); }
@end

@implementation INUnsendMessagesIntentResponse
- (nonnull instancetype)initWithCode:(INUnsendMessagesIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity { Stop(__func__); }
- (INUnsendMessagesIntentResponseCode)code { Stop(__func__); }
@end

@implementation INVoiceShortcut
- (NSUUID *)identifier { Stop(__func__); }
- (NSString *)invocationPhrase { Stop(__func__); }
- (INShortcut *)shortcut { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation INVoiceShortcutCenter
+ (INVoiceShortcutCenter *)sharedCenter { Stop(__func__); }
- (void)getAllVoiceShortcutsWithCompletion:(nonnull void (^)(NSArray<INVoiceShortcut *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getVoiceShortcutWithIdentifier:(nonnull NSUUID *)identifier completion:(nonnull void (^)(INVoiceShortcut * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)setShortcutSuggestions:(nonnull NSArray<INShortcut *> *)suggestions { Stop(__func__); }
@end

@implementation INVolumeResolutionResult
+ (nonnull instancetype)successWithResolvedVolume:(nonnull NSMeasurement<NSUnitVolume *> *)resolvedVolume { Stop(__func__); }
+ (nonnull instancetype)disambiguationWithVolumeToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitVolume *> *> *)volumeToDisambiguate { Stop(__func__); }
+ (nonnull instancetype)confirmationRequiredWithVolumeToConfirm:(nullable NSMeasurement<NSUnitVolume *> *)volumeToConfirm { Stop(__func__); }
@end

@implementation CLPlacemark (IntentsPlaceholders)
+ (nonnull instancetype)placemarkWithLocation:(nonnull CLLocation *)location name:(nullable NSString *)name postalAddress:(nullable CNPostalAddress *)postalAddress { Stop(__func__); }
@end

@implementation NSString (IntentsPlaceholders)
+ (nonnull NSString *)deferredLocalizedIntentsStringWithFormat:(nonnull NSString *)format, ... { Stop(__func__); }
+ (nonnull NSString *)deferredLocalizedIntentsStringWithFormat:(nonnull NSString *)format fromTable:(nullable NSString *)table, ... { Stop(__func__); }
+ (nonnull NSString *)deferredLocalizedIntentsStringWithFormat:(nonnull NSString *)format fromTable:(nullable NSString *)table arguments:(va_list)arguments { Stop(__func__); }
@end

@implementation NSUserActivity (IntentsPlaceholders)
- (INInteraction *)interaction { Stop(__func__); }
- (NSString *)suggestedInvocationPhrase { Stop(__func__); }
- (void)setSuggestedInvocationPhrase:(NSString *)value { Stop(__func__); }
@end
