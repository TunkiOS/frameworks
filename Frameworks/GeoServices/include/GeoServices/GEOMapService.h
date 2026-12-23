// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>
#import <GeoServices/GEOAlmanac.h>

NS_ASSUME_NONNULL_BEGIN

/// What a request says about who asks.
@interface GEOMapServiceTraits : NSObject <NSCopying>

/// The two letters of the country that results are shown in.
@property (nonatomic, strong, nullable) NSString *displayRegion;
/// Whether there is such a country.
@property (nonatomic, readonly) BOOL hasDisplayRegion;

@end

/// A request that can be sent.
@protocol GEOMapServiceTicket <NSObject>

/// Sends the request. The handler is called once, on the queue or else the main one, with the places found or an error.
- (void)submitWithHandler:(void (^)(NSArray *_Nullable items, NSError *_Nullable error))handler
               auditToken:(nullable id)auditToken
                  timeout:(int64_t)timeout
          networkActivity:(void (^_Nullable)(BOOL isActive))networkActivity
                    queue:(nullable dispatch_queue_t)queue;
/// Gives the request up. The handler still gets an error.
- (void)cancel;

@end

/// Searches for places.
@interface GEOMapService : NSObject

/// The one that the whole program uses.
+ (instancetype)sharedService;

/// Traits with nothing set.
- (GEOMapServiceTraits *)defaultTraits;

/// A search for places by their name or address.
- (id<GEOMapServiceTicket>)ticketForForwardGeocodeString:(NSString *)string maxResults:(unsigned int)maxResults traits:(nullable GEOMapServiceTraits *)traits;
/// A search for the address of a place.
- (id<GEOMapServiceTicket>)ticketForReverseGeocodeCoordinate:(GEOLocationCoordinate2D)coordinate shiftLocationsIfNeeded:(BOOL)shift traits:(nullable GEOMapServiceTraits *)traits;
/// The same, which can keep the coordinate it was asked for.
- (id<GEOMapServiceTicket>)ticketForReverseGeocodeCoordinate:(GEOLocationCoordinate2D)coordinate shiftLocationsIfNeeded:(BOOL)shift preserveOriginalLocation:(BOOL)preserve traits:(nullable GEOMapServiceTraits *)traits;

@end

NS_ASSUME_NONNULL_END
