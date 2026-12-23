#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

/// What kind of place something is.
typedef NSString *MKPointOfInterestCategory __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// A place of this kind: animal service.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAnimalService API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: airport.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAirport API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: airport terminal.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAirportTerminal API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: amusement park.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAmusementPark API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: aquarium.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAquarium API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: ATM.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryATM __attribute__((swift_name("atm"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: automotive dealership.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAutomotiveDealership API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: automotive repair.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAutomotiveRepair API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: bakery.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBakery API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: bank.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBank API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: baseball.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBaseball API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: basketball.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBasketball API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: beach.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBeach API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: beauty.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBeauty API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: bowling.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBowling API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: brewery.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBrewery API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: cafe.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCafe API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: campground.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCampground API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: car rental.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCarRental API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: castle.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCastle API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: commercial vehicle dealership.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCommercialVehicleDealership API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: convention center.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryConventionCenter API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: distillery.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryDistillery API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: EVCharger.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryEVCharger API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: fairground.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFairground API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: fire station.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFireStation API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: fishing.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFishing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: fitness center.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFitnessCenter API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: food market.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFoodMarket API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: fortress.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFortress API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: gas station.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryGasStation API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: golf.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryGolf API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: go kart.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryGoKart API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: hiking.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryHiking API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: hospital.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryHospital API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: hotel.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryHotel API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: information booth.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryInformationBooth API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: kayaking.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryKayaking API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: landmark.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryLandmark API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: laundry.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryLaundry API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: library.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryLibrary API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: mailbox.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMailbox API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: marina.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMarina API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: mini golf.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMiniGolf API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: motorbike dealership.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMotorbikeDealership API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: movie theater.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMovieTheater API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: museum.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMuseum API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: music venue.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMusicVenue API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: national monument.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryNationalMonument API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: national park.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryNationalPark API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: nightlife.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryNightlife API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: park.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPark API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: parking.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryParking API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: pharmacy.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPharmacy API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: picnic area.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPicnicArea API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: planetarium.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPlanetarium API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: police.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPolice API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: post office.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPostOffice API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: public transport.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPublicTransport API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: ranger station.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRangerStation API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: rest area.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRestArea API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: restaurant.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRestaurant API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: restroom.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRestroom API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: rock climbing.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRockClimbing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: RVPark.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRVPark API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: scenic view.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryScenicView API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: school.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySchool API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: skate park.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySkatePark API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: skating.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySkating API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: skiing.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySkiing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: soccer.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySoccer API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: spa.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySpa API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: stadium.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryStadium API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: store.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryStore API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: surfing.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySurfing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: swimming.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySwimming API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: tennis.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryTennis API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: theater.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryTheater API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: ticket office.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryTicketOffice API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: university.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryUniversity API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: visitor center.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryVisitorCenter API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
/// A place of this kind: winery.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryWinery API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A place of this kind: volleyball.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryVolleyball API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A place of this kind: zoo.
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryZoo API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));

#ifdef __cplusplus
}
#endif
