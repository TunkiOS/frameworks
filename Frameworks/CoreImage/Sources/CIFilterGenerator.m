// Generators: filters joined into one, whose inputs and output are those that were exported.
#import "Internal.h"

/// One object's output that another object's input takes.
HIDDEN @interface CIFXConnection : NSObject <NSSecureCoding>
@property id source, target;
@property NSString *sourceKey, *targetKey;
@end

@implementation CIFXConnection
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.source forKey:@"source"];
    [coder encodeObject:self.sourceKey forKey:@"sourceKey"];
    [coder encodeObject:self.target forKey:@"target"];
    [coder encodeObject:self.targetKey forKey:@"targetKey"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        NSSet *classes = [NSSet setWithObjects:CIFilter.class, CIImage.class, CIColor.class, CIVector.class, NSNumber.class, nil];
        self.source = [coder decodeObjectOfClasses:classes forKey:@"source"];
        self.sourceKey = [coder decodeObjectOfClass:NSString.class forKey:@"sourceKey"];
        self.target = [coder decodeObjectOfClasses:classes forKey:@"target"];
        self.targetKey = [coder decodeObjectOfClass:NSString.class forKey:@"targetKey"];
    }
    return self;
}
- (CIFXConnection *)from:(id)source to:(id)target {
    CIFXConnection *copy = [CIFXConnection new];
    copy.source = source;
    copy.sourceKey = self.sourceKey;
    copy.target = target;
    copy.targetKey = self.targetKey;
    return copy;
}
@end

/// A generator's connections, and its exported keys: the target and its key, by the exported name.
HIDDEN @interface CIFXGraph : NSObject
@property NSMutableArray<CIFXConnection *> *connections;
@property NSMutableDictionary<NSString *, CIFXConnection *> *exported;
@property NSMutableDictionary<NSString *, NSDictionary *> *attributes;
@property NSDictionary *classAttributes;
@end

@implementation CIFXGraph

- (instancetype)init {
    if ((self = [super init])) {
        self.connections = [NSMutableArray array];
        self.exported = [NSMutableDictionary dictionary];
        self.attributes = [NSMutableDictionary dictionary];
        self.classAttributes = @{};
    }
    return self;
}

/// The same graph; with filters of its own, or the same ones.
- (CIFXGraph *)copyWithOwnFilters:(BOOL)own {
    CIFXGraph *copy = [CIFXGraph new];
    NSMapTable *copies = [NSMapTable strongToStrongObjectsMapTable];
    if (own) copies = [[NSMapTable alloc] initWithKeyOptions:NSPointerFunctionsObjectPointerPersonality valueOptions:NSPointerFunctionsStrongMemory capacity:8];
    id (^other)(id) = ^id(id object) {
        if (!own || ![object isKindOfClass:CIFilter.class]) return object;
        id made = [copies objectForKey:object];
        if (!made) [copies setObject:made = [object copy] forKey:object];
        return made;
    };
    for (CIFXConnection *each in self.connections) [copy.connections addObject:[each from:other(each.source) to:other(each.target)]];
    [self.exported enumerateKeysAndObjectsUsingBlock:^(NSString *name, CIFXConnection *each, BOOL *stop) { copy.exported[name] = [each from:nil to:other(each.target)]; }];
    copy.attributes = [self.attributes mutableCopy];
    copy.classAttributes = self.classAttributes;
    return copy;
}

/// The value an object has for a key, once what it is connected to has been handed to it.
- (id)valueOf:(id)object key:(NSString *)key depth:(int)depth {
    if (!key) return object;
    if (![key hasPrefix:@"input"] && depth < 100)
        for (CIFXConnection *each in self.connections) if (each.target == object) [object setValue:[self valueOf:each.source key:each.sourceKey depth:depth + 1] forKey:each.targetKey];
    return [object valueForKey:key];
}

@end

/// The filter a generator makes.
HIDDEN @interface CIFilterGeneratorCIFilter : CIFilter
@property CIFXGraph *graph;
@end

@implementation CIFilterGeneratorCIFilter

- (NSArray<NSString *> *)keys:(BOOL)outputs {
    NSMutableArray *keys = [NSMutableArray array];
    [self.graph.exported enumerateKeysAndObjectsUsingBlock:^(NSString *name, CIFXConnection *each, BOOL *stop) {
        if ([each.targetKey hasPrefix:@"output"] == outputs) [keys addObject:name];
    }];
    return [keys sortedArrayUsingSelector:@selector(compare:)];
}

- (NSArray<NSString *> *)inputKeys { return [self keys:NO]; }
- (NSArray<NSString *> *)outputKeys { return [self keys:YES]; }
- (void)setDefaults { for (CIFXConnection *each in self.graph.connections) if ([each.target isKindOfClass:CIFilter.class]) [each.target setDefaults]; }

- (id)valueForKey:(NSString *)key {
    CIFXConnection *found = self.graph.exported[key];
    return found ? [self.graph valueOf:found.target key:found.targetKey depth:0] : [super valueForKey:key];
}

- (void)setValue:(id)value forKey:(NSString *)key {
    CIFXConnection *found = self.graph.exported[key];
    if (found) [found.target setValue:value forKey:found.targetKey];
    else [super setValue:value forKey:key];
}

- (CIImage *)outputImage { return self.graph.exported[kCIOutputImageKey] ? [self valueForKey:kCIOutputImageKey] : nil; }

- (NSDictionary<NSString *, id> *)attributes {
    NSMutableDictionary *all = [[super attributes] mutableCopy];
    for (NSString *key in self.inputKeys) {
        CIFXConnection *found = self.graph.exported[key];
        NSMutableDictionary *one = [NSMutableDictionary dictionary];
        if ([found.target isKindOfClass:CIFilter.class]) [one addEntriesFromDictionary:((CIFilter *)found.target).attributes[found.targetKey]];
        [one addEntriesFromDictionary:self.graph.attributes[key]];
        all[key] = one;
    }
    [all addEntriesFromDictionary:self.graph.classAttributes];
    return all;
}

- (id)copyWithZone:(NSZone *)zone {
    CIFilterGeneratorCIFilter *copy = [CIFilterGeneratorCIFilter new];
    copy.graph = [self.graph copyWithOwnFilters:YES];
    return copy;
}

@end

@implementation CIFilterGenerator

static CIFXGraph *Graph(CIFilterGenerator *generator) { return (__bridge CIFXGraph *)(void *)generator->_filterGeneratorStruct; }

+ (CIFilterGenerator *)filterGenerator { return [self new]; }
+ (CIFilterGenerator *)filterGeneratorWithContentsOfURL:(NSURL *)aURL { return [[self alloc] initWithContentsOfURL:aURL]; }

- (instancetype)init {
    if ((self = [super init])) _filterGeneratorStruct = (void *)CFBridgingRetain([CIFXGraph new]);
    return self;
}

- (id)initWithContentsOfURL:(NSURL *)aURL {
    NSData *data = aURL ? [NSData dataWithContentsOfURL:aURL] : nil;
    return data ? [NSKeyedUnarchiver unarchivedObjectOfClass:CIFilterGenerator.class fromData:data error:NULL] : nil;
}

- (void)dealloc { if (_filterGeneratorStruct) CFRelease((void *)_filterGeneratorStruct); }

- (void)connectObject:(id)sourceObject withKey:(NSString *)sourceKey toObject:(id)targetObject withKey:(NSString *)targetKey {
    CIFXConnection *made = [CIFXConnection new];
    made.source = sourceObject;
    made.sourceKey = sourceKey;
    made.target = targetObject;
    made.targetKey = targetKey;
    [Graph(self).connections addObject:made];
}

- (void)disconnectObject:(id)sourceObject withKey:(NSString *)sourceKey toObject:(id)targetObject withKey:(NSString *)targetKey {
    NSIndexSet *gone = [Graph(self).connections indexesOfObjectsPassingTest:^BOOL(CIFXConnection *each, NSUInteger index, BOOL *stop) {
        return each.source == sourceObject && each.target == targetObject && [each.targetKey isEqual:targetKey] && (each.sourceKey == sourceKey || [each.sourceKey isEqual:sourceKey]);
    }];
    [Graph(self).connections removeObjectsAtIndexes:gone];
}

- (void)exportKey:(NSString *)key fromObject:(id)targetObject withName:(NSString *)exportedKeyName {
    CIFXConnection *made = [CIFXConnection new];
    made.target = targetObject;
    made.targetKey = key;
    Graph(self).exported[exportedKeyName ?: key] = made;
}

- (void)removeExportedKey:(NSString *)exportedKeyName {
    [Graph(self).exported removeObjectForKey:exportedKeyName];
    [Graph(self).attributes removeObjectForKey:exportedKeyName];
}

- (NSDictionary *)exportedKeys {
    NSMutableDictionary *all = [NSMutableDictionary dictionary];
    [Graph(self).exported enumerateKeysAndObjectsUsingBlock:^(NSString *name, CIFXConnection *each, BOOL *stop) {
        NSMutableDictionary *one = [NSMutableDictionary dictionaryWithDictionary:Graph(self).attributes[name]];
        one[kCIFilterGeneratorExportedKey] = each.targetKey;
        one[kCIFilterGeneratorExportedKeyTargetObject] = each.target;
        all[name] = @[one];
    }];
    return all;
}

- (void)setAttributes:(NSDictionary *)attributes forExportedKey:(NSString *)key { Graph(self).attributes[key] = [attributes copy]; }
- (NSDictionary *)classAttributes { return Graph(self).classAttributes; }
- (void)setClassAttributes:(NSDictionary *)attributes { Graph(self).classAttributes = [attributes copy]; }

- (CIFilter *)filter {
    CIFilterGeneratorCIFilter *filter = [CIFilterGeneratorCIFilter new];
    filter.graph = [Graph(self) copyWithOwnFilters:YES];
    return filter;
}

- (CIFilter *)filterWithName:(NSString *)name { return self.filter; }
- (void)registerFilterName:(NSString *)name { [CIFilter registerFilterName:name constructor:self classAttributes:self.classAttributes]; }

- (BOOL)writeToURL:(NSURL *)aURL atomically:(BOOL)flag {
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:NULL];
    return [data writeToURL:aURL atomically:flag];
}

- (id)copyWithZone:(NSZone *)zone {
    CIFilterGenerator *copy = [self.class new];
    CFRelease((void *)copy->_filterGeneratorStruct);
    copy->_filterGeneratorStruct = (void *)CFBridgingRetain([Graph(self) copyWithOwnFilters:NO]);
    return copy;
}

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    CIFXGraph *graph = Graph(self);
    [coder encodeObject:graph.connections forKey:@"connections"];
    [coder encodeObject:graph.exported forKey:@"exported"];
    [coder encodeObject:graph.attributes forKey:@"attributes"];
    [coder encodeObject:graph.classAttributes forKey:@"classAttributes"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        NSSet *classes = [NSSet setWithObjects:NSArray.class, NSDictionary.class, NSString.class, NSNumber.class, CIFXConnection.class, CIVector.class, CIColor.class, nil];
        CIFXGraph *graph = Graph(self);
        [graph.connections addObjectsFromArray:[coder decodeObjectOfClasses:classes forKey:@"connections"]];
        [graph.exported addEntriesFromDictionary:[coder decodeObjectOfClasses:classes forKey:@"exported"]];
        [graph.attributes addEntriesFromDictionary:[coder decodeObjectOfClasses:classes forKey:@"attributes"]];
        graph.classAttributes = [coder decodeObjectOfClasses:classes forKey:@"classAttributes"] ?: @{};
    }
    return self;
}

@end
