#import "Values.h"

// Trips, what they are made with, and their reservations.

@implementation INAirline

IN_VALUE

- (instancetype)initWithName:(NSString *)name iataCode:(NSString *)iataCode icaoCode:(NSString *)icaoCode {
    if ((self = [super init])) {
        _name = [name copy];
        _iataCode = [iataCode copy];
        _icaoCode = [icaoCode copy];
    }
    return self;
}
@end

@implementation INAirport

IN_VALUE

- (instancetype)initWithName:(NSString *)name iataCode:(NSString *)iataCode icaoCode:(NSString *)icaoCode {
    if ((self = [super init])) {
        _name = [name copy];
        _iataCode = [iataCode copy];
        _icaoCode = [icaoCode copy];
    }
    return self;
}
@end

@implementation INAirportGate

IN_VALUE

- (instancetype)initWithAirport:(INAirport *)airport terminal:(NSString *)terminal gate:(NSString *)gate {
    if ((self = [super init])) {
        _airport = [airport copy];
        _terminal = [terminal copy];
        _gate = [gate copy];
    }
    return self;
}
@end

@implementation INBoatTrip

IN_VALUE

- (instancetype)initWithProvider:(NSString *)provider boatName:(NSString *)boatName boatNumber:(NSString *)boatNumber
            tripDuration:(INDateComponentsRange *)tripDuration departureBoatTerminalLocation:(CLPlacemark *)departureBoatTerminalLocation
            arrivalBoatTerminalLocation:(CLPlacemark *)arrivalBoatTerminalLocation {
    if ((self = [super init])) {
        _provider = [provider copy];
        _boatName = [boatName copy];
        _boatNumber = [boatNumber copy];
        _tripDuration = [tripDuration copy];
        _departureBoatTerminalLocation = [departureBoatTerminalLocation copy];
        _arrivalBoatTerminalLocation = [arrivalBoatTerminalLocation copy];
    }
    return self;
}
@end

@implementation INBusTrip

IN_VALUE

- (instancetype)initWithProvider:(NSString *)provider busName:(NSString *)busName busNumber:(NSString *)busNumber
            tripDuration:(INDateComponentsRange *)tripDuration departureBusStopLocation:(CLPlacemark *)departureBusStopLocation
            departurePlatform:(NSString *)departurePlatform arrivalBusStopLocation:(CLPlacemark *)arrivalBusStopLocation
            arrivalPlatform:(NSString *)arrivalPlatform {
    if ((self = [super init])) {
        _provider = [provider copy];
        _busName = [busName copy];
        _busNumber = [busNumber copy];
        _tripDuration = [tripDuration copy];
        _departureBusStopLocation = [departureBusStopLocation copy];
        _departurePlatform = [departurePlatform copy];
        _arrivalBusStopLocation = [arrivalBusStopLocation copy];
        _arrivalPlatform = [arrivalPlatform copy];
    }
    return self;
}
@end

@implementation INFlight

IN_VALUE

- (instancetype)initWithAirline:(INAirline *)airline flightNumber:(NSString *)flightNumber boardingTime:(INDateComponentsRange *)boardingTime
            flightDuration:(INDateComponentsRange *)flightDuration departureAirportGate:(INAirportGate *)departureAirportGate
            arrivalAirportGate:(INAirportGate *)arrivalAirportGate {
    if ((self = [super init])) {
        _airline = [airline copy];
        _flightNumber = [flightNumber copy];
        _boardingTime = [boardingTime copy];
        _flightDuration = [flightDuration copy];
        _departureAirportGate = [departureAirportGate copy];
        _arrivalAirportGate = [arrivalAirportGate copy];
    }
    return self;
}
@end

@implementation INTrainTrip

IN_VALUE

- (instancetype)initWithProvider:(NSString *)provider trainName:(NSString *)trainName trainNumber:(NSString *)trainNumber
            tripDuration:(INDateComponentsRange *)tripDuration departureStationLocation:(CLPlacemark *)departureStationLocation
            departurePlatform:(NSString *)departurePlatform arrivalStationLocation:(CLPlacemark *)arrivalStationLocation
            arrivalPlatform:(NSString *)arrivalPlatform {
    if ((self = [super init])) {
        _provider = [provider copy];
        _trainName = [trainName copy];
        _trainNumber = [trainNumber copy];
        _tripDuration = [tripDuration copy];
        _departureStationLocation = [departureStationLocation copy];
        _departurePlatform = [departurePlatform copy];
        _arrivalStationLocation = [arrivalStationLocation copy];
        _arrivalPlatform = [arrivalPlatform copy];
    }
    return self;
}
@end

@implementation INRentalCar

IN_VALUE

- (instancetype)initWithRentalCompanyName:(NSString *)rentalCompanyName type:(NSString *)type make:(NSString *)make model:(NSString *)model
            rentalCarDescription:(NSString *)rentalCarDescription {
    if ((self = [super init])) {
        _rentalCompanyName = [rentalCompanyName copy];
        _type = [type copy];
        _make = [make copy];
        _model = [model copy];
        _rentalCarDescription = [rentalCarDescription copy];
    }
    return self;
}
@end

@implementation INSeat

IN_VALUE

- (instancetype)initWithSeatSection:(NSString *)seatSection seatRow:(NSString *)seatRow seatNumber:(NSString *)seatNumber
            seatingType:(NSString *)seatingType {
    if ((self = [super init])) {
        _seatSection = [seatSection copy];
        _seatRow = [seatRow copy];
        _seatNumber = [seatNumber copy];
        _seatingType = [seatingType copy];
    }
    return self;
}
@end

@implementation INTicketedEvent

IN_VALUE

- (instancetype)initWithCategory:(INTicketedEventCategory)category name:(NSString *)name eventDuration:(INDateComponentsRange *)eventDuration
            location:(CLPlacemark *)location {
    if ((self = [super init])) {
        _category = category;
        _name = [name copy];
        _eventDuration = [eventDuration copy];
        _location = [location copy];
    }
    return self;
}
@end

@implementation INReservationAction

IN_VALUE

- (instancetype)initWithType:(INReservationActionType)type validDuration:(INDateComponentsRange *)validDuration
            userActivity:(NSUserActivity *)userActivity {
    if ((self = [super init])) {
        _type = type;
        _validDuration = [validDuration copy];
        _userActivity = userActivity;
    }
    return self;
}
@end

@implementation INBoatReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            reservedSeat:(INSeat *)reservedSeat boatTrip:(INBoatTrip *)boatTrip {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _reservedSeat = [reservedSeat copy];
        _boatTrip = [boatTrip copy];
    }
    return self;
}
@end

@implementation INBusReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            reservedSeat:(INSeat *)reservedSeat busTrip:(INBusTrip *)busTrip {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _reservedSeat = [reservedSeat copy];
        _busTrip = [busTrip copy];
    }
    return self;
}
@end

@implementation INFlightReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            reservedSeat:(INSeat *)reservedSeat flight:(INFlight *)flight {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _reservedSeat = [reservedSeat copy];
        _flight = [flight copy];
    }
    return self;
}

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions
            reservedSeat:(INSeat *)reservedSeat flight:(INFlight *)flight {
    return [self initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime
                 reservationStatus:reservationStatus reservationHolderName:reservationHolderName actions:actions URL:nil
                 reservedSeat:reservedSeat flight:flight];
}
@end

@implementation INLodgingReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            lodgingBusinessLocation:(CLPlacemark *)lodgingBusinessLocation reservationDuration:(INDateComponentsRange *)reservationDuration
            numberOfAdults:(NSNumber *)numberOfAdults numberOfChildren:(NSNumber *)numberOfChildren {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _lodgingBusinessLocation = [lodgingBusinessLocation copy];
        _reservationDuration = [reservationDuration copy];
        _numberOfAdults = [numberOfAdults copy];
        _numberOfChildren = [numberOfChildren copy];
    }
    return self;
}

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions
            lodgingBusinessLocation:(CLPlacemark *)lodgingBusinessLocation reservationDuration:(INDateComponentsRange *)reservationDuration
            numberOfAdults:(NSNumber *)numberOfAdults numberOfChildren:(NSNumber *)numberOfChildren {
    return [self initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime
                 reservationStatus:reservationStatus reservationHolderName:reservationHolderName actions:actions URL:nil
                 lodgingBusinessLocation:lodgingBusinessLocation reservationDuration:reservationDuration numberOfAdults:numberOfAdults
                 numberOfChildren:numberOfChildren];
}
@end

@implementation INRentalCarReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            rentalCar:(INRentalCar *)rentalCar rentalDuration:(INDateComponentsRange *)rentalDuration
            pickupLocation:(CLPlacemark *)pickupLocation dropOffLocation:(CLPlacemark *)dropOffLocation {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _rentalCar = [rentalCar copy];
        _rentalDuration = [rentalDuration copy];
        _pickupLocation = [pickupLocation copy];
        _dropOffLocation = [dropOffLocation copy];
    }
    return self;
}

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions
            rentalCar:(INRentalCar *)rentalCar rentalDuration:(INDateComponentsRange *)rentalDuration
            pickupLocation:(CLPlacemark *)pickupLocation dropOffLocation:(CLPlacemark *)dropOffLocation {
    return [self initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime
                 reservationStatus:reservationStatus reservationHolderName:reservationHolderName actions:actions URL:nil rentalCar:rentalCar
                 rentalDuration:rentalDuration pickupLocation:pickupLocation dropOffLocation:dropOffLocation];
}
@end

@implementation INRestaurantReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            reservationDuration:(INDateComponentsRange *)reservationDuration partySize:(NSNumber *)partySize
            restaurantLocation:(CLPlacemark *)restaurantLocation {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _reservationDuration = [reservationDuration copy];
        _partySize = [partySize copy];
        _restaurantLocation = [restaurantLocation copy];
    }
    return self;
}

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions
            reservationDuration:(INDateComponentsRange *)reservationDuration partySize:(NSNumber *)partySize
            restaurantLocation:(CLPlacemark *)restaurantLocation {
    return [self initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime
                 reservationStatus:reservationStatus reservationHolderName:reservationHolderName actions:actions URL:nil
                 reservationDuration:reservationDuration partySize:partySize restaurantLocation:restaurantLocation];
}
@end

@implementation INTicketedEventReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            reservedSeat:(INSeat *)reservedSeat event:(INTicketedEvent *)event {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _reservedSeat = [reservedSeat copy];
        _event = [event copy];
    }
    return self;
}

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions
            reservedSeat:(INSeat *)reservedSeat event:(INTicketedEvent *)event {
    return [self initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime
                 reservationStatus:reservationStatus reservationHolderName:reservationHolderName actions:actions URL:nil
                 reservedSeat:reservedSeat event:event];
}
@end

@implementation INTrainReservation

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL
            reservedSeat:(INSeat *)reservedSeat trainTrip:(INTrainTrip *)trainTrip {
    if ((self = [super initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime reservationStatus:reservationStatus
                     reservationHolderName:reservationHolderName actions:actions URL:URL])) {
        _reservedSeat = [reservedSeat copy];
        _trainTrip = [trainTrip copy];
    }
    return self;
}

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
            bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
            reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions
            reservedSeat:(INSeat *)reservedSeat trainTrip:(INTrainTrip *)trainTrip {
    return [self initWithItemReference:itemReference reservationNumber:reservationNumber bookingTime:bookingTime
                 reservationStatus:reservationStatus reservationHolderName:reservationHolderName actions:actions URL:nil
                 reservedSeat:reservedSeat trainTrip:trainTrip];
}
@end
