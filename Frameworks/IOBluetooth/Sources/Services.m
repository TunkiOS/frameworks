#import "Bridge.h"

// The descriptions of services: identifiers, elements, attributes and records.

/// An identifier is data of its bytes.
@implementation IOBluetoothSDPUUID

// NSData's own initializer makes data of its private classes, and raises for others. It has nothing to set up here.
- (instancetype)init { return self; }

+ (instancetype)uuidWithBytes:(const void *)bytes length:(unsigned int)length {
    return bytes ? [[self alloc] initWithBytes:bytes length:length] : nil;
}

+ (instancetype)uuidWithData:(NSData *)data {
    return data ? [[self alloc] initWithBytes:data.bytes length:data.length] : nil;
}

// NSData's initializers of these names make identifiers too.
- (instancetype)initWithData:(NSData *)data { return [self initWithBytes:data.bytes length:data.length]; }

- (instancetype)initWithBytes:(const void *)bytes length:(NSUInteger)length {
    if (length != 2 && length != 4 && length != 16) return nil;
    if ((self = [self init])) mUUIDData = [NSData dataWithBytes:bytes length:length];
    return self;
}

+ (instancetype)uuid16:(BluetoothSDPUUID16)uuid16 { return [[self alloc] initWithUUID16:uuid16]; }
+ (instancetype)uuid32:(BluetoothSDPUUID32)uuid32 { return [[self alloc] initWithUUID32:uuid32]; }
+ (instancetype)withSDPUUIDRef:(IOBluetoothSDPUUIDRef)uuid { return (__bridge IOBluetoothSDPUUID *)(void *)uuid; }
- (IOBluetoothSDPUUIDRef)getSDPUUIDRef { return (IOBluetoothSDPUUIDRef)(__bridge void *)self; }

- (instancetype)initWithUUID16:(BluetoothSDPUUID16)uuid16 {
    uint16_t bytes = CFSwapInt16HostToBig(uuid16);
    return [self initWithBytes:&bytes length:sizeof bytes];
}

- (instancetype)initWithUUID32:(BluetoothSDPUUID32)uuid32 {
    uint32_t bytes = CFSwapInt32HostToBig(uuid32);
    return [self initWithBytes:&bytes length:sizeof bytes];
}

- (NSUInteger)length { return mUUIDData.length; }
- (const void *)bytes { return mUUIDData.bytes; }

- (instancetype)getUUIDWithLength:(unsigned int)newLength {
    NSData *data = BTWidenedUUID(mUUIDData, newLength);
    return data ? [IOBluetoothSDPUUID uuidWithData:data] : nil;
}

- (BOOL)isEqualToUUID:(IOBluetoothSDPUUID *)otherUUID { return otherUUID && BTSameUUID(mUUIDData, otherUUID); }

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:[IOBluetoothSDPUUID class]] ? [self isEqualToUUID:object] : [mUUIDData isEqual:object];
}

// The same for every length of one identifier.
- (NSUInteger)hash { return BTWidenedUUID(mUUIDData, 16).hash; }
- (id)copyWithZone:(NSZone *)zone { return self; }

+ (BOOL)supportsSecureCoding { return YES; }
- (Class)classForCoder { return [IOBluetoothSDPUUID class]; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeDataObject:mUUIDData]; }

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSData *data = [coder decodeDataObject];
    return data ? [self initWithData:data] : nil;
}

@end

@implementation IOBluetoothSDPDataElement {
    id _model;
}

+ (instancetype)withElementValue:(NSObject *)element { return [[self alloc] initWithElementValue:element]; }

+ (instancetype)withType:(BluetoothSDPDataElementTypeDescriptor)type
          sizeDescriptor:(BluetoothSDPDataElementSizeDescriptor)sizeDescriptor
                    size:(uint32_t)size
                   value:(NSObject *)value {
    return [[self alloc] initWithType:type sizeDescriptor:sizeDescriptor size:size value:value];
}

+ (instancetype)elementWithModel:(id)model {
    NSDictionary *parts = BTElementParts(model);
    BluetoothSDPDataElementTypeDescriptor type = [parts[@"kind"] unsignedCharValue];
    id value = parts[@"value"];
    if (type == kBluetoothSDPDataElementTypeUUID) {
        value = [IOBluetoothSDPUUID uuidWithData:value];
    } else if ([value isKindOfClass:[NSArray class]]) {
        NSMutableArray *elements = [NSMutableArray array];
        for (id element in value) [elements addObject:[self elementWithModel:element]];
        value = elements;
    }
    return [self withType:type sizeDescriptor:[parts[@"descriptor"] unsignedCharValue] size:[parts[@"size"] unsignedIntValue] value:value];
}

+ (instancetype)withSDPDataElementRef:(IOBluetoothSDPDataElementRef)element { return (__bridge IOBluetoothSDPDataElement *)(void *)element; }
- (IOBluetoothSDPDataElementRef)getSDPDataElementRef { return (IOBluetoothSDPDataElementRef)(__bridge void *)self; }

/// Makes an element for a value of one of the classes elements are made of, or gives nil.
///
/// QUIRK: every number has 4 bytes and is unsigned, whatever its value, as on macOS 27. A dictionary with
/// DataElementType, DataElementSize and DataElementValue says otherwise. Pinned by the elements in Tests/main.swift.
- (instancetype)initWithElementValue:(NSObject *)element {
    BluetoothSDPDataElementTypeDescriptor type;
    NSUInteger size = 0;
    id value = element;
    if ([element isKindOfClass:[NSDictionary class]]) {
        NSNumber *given = [(NSDictionary *)element objectForKey:@"DataElementType"];
        if (![given isKindOfClass:[NSNumber class]]) return nil;
        value = [(NSDictionary *)element objectForKey:@"DataElementValue"];
        NSNumber *givenSize = [(NSDictionary *)element objectForKey:@"DataElementSize"];
        IOBluetoothSDPDataElement *plain = value ? [IOBluetoothSDPDataElement withElementValue:value] : nil;
        if (value && !plain) return nil;
        type = given.unsignedCharValue;
        size = givenSize ? givenSize.unsignedIntegerValue : plain.getSize;
        value = plain.getValue;
    } else if ([element isKindOfClass:[NSNumber class]]) {
        BOOL isFlag = CFGetTypeID((__bridge CFTypeRef)element) == CFBooleanGetTypeID();
        type = isFlag ? kBluetoothSDPDataElementTypeBoolean : kBluetoothSDPDataElementTypeUnsignedInt;
        size = isFlag ? 1 : 4;
    } else if ([element isKindOfClass:[NSString class]]) {
        type = kBluetoothSDPDataElementTypeString;
        size = [(NSString *)element lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    } else if ([element isKindOfClass:[NSData class]]) {
        type = kBluetoothSDPDataElementTypeUUID;
        value = [IOBluetoothSDPUUID uuidWithData:(NSData *)element];
        size = [(NSData *)element length];
    } else if ([element isKindOfClass:[NSArray class]]) {
        type = kBluetoothSDPDataElementTypeDataElementSequence;
        NSMutableArray *elements = [NSMutableArray array];
        for (id member in (NSArray *)element) {
            BOOL isElement = [member isKindOfClass:[IOBluetoothSDPDataElement class]];
            IOBluetoothSDPDataElement *made = isElement ? member : [IOBluetoothSDPDataElement withElementValue:member];
            if (!made) return nil;
            [elements addObject:made];
            size += BTEncodedLength(made.getSize, made.getSizeDescriptor);
        }
        value = elements;
    } else {
        return nil;
    }
    NSInteger sizeDescriptor = BTSizeDescriptor(type, size);
    return sizeDescriptor < 0 ? nil : [self initWithType:type sizeDescriptor:sizeDescriptor size:(uint32_t)size value:value];
}

- (instancetype)initWithType:(BluetoothSDPDataElementTypeDescriptor)type
              sizeDescriptor:(BluetoothSDPDataElementSizeDescriptor)sizeDescriptor
                        size:(uint32_t)size
                       value:(NSObject *)value {
    if ((self = [super init])) {
        mTypeDescriptor = type;
        mSizeDescriptor = sizeDescriptor;
        mSize = size;
        mValue = value;
        id content = value;
        if ([value isKindOfClass:[NSArray class]]) {
            content = [NSMutableArray array];
            for (id element in (NSArray *)value) {
                if ([element isKindOfClass:[IOBluetoothSDPDataElement class]]) [content addObject:[element model]];
            }
        }
        _model = BTElementCreate(type, sizeDescriptor, content);
    }
    return self;
}

- (id)model { return _model; }
- (BluetoothSDPDataElementTypeDescriptor)getTypeDescriptor { return mTypeDescriptor; }
- (BluetoothSDPDataElementSizeDescriptor)getSizeDescriptor { return mSizeDescriptor; }
- (uint32_t)getSize { return mSize; }
- (NSObject *)getValue { return mValue; }

- (id)valueOfClass:(Class)class { return [mValue isKindOfClass:class] ? mValue : nil; }
- (NSNumber *)getNumberValue { return [self valueOfClass:[NSNumber class]]; }
- (NSData *)getDataValue { return [self valueOfClass:[NSData class]]; }
- (NSString *)getStringValue { return [self valueOfClass:[NSString class]]; }
- (NSArray *)getArrayValue { return [self valueOfClass:[NSArray class]]; }
- (IOBluetoothSDPUUID *)getUUIDValue { return [self valueOfClass:[IOBluetoothSDPUUID class]]; }

- (BOOL)containsDataElement:(IOBluetoothSDPDataElement *)element { return element && BTElementContains(_model, element->_model); }
- (BOOL)containsValue:(NSObject *)value { return [self containsDataElement:[IOBluetoothSDPDataElement withElementValue:value]]; }

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:[IOBluetoothSDPDataElement class]] && BTElementIsEqual(_model, ((IOBluetoothSDPDataElement *)object)->_model);
}
- (NSUInteger)hash { return mTypeDescriptor; }
- (NSString *)description { return BTElementDescription(_model); }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeValueOfObjCType:@encode(uint8_t) at:&mTypeDescriptor];
    [coder encodeValueOfObjCType:@encode(uint8_t) at:&mSizeDescriptor];
    [coder encodeValueOfObjCType:@encode(uint32_t) at:&mSize];
    [coder encodeObject:mValue forKey:@"Value"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    uint8_t type = 0, sizeDescriptor = 0;
    uint32_t size = 0;
    [coder decodeValueOfObjCType:@encode(uint8_t) at:&type size:sizeof type];
    [coder decodeValueOfObjCType:@encode(uint8_t) at:&sizeDescriptor size:sizeof sizeDescriptor];
    [coder decodeValueOfObjCType:@encode(uint32_t) at:&size size:sizeof size];
    NSSet *classes = [NSSet setWithObjects:[NSNumber class], [NSString class], [NSArray class], [IOBluetoothSDPUUID class],
                                           [IOBluetoothSDPDataElement class], nil];
    return [self initWithType:type sizeDescriptor:sizeDescriptor size:size value:[coder decodeObjectOfClasses:classes forKey:@"Value"]];
}

@end

@implementation IOBluetoothSDPServiceAttribute

+ (instancetype)withID:(BluetoothSDPServiceAttributeID)attributeID attributeElementValue:(NSObject *)value {
    return [[self alloc] initWithID:attributeID attributeElementValue:value];
}

+ (instancetype)withID:(BluetoothSDPServiceAttributeID)attributeID attributeElement:(IOBluetoothSDPDataElement *)element {
    return [[self alloc] initWithID:attributeID attributeElement:element];
}

- (instancetype)initWithID:(BluetoothSDPServiceAttributeID)attributeID attributeElementValue:(NSObject *)value {
    return [self initWithID:attributeID attributeElement:[IOBluetoothSDPDataElement withElementValue:value]];
}

- (instancetype)initWithID:(BluetoothSDPServiceAttributeID)attributeID attributeElement:(IOBluetoothSDPDataElement *)element {
    if (!element) return nil;
    if ((self = [super init])) {
        mAttributeID = attributeID;
        mAttributeDataElement = element;
        mAttributeIDDataElement = [IOBluetoothSDPDataElement withType:kBluetoothSDPDataElementTypeUnsignedInt sizeDescriptor:1 size:2 value:@(attributeID)];
    }
    return self;
}

- (BluetoothSDPServiceAttributeID)getAttributeID { return mAttributeID; }
- (IOBluetoothSDPDataElement *)getDataElement { return mAttributeDataElement; }
- (IOBluetoothSDPDataElement *)getIDDataElement { return mAttributeIDDataElement; }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeValueOfObjCType:@encode(uint16_t) at:&mAttributeID];
    [coder encodeObject:mAttributeDataElement];
    [coder encodeObject:mAttributeIDDataElement];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    uint16_t attributeID = 0;
    [coder decodeValueOfObjCType:@encode(uint16_t) at:&attributeID size:sizeof attributeID];
    id element = [coder decodeObject];
    [coder decodeObject];
    return [self initWithID:attributeID attributeElement:[element isKindOfClass:[IOBluetoothSDPDataElement class]] ? element : nil];
}

@end

@implementation IOBluetoothSDPServiceRecord {
    id _model;
    id _publication;
}

+ (instancetype)recordWithModel:(id)model device:(IOBluetoothDevice *)device {
    NSMutableDictionary *elements = [NSMutableDictionary dictionary];
    [BTRecordElements(model) enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, id element, BOOL *stop) {
        elements[key] = [IOBluetoothSDPDataElement elementWithModel:element];
    }];
    return [self withServiceDictionary:elements device:device];
}

// The keys are numbers, or text that begins with a number in hexadecimal; others, such as LocalAttributes, are not of the
// record. A channel or port that is in use is replaced, and the record that this gives has the new one.
+ (instancetype)publishedServiceRecordWithDictionary:(NSDictionary *)serviceDict {
    NSMutableDictionary *elements = [NSMutableDictionary dictionary];
    for (id key in serviceDict) {
        int32_t number = [key isKindOfClass:[NSString class]] ? BTAttributeNumber(key) : [key isKindOfClass:[NSNumber class]] ? [key intValue] : -1;
        if (number < 0 || number > 0xFFFF) continue;
        id value = serviceDict[key];
        IOBluetoothSDPDataElement *element =
            [value isKindOfClass:[IOBluetoothSDPDataElement class]] ? value : [IOBluetoothSDPDataElement withElementValue:value];
        if (!element) return nil;
        elements[@(number)] = element;
    }
    if (elements.count == 0) return nil;
    IOBluetoothSDPServiceRecord *asked = [self withServiceDictionary:elements device:nil];
    id publication = BTPublish(asked->_model);
    if (!publication) return nil;
    IOBluetoothSDPServiceRecord *record = [self recordWithModel:BTPublishedRecord(publication) device:nil];
    record->_publication = publication;
    return record;
}

// The service stays when this object goes: it ends with the program, or here.
- (IOReturn)removeServiceRecord {
    id publication;
    @synchronized(self) {
        publication = _publication;
        _publication = nil;
    }
    return publication ? BTUnpublish(publication) : kIOReturnNotFound;
}

+ (instancetype)withServiceDictionary:(NSDictionary *)serviceDict device:(IOBluetoothDevice *)device {
    return [[self alloc] initWithServiceDictionary:serviceDict device:device];
}

- (instancetype)initWithServiceDictionary:(NSDictionary *)serviceDict device:(IOBluetoothDevice *)device {
    if (!serviceDict) return nil;
    if ((self = [super init])) {
        mAttributeDictionary = [serviceDict copy];
        mDeviceForService = device;
        NSMutableDictionary *models = [NSMutableDictionary dictionary];
        [serviceDict enumerateKeysAndObjectsUsingBlock:^(id key, id element, BOOL *stop) {
            if ([element isKindOfClass:[IOBluetoothSDPDataElement class]]) models[key] = [element model];
        }];
        _model = BTRecordCreate(models);
    }
    return self;
}

+ (instancetype)withSDPServiceRecordRef:(IOBluetoothSDPServiceRecordRef)record { return (__bridge IOBluetoothSDPServiceRecord *)(void *)record; }
- (IOBluetoothSDPServiceRecordRef)getSDPServiceRecordRef { return (IOBluetoothSDPServiceRecordRef)(__bridge void *)self; }

- (IOBluetoothDevice *)device { return mDeviceForService; }
- (IOBluetoothDevice *)getDevice { return mDeviceForService; }
- (NSDictionary *)attributes { return mAttributeDictionary; }
- (NSDictionary *)getAttributes { return mAttributeDictionary; }
- (IOBluetoothSDPDataElement *)getAttributeDataElement:(BluetoothSDPServiceAttributeID)attributeID { return mAttributeDictionary[@(attributeID)]; }
- (NSString *)getServiceName { return BTRecordName(_model); }
- (uint16_t)handsFreeSupportedFeatures { return (uint16_t)BTRecordHandsFreeFeatures(_model); }

- (NSArray *)sortedAttributes {
    if (!sortedAttributes) {
        NSMutableArray *attributes = [NSMutableArray array];
        for (NSNumber *key in [mAttributeDictionary.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
            [attributes addObject:[IOBluetoothSDPServiceAttribute withID:key.unsignedShortValue attributeElement:mAttributeDictionary[key]]];
        }
        sortedAttributes = attributes;
    }
    return sortedAttributes;
}

- (IOReturn)getRFCOMMChannelID:(BluetoothRFCOMMChannelID *)channelID {
    uint64_t value;
    if (!channelID) return kIOReturnBadArgument;
    if (!BTRecordParameter(_model, kBluetoothSDPUUID16RFCOMM, &value)) return kIOReturnNotFound;
    *channelID = (BluetoothRFCOMMChannelID)value;
    return kIOReturnSuccess;
}

- (IOReturn)getL2CAPPSM:(BluetoothL2CAPPSM *)outPSM {
    uint64_t value;
    if (!outPSM) return kIOReturnBadArgument;
    if (!BTRecordParameter(_model, kBluetoothSDPUUID16L2CAP, &value)) return kIOReturnNotFound;
    *outPSM = (BluetoothL2CAPPSM)value;
    return kIOReturnSuccess;
}

- (IOReturn)getServiceRecordHandle:(BluetoothSDPServiceRecordHandle *)outHandle {
    uint64_t value;
    if (!outHandle) return kIOReturnBadArgument;
    if (!BTRecordHandle(_model, &value)) return kIOReturnNotFound;
    *outHandle = (BluetoothSDPServiceRecordHandle)value;
    return kIOReturnSuccess;
}

- (BOOL)matchesUUID16:(BluetoothSDPUUID16)uuid16 { return [self matchesUUIDArray:@[ [IOBluetoothSDPUUID uuid16:uuid16] ]]; }
- (BOOL)matchesUUIDArray:(NSArray *)uuidArray { return uuidArray && BTRecordContainsAll(_model, uuidArray); }

// Each member is an array of identifiers, and one that the record has all of is enough.
- (BOOL)matchesSearchArray:(NSArray *)searchArray {
    for (NSArray *uuids in searchArray) {
        if ([self matchesUUIDArray:uuids]) return YES;
    }
    return NO;
}

- (BOOL)hasServiceFromArray:(NSArray *)array {
    for (id uuid in array) {
        if ([self matchesUUIDArray:@[ uuid ]]) return YES;
    }
    return NO;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Address: %p\nServiceName: %@\nAttributes: %@\n", self, self.getServiceName, mAttributeDictionary];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:mAttributeDictionary forKey:@"Attributes"];
    [coder encodeObject:mDeviceForService forKey:@"Device"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSSet *classes = [NSSet setWithObjects:[NSDictionary class], [NSNumber class], [NSString class], [IOBluetoothSDPDataElement class], nil];
    return [self initWithServiceDictionary:[coder decodeObjectOfClasses:classes forKey:@"Attributes"]
                                    device:[coder decodeObjectOfClass:[IOBluetoothDevice class] forKey:@"Device"]];
}

@end
