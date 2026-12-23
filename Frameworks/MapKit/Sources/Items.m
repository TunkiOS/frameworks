#import "Internal.h"
#import <Contacts/Contacts.h>
#import <objc/message.h>

@implementation MKAddress
@synthesize fullAddress = _fullAddress, shortAddress = _shortAddress;
- (instancetype)initWithFullAddress:(NSString *)full shortAddress:(NSString *)brief {
    if (!full.length || !(self = [super init])) return nil;
    _fullAddress = [full copy];
    _shortAddress = [brief copy];
    return self;
}
@end

@implementation MKAddressRepresentations {
    CLPlacemark *_placemark;
}
- (instancetype)_initWithPlacemark:(CLPlacemark *)placemark {
    if ((self = [super init])) _placemark = placemark;
    return self;
}
- (NSString *)cityName { return _placemark.locality; }
- (NSString *)regionName { return _placemark.country; }
- (NSString *)regionCode { return _placemark.ISOcountryCode; }
- (NSString *)cityWithContext { return [self cityWithContextUsingStyle:MKAddressRepresentationsContextStyleAutomatic]; }
- (NSString *)cityWithContextUsingStyle:(MKAddressRepresentationsContextStyle)style {
    NSMutableArray *parts = [NSMutableArray new];
    if (_placemark.locality.length) [parts addObject:_placemark.locality];
    if (_placemark.administrativeArea.length) [parts addObject:_placemark.administrativeArea];
    if (style == MKAddressRepresentationsContextStyleFull && _placemark.country.length) [parts addObject:_placemark.country];
    return parts.count ? [parts componentsJoinedByString:@", "] : nil;
}
- (NSString *)fullAddressIncludingRegion:(BOOL)includesRegion singleLine:(BOOL)isSingleLine {
    NSMutableArray *lines = [NSMutableArray new];
    NSString *street = MKCopyAddressLine(@[[_placemark.thoroughfare hasPrefix:_placemark.subThoroughfare ?: @""] ? @"" : _placemark.subThoroughfare ?: @"", _placemark.thoroughfare ?: @""]);
    NSString *city = MKCopyAddressLine(@[_placemark.locality ?: @"", _placemark.administrativeArea ?: @"", _placemark.postalCode ?: @""]);
    if (street) [lines addObject:street];
    if (city) [lines addObject:city];
    if (includesRegion && _placemark.country) [lines addObject:_placemark.country];
    return lines.count ? [lines componentsJoinedByString:isSingleLine ? @", " : @"\n"] : nil;
}
@end

#pragma mark Placemarks

// The keys of an address dictionary, which the address book named.
static NSString *const streetKey = @"Street", *const cityKey = @"City", *const stateKey = @"State", *const codeKey = @"ZIP", *const countryKey = @"Country", *const countryCodeKey = @"CountryCode";

@implementation MKPlacemark {
    CLLocation *_place;
    NSDictionary<NSString *, id> *_address;
}
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate { return [self initWithCoordinate:coordinate addressDictionary:nil]; }
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate addressDictionary:(NSDictionary<NSString *, id> *)address {
    // The superclass's header hides this initializer from subclasses too.
    struct objc_super parent = {self, CLPlacemark.class};
    if (!(self = ((id (*)(struct objc_super *, SEL))objc_msgSendSuper)(&parent, @selector(init)))) return nil;
    _place = [[CLLocation alloc] initWithLatitude:coordinate.latitude longitude:coordinate.longitude];
    _address = [address copy];
    return self;
}
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate postalAddress:(CNPostalAddress *)postal {
    NSMutableDictionary *address = [NSMutableDictionary new];
    void (^add)(NSString *, NSString *) = ^(NSString *key, NSString *value) { if (value.length) address[key] = value; };
    add(streetKey, postal.street);
    add(cityKey, postal.city);
    add(stateKey, postal.state);
    add(codeKey, postal.postalCode);
    add(countryKey, postal.country);
    add(countryCodeKey, postal.ISOCountryCode);
    add(@"SubLocality", postal.subLocality);
    add(@"SubAdministrativeArea", postal.subAdministrativeArea);
    return [self initWithCoordinate:coordinate addressDictionary:address];
}
- (instancetype)initWithPlacemark:(CLPlacemark *)placemark {
    NSMutableDictionary *address = [NSMutableDictionary dictionaryWithDictionary:placemark.addressDictionary ?: @{}];
    if (!address[@"Name"] && placemark.name) address[@"Name"] = placemark.name;
    if (!address[cityKey] && placemark.locality) address[cityKey] = placemark.locality;
    if (!address[countryKey] && placemark.country) address[countryKey] = placemark.country;
    return [self initWithCoordinate:placemark.location.coordinate addressDictionary:address];
}
/// A text of the address, which may hold anything.
- (NSString *)_textForKey:(NSString *)key {
    id text = _address[key];
    return [text isKindOfClass:NSString.class] && [text length] ? text : nil;
}
- (CLLocationCoordinate2D)coordinate { return _place.coordinate; }
- (CLLocation *)location { return _place; }
- (CLRegion *)region { return nil; }
- (NSTimeZone *)timeZone { return nil; }
- (NSDictionary *)addressDictionary { return _address; }
- (NSString *)countryCode { return [self _textForKey:countryCodeKey]; }
- (NSString *)ISOcountryCode { return self.countryCode; }
- (NSString *)country { return [self _textForKey:countryKey] ?: (self.countryCode ? [NSLocale.currentLocale localizedStringForCountryCode:self.countryCode] : nil); }
- (NSString *)thoroughfare { return [self _textForKey:@"Thoroughfare"] ?: [self _textForKey:streetKey]; }
- (NSString *)subThoroughfare { return [self _textForKey:@"SubThoroughfare"]; }
- (NSString *)locality { return [self _textForKey:cityKey]; }
- (NSString *)subLocality { return [self _textForKey:@"SubLocality"]; }
- (NSString *)administrativeArea { return [self _textForKey:stateKey]; }
- (NSString *)subAdministrativeArea { return [self _textForKey:@"SubAdministrativeArea"]; }
- (NSString *)postalCode { return [self _textForKey:codeKey]; }
- (NSString *)inlandWater { return nil; }
- (NSString *)ocean { return nil; }
- (NSArray<NSString *> *)areasOfInterest { return nil; }
- (NSString *)name { return [self _textForKey:@"Name"]; }
- (NSString *)title {
    return MKCopyAddressLine(@[[self _textForKey:streetKey] ?: @"", self.locality ?: @"", self.administrativeArea ?: @"", self.postalCode ?: @"", self.country ?: @""]);
}
- (NSString *)subtitle { return nil; }
- (CNPostalAddress *)postalAddress {
    if (!_address.count) return nil;
    CNMutablePostalAddress *postal = [CNMutablePostalAddress new];
    postal.street = [self _textForKey:streetKey] ?: @"";
    postal.city = self.locality ?: @"";
    postal.state = self.administrativeArea ?: @"";
    postal.postalCode = self.postalCode ?: @"";
    postal.country = self.country ?: @"";
    postal.ISOCountryCode = self.countryCode ?: @"";
    postal.subLocality = self.subLocality ?: @"";
    postal.subAdministrativeArea = self.subAdministrativeArea ?: @"";
    return postal;
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@ %p %@ %f, %f>", self.class, self, self.title, self.coordinate.latitude, self.coordinate.longitude]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:self.coordinate.latitude forKey:@"MKPlacemarkLatitude"];
    [coder encodeDouble:self.coordinate.longitude forKey:@"MKPlacemarkLongitude"];
    [coder encodeObject:_address forKey:@"MKPlacemarkAddress"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSArray.class, NSString.class, nil];
    return [self initWithCoordinate:CLLocationCoordinate2DMake([coder decodeDoubleForKey:@"MKPlacemarkLatitude"], [coder decodeDoubleForKey:@"MKPlacemarkLongitude"])
                  addressDictionary:[coder decodeObjectOfClasses:classes forKey:@"MKPlacemarkAddress"]];
}
@end

#pragma mark Map items

@implementation MKMapItemIdentifier
@synthesize identifierString = _identifierString;
- (instancetype)initWithIdentifierString:(NSString *)text {
    if (!text || !MKIsPlaceIdentifier(text) || !(self = [super init])) return nil;
    _identifierString = [text copy];
    return self;
}
- (BOOL)isEqual:(id)object { return [object isKindOfClass:MKMapItemIdentifier.class] && [((MKMapItemIdentifier *)object)->_identifierString isEqual:_identifierString]; }
- (NSUInteger)hash { return _identifierString.hash; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_identifierString forKey:@"identifierString"]; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithIdentifierString:(id _Nonnull)[coder decodeObjectOfClass:NSString.class forKey:@"identifierString"]]; }
@end

@implementation MKMapItem {
    BOOL _isCurrentLocation;
}
@synthesize placemark = _placemark, location = _location, address = _address, name = _name, phoneNumber = _phoneNumber, url = _url, timeZone = _timeZone, pointOfInterestCategory = _pointOfInterestCategory,
            identifier = _identifier, alternateIdentifiers = _alternateIdentifiers;
+ (MKMapItem *)mapItemForCurrentLocation {
    MKMapItem *item = [[self alloc] initWithPlacemark:[[MKPlacemark alloc] initWithCoordinate:kCLLocationCoordinate2DInvalid]];
    item->_isCurrentLocation = YES;
    return item;
}
- (instancetype)initWithPlacemark:(MKPlacemark *)placemark {
    if (!(self = [super init])) return nil;
    _placemark = placemark;
    _location = placemark.location;
    _alternateIdentifiers = [NSSet set];
    NSString *line = placemark.title;
    if (line && placemark.addressDictionary.count) _address = [[MKAddress alloc] initWithFullAddress:line shortAddress:placemark.name];
    return self;
}
- (instancetype)initWithLocation:(CLLocation *)location address:(MKAddress *)address {
    if (!(self = [super init])) return nil;
    _location = location;
    _address = address;
    _placemark = [[MKPlacemark alloc] initWithCoordinate:location.coordinate];
    _alternateIdentifiers = [NSSet set];
    return self;
}
- (BOOL)isCurrentLocation { return _isCurrentLocation; }
- (NSString *)name { return _name ?: _placemark.name ?: _placemark.thoroughfare ?: @"Unknown Location"; }
- (MKAddressRepresentations *)addressRepresentations { return _placemark.addressDictionary.count ? [[MKAddressRepresentations alloc] _initWithPlacemark:_placemark] : nil; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@ %p %@ %f, %f>", self.class, self, self.name, _location.coordinate.latitude, _location.coordinate.longitude]; }

#if TARGET_OS_OSX
+ (BOOL)openMapsWithItems:(NSArray<MKMapItem *> *)items launchOptions:(NSDictionary<NSString *, id> *)options {
    NSURL *link = MKCopyMapLink(items, options);
    return link && [NSWorkspace.sharedWorkspace openURL:link];
}
+ (void)openMapsWithItems:(NSArray<MKMapItem *> *)items launchOptions:(NSDictionary<NSString *, id> *)options completionHandler:(void (^)(BOOL))completion {
    BOOL isOpen = [self openMapsWithItems:items launchOptions:options];
    if (completion) MKLater(^{ completion(isOpen); });
}
- (void)openInMapsWithLaunchOptions:(NSDictionary<NSString *, id> *)options completionHandler:(void (^)(BOOL))completion { [MKMapItem openMapsWithItems:@[self] launchOptions:options completionHandler:completion]; }
#else
+ (BOOL)openMapsWithItems:(NSArray<MKMapItem *> *)items launchOptions:(NSDictionary<NSString *, id> *)options {
    NSURL *link = MKCopyMapLink(items, options);
    UIApplication *application = [UIApplication sharedApplication];
    if (!link || ![application canOpenURL:link]) return NO;
    [application openURL:link options:@{} completionHandler:nil];
    return YES;
}
+ (void)openMapsWithItems:(NSArray<MKMapItem *> *)items launchOptions:(NSDictionary<NSString *, id> *)options fromScene:(UIScene *)scene completionHandler:(void (^)(BOOL))completion {
    NSURL *link = MKCopyMapLink(items, options);
    if (!link) {
        if (completion) MKLater(^{ completion(NO); });
    } else if (scene) {
        [scene openURL:link options:nil completionHandler:completion];
    } else {
        [UIApplication.sharedApplication openURL:link options:@{} completionHandler:completion];
    }
}
- (void)openInMapsWithLaunchOptions:(NSDictionary<NSString *, id> *)options fromScene:(UIScene *)scene completionHandler:(void (^)(BOOL))completion { [MKMapItem openMapsWithItems:@[self] launchOptions:options fromScene:scene completionHandler:completion]; }
#endif
- (BOOL)openInMapsWithLaunchOptions:(NSDictionary<NSString *, id> *)options { return [MKMapItem openMapsWithItems:@[self] launchOptions:options]; }
@end

@implementation MKMapItem (MKMapItemSerialization)
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_placemark forKey:@"placemark"];
    [coder encodeObject:_location forKey:@"location"];
    [coder encodeObject:_address.fullAddress forKey:@"fullAddress"];
    [coder encodeObject:_address.shortAddress forKey:@"shortAddress"];
    [coder encodeObject:_name forKey:@"name"];
    [coder encodeObject:_phoneNumber forKey:@"phoneNumber"];
    [coder encodeObject:_url forKey:@"url"];
    [coder encodeObject:_timeZone forKey:@"timeZone"];
    [coder encodeObject:_pointOfInterestCategory forKey:@"pointOfInterestCategory"];
    [coder encodeBool:_isCurrentLocation forKey:@"isCurrentLocation"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    MKPlacemark *placemark = [coder decodeObjectOfClass:MKPlacemark.class forKey:@"placemark"];
    if (!placemark || !(self = [self initWithPlacemark:placemark])) return nil;
    _location = [coder decodeObjectOfClass:CLLocation.class forKey:@"location"];
    NSString *full = [coder decodeObjectOfClass:NSString.class forKey:@"fullAddress"];
    _address = full ? [[MKAddress alloc] initWithFullAddress:full shortAddress:[coder decodeObjectOfClass:NSString.class forKey:@"shortAddress"]] : nil;
    _name = [coder decodeObjectOfClass:NSString.class forKey:@"name"];
    _phoneNumber = [coder decodeObjectOfClass:NSString.class forKey:@"phoneNumber"];
    _url = [coder decodeObjectOfClass:NSURL.class forKey:@"url"];
    _timeZone = [coder decodeObjectOfClass:NSTimeZone.class forKey:@"timeZone"];
    _pointOfInterestCategory = [coder decodeObjectOfClass:NSString.class forKey:@"pointOfInterestCategory"];
    _isCurrentLocation = [coder decodeBoolForKey:@"isCurrentLocation"];
    return self;
}
@end

#if !TARGET_OS_OSX
@implementation MKMapItem (MKMapItemDragAndDropSupport)
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider { return @[MKMapItemTypeIdentifier, @"public.url", @"public.utf8-plain-text"]; }
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { return @[MKMapItemTypeIdentifier]; }
- (NSProgress *)loadDataWithTypeIdentifier:(NSString *)type forItemProviderCompletionHandler:(void (^)(NSData *, NSError *))completion {
    NSError *error = nil;
    NSData *data = nil;
    if ([type isEqualToString:MKMapItemTypeIdentifier]) data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:&error];
    else if ([type isEqualToString:@"public.url"]) data = MKCopyMapLink(@[self], nil).dataRepresentation;
    else if ([type isEqualToString:@"public.utf8-plain-text"]) data = [[NSString stringWithFormat:@"%@\n%@", self.name, self.address.fullAddress ?: @""] dataUsingEncoding:NSUTF8StringEncoding];
    if (!data && !error) error = [NSError errorWithDomain:NSItemProviderErrorDomain code:NSItemProviderItemUnavailableError userInfo:nil];
    completion(data, error);
    return nil;
}
+ (instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)type error:(NSError **)error { return [NSKeyedUnarchiver unarchivedObjectOfClass:self fromData:data error:error]; }
@end
#endif

@implementation MKMapItemAnnotation
@synthesize mapItem = _mapItem;
- (instancetype)initWithMapItem:(MKMapItem *)item {
    if ((self = [super init])) _mapItem = item;
    return self;
}
- (CLLocationCoordinate2D)coordinate { return _mapItem.location.coordinate; }
- (NSString *)title { return _mapItem.name; }
@end

#pragma mark Details

@implementation MKMapItemDetailSelectionAccessoryPresentationStyle
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)automaticWithPresentationViewController:(_MKViewController *)controller { return [(id)[self alloc] init]; }
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)callout { return [self calloutWithCalloutStyle:MKMapItemDetailSelectionAccessoryCalloutStyleAutomatic]; }
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)calloutWithCalloutStyle:(MKMapItemDetailSelectionAccessoryCalloutStyle)style { return [(id)[self alloc] init]; }
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)sheetPresentedFromViewController:(_MKViewController *)controller { return [(id)[self alloc] init]; }
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)openInMaps { return [(id)[self alloc] init]; }
@end

@implementation MKSelectionAccessory
+ (MKSelectionAccessory *)mapItemDetailWithPresentationStyle:(MKMapItemDetailSelectionAccessoryPresentationStyle *)style { return [(id)[self alloc] init]; }
@end

@implementation MKMapItemDetailViewController {
    BOOL _displaysMap;
#if !TARGET_OS_OSX
    UIStackView *_stack;
#endif
}
@synthesize mapItem = _mapItem, delegate = _delegate;
- (instancetype)initWithMapItem:(MKMapItem *)item { return [self initWithMapItem:item displaysMap:NO]; }
- (instancetype)initWithMapItem:(MKMapItem *)item displaysMap:(BOOL)displaysMap {
    if (!(self = [super initWithNibName:nil bundle:nil])) return nil;
    _mapItem = item;
    _displaysMap = displaysMap;
    return self;
}
- (void)setMapItem:(MKMapItem *)item {
    _mapItem = item;
    if (self.viewLoaded) [self _show];
}
#if TARGET_OS_OSX
- (void)loadView {
    NSStackView *stack = [NSStackView stackViewWithViews:@[]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.edgeInsets = NSEdgeInsetsMake(12, 12, 12, 12);
    stack.frame = NSMakeRect(0, 0, 320, _displaysMap ? 360 : 160);
    self.view = stack;
    [self _show];
}
/// What the item knows: its name, address, telephone number and link.
- (void)_show {
    NSStackView *stack = (NSStackView *)self.view;
    for (NSView *view in stack.arrangedSubviews.copy) [view removeFromSuperview];
    if (!_mapItem) return;
    NSTextField *title = [NSTextField labelWithString:_mapItem.name ?: @""];
    title.font = [NSFont boldSystemFontOfSize:NSFont.systemFontSize + 4];
    [stack addArrangedSubview:title];
    for (NSString *line in @[_mapItem.address.fullAddress ?: @"", _mapItem.phoneNumber ?: @"", _mapItem.url.absoluteString ?: @""]) {
        if (line.length) [stack addArrangedSubview:[NSTextField wrappingLabelWithString:line]];
    }
    if (!_displaysMap) return;
    MKMapView *map = [[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, 296, 200)];
    MKMapItemAnnotation *annotation = [[MKMapItemAnnotation alloc] initWithMapItem:_mapItem];
    if (CLLocationCoordinate2DIsValid(annotation.coordinate)) [map showAnnotations:@[annotation] animated:NO];
    [map.heightAnchor constraintEqualToConstant:200].active = YES;
    [stack addArrangedSubview:map];
}
- (void)cancelOperation:(id)sender { [_delegate mapItemDetailViewControllerDidFinish:self]; }
#else
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    _stack = [UIStackView new];
    _stack.axis = UILayoutConstraintAxisVertical;
    _stack.spacing = 8;
    _stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_stack];
    UILayoutGuide *guide = self.view.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_stack.topAnchor constraintEqualToAnchor:guide.topAnchor constant:12], [_stack.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor], [_stack.trailingAnchor constraintEqualToAnchor:guide.trailingAnchor],
    ]];
    [self _show];
}
/// What the item knows: its name, address, telephone number and link, below a button that closes the view.
- (void)_show {
    for (UIView *view in _stack.arrangedSubviews.copy) [view removeFromSuperview];
    UIButton *close = [UIButton buttonWithType:UIButtonTypeClose];
    [close addTarget:self action:@selector(_finish) forControlEvents:UIControlEventTouchUpInside];
    UILabel *title = [UILabel new];
    title.text = _mapItem.name;
    title.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[title, close]];
    [close setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [_stack addArrangedSubview:top];
    for (NSString *line in @[_mapItem.address.fullAddress ?: @"", _mapItem.phoneNumber ?: @"", _mapItem.url.absoluteString ?: @""]) {
        if (!line.length) continue;
        UILabel *label = [UILabel new];
        label.text = line;
        label.numberOfLines = 0;
        [_stack addArrangedSubview:label];
    }
    if (!_mapItem || !_displaysMap) return;
    MKMapView *map = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, 296, 200)];
    MKMapItemAnnotation *annotation = [[MKMapItemAnnotation alloc] initWithMapItem:_mapItem];
    if (CLLocationCoordinate2DIsValid(annotation.coordinate)) [map showAnnotations:@[annotation] animated:NO];
    [map.heightAnchor constraintEqualToConstant:200].active = YES;
    [_stack addArrangedSubview:map];
}
- (void)_finish { [_delegate mapItemDetailViewControllerDidFinish:self]; }
#endif
@end

#pragma mark User activities

static NSString *const activityKey = @"MKMapItem";

@implementation NSUserActivity (MKMapItem)
- (MKMapItem *)mapItem {
    NSData *data = self.userInfo[activityKey];
    return (MKMapItem * _Nonnull)([data isKindOfClass:NSData.class] ? [NSKeyedUnarchiver unarchivedObjectOfClass:MKMapItem.class fromData:data error:NULL] : nil);
}
- (void)setMapItem:(MKMapItem *)item {
    NSMutableDictionary *info = [NSMutableDictionary dictionaryWithDictionary:self.userInfo ?: @{}];
    info[activityKey] = item ? [NSKeyedArchiver archivedDataWithRootObject:item requiringSecureCoding:YES error:NULL] : nil;
    self.userInfo = info;
}
@end
