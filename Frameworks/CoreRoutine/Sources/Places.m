#import <CoreRoutine/CoreRoutine.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");

@implementation RTLocation
- (instancetype)initWithLatitude:(double)latitude longitude:(double)longitude horizontalUncertainty:(double)uncertainty date:(NSDate *)date {
    if ((self = [super init])) {
        _latitude = latitude;
        _longitude = longitude;
        _horizontalUncertainty = uncertainty;
        _date = [date copy];
    }
    return self;
}
- (double)uncertainty { return self.horizontalUncertainty; }
- (id)copyWithZone:(NSZone *)zone {
    return [[self.class allocWithZone:zone] initWithLatitude:_latitude longitude:_longitude horizontalUncertainty:_horizontalUncertainty date:_date];
}
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:RTLocation.class]) return NO;
    RTLocation *other = object;
    return _latitude == other->_latitude && _longitude == other->_longitude && _horizontalUncertainty == other->_horizontalUncertainty
        && (_date == other->_date || [_date isEqual:other->_date]);
}
- (NSUInteger)hash { return @(_latitude).hash ^ @(_longitude).hash * 31; }
- (NSString *)description { return [NSString stringWithFormat:@"<%f, %f> +/- %f, date, %@", _latitude, _longitude, _horizontalUncertainty, _date]; }
@end

@implementation RTLocationOfInterestVisit
- (instancetype)initWithIdentifier:(NSUUID *)identifier entry:(NSDate *)entry exit:(NSDate *)exit location:(RTLocation *)location
      locationOfInterestConfidence:(double)confidence locationOfInterestSource:(NSUInteger)source {
    if ((self = [super init])) {
        _identifier = identifier;
        _entryDate = entry;
        _exitDate = exit;
        _location = location;
        _locationOfInterestConfidence = confidence;
        _locationOfInterestSource = source;
    }
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"identifier, %@, entry, %@, exit, %@, location, %@", _identifier, _entryDate, _exitDate, _location]; }
@end

@implementation RTLocationOfInterest
- (instancetype)initWithLocation:(RTLocation *)location confidence:(double)confidence identifier:(NSUUID *)identifier type:(NSInteger)type
                      typeSource:(NSUInteger)source visits:(NSArray<RTLocationOfInterestVisit *> *)visits customLabel:(NSString *)label mapItem:(id)item {
    self = [super init];
    if (!self || !identifier) return nil;
    _location = location;
    _confidence = confidence;
    _identifier = identifier;
    _type = type;
    _typeSource = source;
    _visits = [visits copy];
    _customLabel = [label copy];
    _mapItem = item;
    return self;
}
- (double)latitude { return _location.latitude; }
- (double)longitude { return _location.longitude; }
- (double)uncertainty { return _location.uncertainty; }
- (NSString *)preferredName { return _customLabel; }
- (NSString *)description { return [NSString stringWithFormat:@"id, %@, %@, confidence, %f, type, %ld, customLabel, %@", _identifier, _location, _confidence, (long)_type, _customLabel]; }
@end
