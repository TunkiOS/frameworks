#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

typedef NSString *MKPointOfInterestCategory __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAnimalService API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAirport API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAirportTerminal API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAmusementPark API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAquarium API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryATM __attribute__((swift_name("atm"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAutomotiveDealership API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryAutomotiveRepair API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBakery API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBank API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBaseball API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBasketball API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBeach API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBeauty API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBowling API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryBrewery API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCafe API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCampground API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCarRental API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCastle API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryCommercialVehicleDealership API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryConventionCenter API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryDistillery API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryEVCharger API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFairground API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFireStation API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFishing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFitnessCenter API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFoodMarket API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryFortress API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryGasStation API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryGolf API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryGoKart API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryHiking API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryHospital API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryHotel API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryInformationBooth API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryKayaking API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryLandmark API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryLaundry API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryLibrary API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMailbox API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMarina API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMiniGolf API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMotorbikeDealership API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMovieTheater API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMuseum API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryMusicVenue API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryNationalMonument API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryNationalPark API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryNightlife API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPark API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryParking API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPharmacy API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPicnicArea API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPlanetarium API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPolice API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPostOffice API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryPublicTransport API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRangerStation API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRestArea API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRestaurant API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRestroom API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRockClimbing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryRVPark API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryScenicView API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySchool API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySkatePark API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySkating API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySkiing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySoccer API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySpa API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryStadium API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryStore API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySurfing API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategorySwimming API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryTennis API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryTheater API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryTicketOffice API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryUniversity API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryVisitorCenter API_AVAILABLE(ios(27.0), visionos(27.0), macos(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryWinery API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryVolleyball API_AVAILABLE(ios(18.0), visionos(2.0), macos(15.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const MKPointOfInterestCategory MKPointOfInterestCategoryZoo API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));

#ifdef __cplusplus
}
#endif
