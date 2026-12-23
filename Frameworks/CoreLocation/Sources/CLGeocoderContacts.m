#import <CoreLocation/CoreLocation.h>

// Requests with Contacts' addresses. Swift would need Contacts' module to see them.

extern __attribute__((visibility("hidden"))) void CLGeocoderAsk(CLGeocoder *geocoder, CLGeocodeCompletionHandler completionHandler);

@implementation CLGeocoder (ContactsAdditions)

- (void)geocodePostalAddress:(CNPostalAddress *)postalAddress completionHandler:(CLGeocodeCompletionHandler)completionHandler {
    CLGeocoderAsk(self, completionHandler);
}

- (void)geocodePostalAddress:(CNPostalAddress *)postalAddress preferredLocale:(NSLocale *)locale
           completionHandler:(CLGeocodeCompletionHandler)completionHandler {
    CLGeocoderAsk(self, completionHandler);
}

@end
