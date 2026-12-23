#import "Bridge.h"
#import <objc/runtime.h>

// Attribute sets, the keys of custom attributes, and the persons and texts that are values of attributes.

// Members newer than the oldest system this builds for are here on all of them.
#pragma clang diagnostic ignored "-Wunguarded-availability-new"

@implementation CSSearchableItemAttributeSet {
    /// By the names of the properties. An attribute that was set to nil is NSNull, for updates.
    NSMutableDictionary<NSString *, id> *_attributes;
    NSMutableDictionary<CSCustomAttributeKey *, id> *_custom;
}

- (instancetype)init {
    if ((self = [super init])) {
        _attributes = [NSMutableDictionary dictionary];
        _custom = [NSMutableDictionary dictionary];
    }
    return self;
}

- (instancetype)initWithItemContentType:(NSString *)itemContentType {
    if ((self = [self init])) self.contentType = itemContentType;
    return self;
}

- (instancetype)initWithContentType:(UTType *)contentType { return [self initWithItemContentType:contentType.identifier]; }

- (id)attribute:(NSString *)name {
    @synchronized(self) {
        id value = _attributes[name];
        return value == NSNull.null ? nil : value;
    }
}

- (void)setAttribute:(NSString *)name to:(id)value {
    @synchronized(self) { _attributes[name] = value ?: NSNull.null; }
}

- (void)setValue:(id<NSSecureCoding>)value forCustomKey:(CSCustomAttributeKey *)key {
    @synchronized(self) { _custom[key] = value ?: NSNull.null; }
}

- (id<NSSecureCoding>)valueForCustomKey:(CSCustomAttributeKey *)key {
    @synchronized(self) {
        id value = _custom[key];
        return value == NSNull.null ? nil : value;
    }
}

- (NSDictionary<NSString *, id> *)allAttributes {
    @synchronized(self) {
        NSMutableDictionary *all = [NSMutableDictionary dictionary];
        for (CSCustomAttributeKey *key in _custom) if (key.searchable) all[key.keyName] = _custom[key];
        [all addEntriesFromDictionary:_attributes];
        return all;
    }
}

- (void)updateFrom:(CSSearchableItemAttributeSet *)other {
    CSSearchableItemAttributeSet *copy = [other copy];
    @synchronized(self) {
        [_attributes addEntriesFromDictionary:copy->_attributes];
        [_custom addEntriesFromDictionary:copy->_custom];
    }
}

- (CSSearchableItemAttributeSet *)setWithAttributes:(NSArray<NSString *> *)names {
    CSSearchableItemAttributeSet *result = [self.class new];
    @synchronized(self) {
        for (NSString *name in names) result->_attributes[name] = _attributes[name];
        for (CSCustomAttributeKey *key in _custom) if ([names containsObject:key.keyName]) result->_custom[key] = _custom[key];
    }
    return result;
}

- (id)copyWithZone:(NSZone *)zone {
    CSSearchableItemAttributeSet *copy = [[self.class allocWithZone:zone] init];
    @synchronized(self) {
        [copy->_attributes setDictionary:_attributes];
        [copy->_custom setDictionary:_custom];
    }
    return copy;
}

/// The dictionary without the attributes that were set to nil.
static NSDictionary *Present(NSDictionary *attributes) {
    NSMutableDictionary *present = [attributes mutableCopy];
    [present removeObjectsForKeys:[attributes allKeysForObject:NSNull.null]];
    return present;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:CSSearchableItemAttributeSet.class]) return NO;
    CSSearchableItemAttributeSet *other = [object copy], *own = [self copy];
    return [Present(own->_attributes) isEqual:Present(other->_attributes)] && [Present(own->_custom) isEqual:Present(other->_custom)];
}

- (NSUInteger)hash { return self.title.hash ^ self.contentType.hash; }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    CSSearchableItemAttributeSet *own = [self copy];
    [coder encodeObject:own->_attributes forKey:@"attributes"];
    [coder encodeObject:own->_custom forKey:@"custom"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSArray.class, NSString.class, NSNumber.class, NSDate.class, NSData.class, NSURL.class,
                                           NSNull.class, NSAttributedString.class, CSPerson.class, CSCustomAttributeKey.class, nil];
    NSDictionary *attributes = [coder decodeObjectOfClasses:classes forKey:@"attributes"], *custom = [coder decodeObjectOfClasses:classes forKey:@"custom"];
    if ([attributes isKindOfClass:NSDictionary.class]) [_attributes setDictionary:attributes];
    if ([custom isKindOfClass:NSDictionary.class]) [_custom setDictionary:custom];
    return self;
}

// Every attribute's getter, and its setter, which copies: the values are immutable, or are to be.
#define READ(type, name, getter) - (type *)getter { return [self attribute:@#name]; }
#define ATTRIBUTE(type, name, getter, setter) READ(type, name, getter) - (void)setter:(type *)value { [self setAttribute:@#name to:[value copy]]; }

ATTRIBUTE(NSString, subject, subject, setSubject)
ATTRIBUTE(NSString, theme, theme, setTheme)
ATTRIBUTE(NSString, contentDescription, contentDescription, setContentDescription)
ATTRIBUTE(NSString, identifier, identifier, setIdentifier)
ATTRIBUTE(NSArray, audiences, audiences, setAudiences)
ATTRIBUTE(NSNumber, fileSize, fileSize, setFileSize)
ATTRIBUTE(NSNumber, pageCount, pageCount, setPageCount)
ATTRIBUTE(NSNumber, pageWidth, pageWidth, setPageWidth)
ATTRIBUTE(NSNumber, pageHeight, pageHeight, setPageHeight)
ATTRIBUTE(NSString, securityMethod, securityMethod, setSecurityMethod)
ATTRIBUTE(NSString, creator, creator, setCreator)
ATTRIBUTE(NSArray, encodingApplications, encodingApplications, setEncodingApplications)
ATTRIBUTE(NSString, kind, kind, setKind)
ATTRIBUTE(NSArray, fontNames, fontNames, setFontNames)
ATTRIBUTE(NSDate, dueDate, dueDate, setDueDate)
ATTRIBUTE(NSDate, completionDate, completionDate, setCompletionDate)
ATTRIBUTE(NSDate, startDate, startDate, setStartDate)
ATTRIBUTE(NSDate, endDate, endDate, setEndDate)
ATTRIBUTE(NSArray, importantDates, importantDates, setImportantDates)
ATTRIBUTE(NSNumber, allDay, allDay, setAllDay)
ATTRIBUTE(NSString, displayName, displayName, setDisplayName)
ATTRIBUTE(NSArray, alternateNames, alternateNames, setAlternateNames)
ATTRIBUTE(NSString, path, path, setPath)
ATTRIBUTE(NSURL, contentURL, contentURL, setContentURL)
ATTRIBUTE(NSURL, thumbnailURL, thumbnailURL, setThumbnailURL)
ATTRIBUTE(NSData, thumbnailData, thumbnailData, setThumbnailData)
ATTRIBUTE(NSURL, darkThumbnailURL, darkThumbnailURL, setDarkThumbnailURL)
ATTRIBUTE(NSString, relatedUniqueIdentifier, relatedUniqueIdentifier, setRelatedUniqueIdentifier)
ATTRIBUTE(NSString, weakRelatedUniqueIdentifier, weakRelatedUniqueIdentifier, setWeakRelatedUniqueIdentifier)
ATTRIBUTE(NSDate, metadataModificationDate, metadataModificationDate, setMetadataModificationDate)
ATTRIBUTE(NSString, contentType, contentType, setContentType)
ATTRIBUTE(NSArray, contentTypeTree, contentTypeTree, setContentTypeTree)
ATTRIBUTE(NSArray, keywords, keywords, setKeywords)
ATTRIBUTE(NSString, title, title, setTitle)
ATTRIBUTE(NSString, version, version, setVersion)
ATTRIBUTE(NSNumber, userCreated, isUserCreated, setUserCreated)
ATTRIBUTE(NSNumber, userOwned, isUserOwned, setUserOwned)
ATTRIBUTE(NSNumber, userCurated, isUserCurated, setUserCurated)
ATTRIBUTE(NSNumber, rankingHint, rankingHint, setRankingHint)
ATTRIBUTE(NSString, domainIdentifier, domainIdentifier, setDomainIdentifier)
READ(NSString, textContentSummary, textContentSummary)
ATTRIBUTE(NSString, transcribedTextContent, transcribedTextContent, setTranscribedTextContent)
ATTRIBUTE(NSNumber, supportsPhoneCall, supportsPhoneCall, setSupportsPhoneCall)
ATTRIBUTE(NSNumber, supportsNavigation, supportsNavigation, setSupportsNavigation)
ATTRIBUTE(NSString, containerTitle, containerTitle, setContainerTitle)
ATTRIBUTE(NSString, containerDisplayName, containerDisplayName, setContainerDisplayName)
ATTRIBUTE(NSString, containerIdentifier, containerIdentifier, setContainerIdentifier)
ATTRIBUTE(NSNumber, containerOrder, containerOrder, setContainerOrder)
ATTRIBUTE(NSArray, providerDataTypeIdentifiers, providerDataTypeIdentifiers, setProviderDataTypeIdentifiers)
ATTRIBUTE(NSArray, providerFileTypeIdentifiers, providerFileTypeIdentifiers, setProviderFileTypeIdentifiers)
ATTRIBUTE(NSArray, providerInPlaceFileTypeIdentifiers, providerInPlaceFileTypeIdentifiers, setProviderInPlaceFileTypeIdentifiers)
ATTRIBUTE(NSNumber, pixelHeight, pixelHeight, setPixelHeight)
ATTRIBUTE(NSNumber, pixelWidth, pixelWidth, setPixelWidth)
ATTRIBUTE(NSNumber, pixelCount, pixelCount, setPixelCount)
ATTRIBUTE(NSString, colorSpace, colorSpace, setColorSpace)
ATTRIBUTE(NSNumber, bitsPerSample, bitsPerSample, setBitsPerSample)
ATTRIBUTE(NSNumber, flashOn, isFlashOn, setFlashOn)
ATTRIBUTE(NSNumber, focalLength, focalLength, setFocalLength)
ATTRIBUTE(NSNumber, focalLength35mm, isFocalLength35mm, setFocalLength35mm)
ATTRIBUTE(NSString, acquisitionMake, acquisitionMake, setAcquisitionMake)
ATTRIBUTE(NSString, acquisitionModel, acquisitionModel, setAcquisitionModel)
ATTRIBUTE(NSString, cameraOwner, cameraOwner, setCameraOwner)
ATTRIBUTE(NSString, lensModel, lensModel, setLensModel)
ATTRIBUTE(NSNumber, ISOSpeed, ISOSpeed, setISOSpeed)
ATTRIBUTE(NSNumber, orientation, orientation, setOrientation)
ATTRIBUTE(NSArray, layerNames, layerNames, setLayerNames)
ATTRIBUTE(NSNumber, whiteBalance, whiteBalance, setWhiteBalance)
ATTRIBUTE(NSNumber, aperture, aperture, setAperture)
ATTRIBUTE(NSString, profileName, profileName, setProfileName)
ATTRIBUTE(NSNumber, resolutionWidthDPI, resolutionWidthDPI, setResolutionWidthDPI)
ATTRIBUTE(NSNumber, resolutionHeightDPI, resolutionHeightDPI, setResolutionHeightDPI)
ATTRIBUTE(NSNumber, exposureMode, exposureMode, setExposureMode)
ATTRIBUTE(NSNumber, exposureTime, exposureTime, setExposureTime)
ATTRIBUTE(NSString, EXIFVersion, EXIFVersion, setEXIFVersion)
ATTRIBUTE(NSString, EXIFGPSVersion, EXIFGPSVersion, setEXIFGPSVersion)
ATTRIBUTE(NSNumber, hasAlphaChannel, hasAlphaChannel, setHasAlphaChannel)
ATTRIBUTE(NSNumber, redEyeOn, isRedEyeOn, setRedEyeOn)
ATTRIBUTE(NSString, meteringMode, meteringMode, setMeteringMode)
ATTRIBUTE(NSNumber, maxAperture, maxAperture, setMaxAperture)
ATTRIBUTE(NSNumber, fNumber, fNumber, setFNumber)
ATTRIBUTE(NSString, exposureProgram, exposureProgram, setExposureProgram)
ATTRIBUTE(NSString, exposureTimeString, exposureTimeString, setExposureTimeString)
ATTRIBUTE(NSArray, editors, editors, setEditors)
ATTRIBUTE(NSArray, participants, participants, setParticipants)
ATTRIBUTE(NSArray, projects, projects, setProjects)
ATTRIBUTE(NSArray, contentSources, contentSources, setContentSources)
ATTRIBUTE(NSString, comment, comment, setComment)
ATTRIBUTE(NSString, copyright, copyright, setCopyright)
ATTRIBUTE(NSDate, lastUsedDate, lastUsedDate, setLastUsedDate)
ATTRIBUTE(NSDate, contentCreationDate, contentCreationDate, setContentCreationDate)
ATTRIBUTE(NSDate, contentModificationDate, contentModificationDate, setContentModificationDate)
ATTRIBUTE(NSDate, addedDate, addedDate, setAddedDate)
ATTRIBUTE(NSDate, downloadedDate, downloadedDate, setDownloadedDate)
ATTRIBUTE(NSNumber, duration, duration, setDuration)
ATTRIBUTE(NSArray, contactKeywords, contactKeywords, setContactKeywords)
ATTRIBUTE(NSArray, codecs, codecs, setCodecs)
ATTRIBUTE(NSArray, mediaTypes, mediaTypes, setMediaTypes)
ATTRIBUTE(NSNumber, streamable, isStreamable, setStreamable)
ATTRIBUTE(NSNumber, totalBitRate, totalBitRate, setTotalBitRate)
ATTRIBUTE(NSNumber, videoBitRate, videoBitRate, setVideoBitRate)
ATTRIBUTE(NSNumber, audioBitRate, audioBitRate, setAudioBitRate)
ATTRIBUTE(NSNumber, deliveryType, deliveryType, setDeliveryType)
ATTRIBUTE(NSArray, organizations, organizations, setOrganizations)
ATTRIBUTE(NSString, role, role, setRole)
ATTRIBUTE(NSArray, languages, languages, setLanguages)
ATTRIBUTE(NSString, rights, rights, setRights)
ATTRIBUTE(NSArray, publishers, publishers, setPublishers)
ATTRIBUTE(NSArray, contributors, contributors, setContributors)
ATTRIBUTE(NSArray, coverage, coverage, setCoverage)
ATTRIBUTE(NSNumber, rating, rating, setRating)
ATTRIBUTE(NSString, ratingDescription, ratingDescription, setRatingDescription)
ATTRIBUTE(NSNumber, playCount, playCount, setPlayCount)
ATTRIBUTE(NSString, information, information, setInformation)
ATTRIBUTE(NSString, director, director, setDirector)
ATTRIBUTE(NSString, producer, producer, setProducer)
ATTRIBUTE(NSString, genre, genre, setGenre)
ATTRIBUTE(NSArray, performers, performers, setPerformers)
ATTRIBUTE(NSString, originalFormat, originalFormat, setOriginalFormat)
ATTRIBUTE(NSString, originalSource, originalSource, setOriginalSource)
ATTRIBUTE(NSNumber, local, isLocal, setLocal)
ATTRIBUTE(NSNumber, contentRating, contentRating, setContentRating)
ATTRIBUTE(NSURL, URL, URL, setURL)
ATTRIBUTE(NSNumber, audioSampleRate, audioSampleRate, setAudioSampleRate)
ATTRIBUTE(NSNumber, audioChannelCount, audioChannelCount, setAudioChannelCount)
ATTRIBUTE(NSNumber, tempo, tempo, setTempo)
ATTRIBUTE(NSString, keySignature, keySignature, setKeySignature)
ATTRIBUTE(NSString, timeSignature, timeSignature, setTimeSignature)
ATTRIBUTE(NSString, audioEncodingApplication, audioEncodingApplication, setAudioEncodingApplication)
ATTRIBUTE(NSString, composer, composer, setComposer)
ATTRIBUTE(NSString, lyricist, lyricist, setLyricist)
ATTRIBUTE(NSString, album, album, setAlbum)
ATTRIBUTE(NSString, artist, artist, setArtist)
ATTRIBUTE(NSNumber, audioTrackNumber, audioTrackNumber, setAudioTrackNumber)
ATTRIBUTE(NSDate, recordingDate, recordingDate, setRecordingDate)
ATTRIBUTE(NSString, musicalGenre, musicalGenre, setMusicalGenre)
ATTRIBUTE(NSNumber, generalMIDISequence, isGeneralMIDISequence, setGeneralMIDISequence)
ATTRIBUTE(NSString, musicalInstrumentCategory, musicalInstrumentCategory, setMusicalInstrumentCategory)
ATTRIBUTE(NSString, musicalInstrumentName, musicalInstrumentName, setMusicalInstrumentName)
ATTRIBUTE(NSString, accountIdentifier, accountIdentifier, setAccountIdentifier)
ATTRIBUTE(NSArray, accountHandles, accountHandles, setAccountHandles)
ATTRIBUTE(NSData, HTMLContentData, HTMLContentData, setHTMLContentData)
ATTRIBUTE(NSString, textContent, textContent, setTextContent)
ATTRIBUTE(NSArray, authors, authors, setAuthors)
ATTRIBUTE(NSArray, primaryRecipients, primaryRecipients, setPrimaryRecipients)
ATTRIBUTE(NSArray, additionalRecipients, additionalRecipients, setAdditionalRecipients)
ATTRIBUTE(NSArray, hiddenAdditionalRecipients, hiddenAdditionalRecipients, setHiddenAdditionalRecipients)
ATTRIBUTE(NSDictionary, emailHeaders, emailHeaders, setEmailHeaders)
ATTRIBUTE(NSArray, mailboxIdentifiers, mailboxIdentifiers, setMailboxIdentifiers)
ATTRIBUTE(NSArray, authorNames, authorNames, setAuthorNames)
ATTRIBUTE(NSArray, recipientNames, recipientNames, setRecipientNames)
ATTRIBUTE(NSArray, authorEmailAddresses, authorEmailAddresses, setAuthorEmailAddresses)
ATTRIBUTE(NSArray, recipientEmailAddresses, recipientEmailAddresses, setRecipientEmailAddresses)
ATTRIBUTE(NSArray, authorAddresses, authorAddresses, setAuthorAddresses)
ATTRIBUTE(NSArray, recipientAddresses, recipientAddresses, setRecipientAddresses)
ATTRIBUTE(NSArray, phoneNumbers, phoneNumbers, setPhoneNumbers)
ATTRIBUTE(NSArray, emailAddresses, emailAddresses, setEmailAddresses)
ATTRIBUTE(NSArray, instantMessageAddresses, instantMessageAddresses, setInstantMessageAddresses)
ATTRIBUTE(NSNumber, likelyJunk, isLikelyJunk, setLikelyJunk)
READ(NSNumber, isPriority, isPriority)
ATTRIBUTE(NSString, headline, headline, setHeadline)
ATTRIBUTE(NSString, instructions, instructions, setInstructions)
ATTRIBUTE(NSString, thoroughfare, thoroughfare, setThoroughfare)
ATTRIBUTE(NSString, subThoroughfare, subThoroughfare, setSubThoroughfare)
ATTRIBUTE(NSString, postalCode, postalCode, setPostalCode)
ATTRIBUTE(NSString, city, city, setCity)
ATTRIBUTE(NSString, stateOrProvince, stateOrProvince, setStateOrProvince)
ATTRIBUTE(NSString, country, country, setCountry)
ATTRIBUTE(NSString, fullyFormattedAddress, fullyFormattedAddress, setFullyFormattedAddress)
ATTRIBUTE(NSNumber, altitude, altitude, setAltitude)
ATTRIBUTE(NSNumber, latitude, latitude, setLatitude)
ATTRIBUTE(NSNumber, longitude, longitude, setLongitude)
ATTRIBUTE(NSNumber, speed, speed, setSpeed)
ATTRIBUTE(NSDate, timestamp, timestamp, setTimestamp)
ATTRIBUTE(NSNumber, imageDirection, imageDirection, setImageDirection)
ATTRIBUTE(NSString, namedLocation, namedLocation, setNamedLocation)
ATTRIBUTE(NSNumber, GPSTrack, GPSTrack, setGPSTrack)
ATTRIBUTE(NSString, GPSStatus, GPSStatus, setGPSStatus)
ATTRIBUTE(NSString, GPSMeasureMode, GPSMeasureMode, setGPSMeasureMode)
ATTRIBUTE(NSNumber, GPSDOP, GPSDOP, setGPSDOP)
ATTRIBUTE(NSString, GPSMapDatum, GPSMapDatum, setGPSMapDatum)
ATTRIBUTE(NSNumber, GPSDestLatitude, GPSDestLatitude, setGPSDestLatitude)
ATTRIBUTE(NSNumber, GPSDestLongitude, GPSDestLongitude, setGPSDestLongitude)
ATTRIBUTE(NSNumber, GPSDestBearing, GPSDestBearing, setGPSDestBearing)
ATTRIBUTE(NSNumber, GPSDestDistance, GPSDestDistance, setGPSDestDistance)
ATTRIBUTE(NSString, GPSProcessingMethod, GPSProcessingMethod, setGPSProcessingMethod)
ATTRIBUTE(NSString, GPSAreaInformation, GPSAreaInformation, setGPSAreaInformation)
ATTRIBUTE(NSDate, GPSDateStamp, GPSDateStamp, setGPSDateStamp)
ATTRIBUTE(NSNumber, GPSDifferental, GPSDifferental, setGPSDifferental)
#undef ATTRIBUTE
#undef READ
@end

@implementation CSCustomAttributeKey

- (instancetype)initWithKeyName:(NSString *)keyName { return [self initWithKeyName:keyName searchable:YES searchableByDefault:NO unique:NO multiValued:NO]; }

- (instancetype)initWithKeyName:(NSString *)keyName searchable:(BOOL)searchable searchableByDefault:(BOOL)searchableByDefault unique:(BOOL)unique
                    multiValued:(BOOL)multiValued {
    if (!keyName || !CSIsValidKeyName(keyName)) return nil;
    if ((self = [super init])) {
        _keyName = [keyName copy];
        _searchable = searchable;
        _searchableByDefault = searchableByDefault;
        _unique = unique;
        _multiValued = multiValued;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:CSCustomAttributeKey.class] && [_keyName isEqualToString:[object keyName]]; }
- (NSUInteger)hash { return _keyName.hash; }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_keyName forKey:@"keyName"];
    [coder encodeBool:_searchable forKey:@"searchable"];
    [coder encodeBool:_searchableByDefault forKey:@"searchableByDefault"];
    [coder encodeBool:_unique forKey:@"unique"];
    [coder encodeBool:_multiValued forKey:@"multiValued"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithKeyName:[coder decodeObjectOfClass:NSString.class forKey:@"keyName"]
                      searchable:[coder decodeBoolForKey:@"searchable"]
             searchableByDefault:[coder decodeBoolForKey:@"searchableByDefault"]
                          unique:[coder decodeBoolForKey:@"unique"]
                     multiValued:[coder decodeBoolForKey:@"multiValued"]];
}
@end

@implementation CSPerson

- (instancetype)initWithDisplayName:(NSString *)displayName handles:(NSArray<NSString *> *)handles handleIdentifier:(NSString *)handleIdentifier {
    if ((self = [super init])) {
        _displayName = [displayName copy];
        _handles = [handles copy];
        _handleIdentifier = [handleIdentifier copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    CSPerson *copy = [[self.class allocWithZone:zone] initWithDisplayName:_displayName handles:_handles handleIdentifier:_handleIdentifier];
    copy.contactIdentifier = self.contactIdentifier;
    return copy;
}

static BOOL Same(id one, id other) { return one == other || [one isEqual:other]; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:CSPerson.class]) return NO;
    CSPerson *other = object;
    return Same(_displayName, other.displayName) && Same(_handles, other.handles) && Same(_handleIdentifier, other.handleIdentifier)
        && Same(self.contactIdentifier, other.contactIdentifier);
}

- (NSUInteger)hash { return _displayName.hash ^ _handles.hash; }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_displayName forKey:@"displayName"];
    [coder encodeObject:_handles forKey:@"handles"];
    [coder encodeObject:_handleIdentifier forKey:@"handleIdentifier"];
    [coder encodeObject:self.contactIdentifier forKey:@"contactIdentifier"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSSet *strings = [NSSet setWithObjects:NSArray.class, NSString.class, nil];
    self = [self initWithDisplayName:[coder decodeObjectOfClass:NSString.class forKey:@"displayName"]
                             handles:[coder decodeObjectOfClasses:strings forKey:@"handles"]
                    handleIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"handleIdentifier"]];
    self.contactIdentifier = [coder decodeObjectOfClass:NSString.class forKey:@"contactIdentifier"];
    return self;
}
@end

@implementation CSLocalizedString {
    NSString *_text;
}

/// The strings are by the codes of their languages. The one for the user's preferred language is taken.
- (instancetype)initWithLocalizedStrings:(NSDictionary *)localizedStrings {
    if ((self = [super init])) {
        NSString *language = [NSBundle preferredLocalizationsFromArray:localizedStrings.allKeys].firstObject;
        _text = [language ? localizedStrings[language] : nil copy];
    }
    return self;
}

- (NSString *)localizedString { return _text; }
- (NSUInteger)length { return _text.length; }
- (unichar)characterAtIndex:(NSUInteger)index { return [_text characterAtIndex:index]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@implementation NSUserActivity (CSSearchableItemAttributeSet)
static const char contentAttributesKey;
- (CSSearchableItemAttributeSet *)contentAttributeSet { return objc_getAssociatedObject(self, &contentAttributesKey); }
- (void)setContentAttributeSet:(CSSearchableItemAttributeSet *)value {
    objc_setAssociatedObject(self, &contentAttributesKey, value, OBJC_ASSOCIATION_COPY);
}
@end
