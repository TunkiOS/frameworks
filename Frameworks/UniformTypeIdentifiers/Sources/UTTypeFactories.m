#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

// UTType's factory methods. A type has one object, which Swift finds (UTType.swift).

extern UTType *UTTypeForIdentifier(NSString *identifier, bool allowUndeclared) __attribute__((visibility("hidden")));
extern UTType *UTTypeForConstant(NSString *identifier) __attribute__((visibility("hidden")));
extern UTType *UTTypeForTag(NSString *tag, NSString *tagClass, NSString *supertype) __attribute__((visibility("hidden")));

static NSString *const Data = @"public.data";

@implementation UTType (Identifiers)

+ (instancetype)typeWithIdentifier:(NSString *)identifier { return UTTypeForIdentifier(identifier, false); }

+ (instancetype)typeWithIdentifier:(NSString *)identifier allowUndeclared:(BOOL)allowUndeclared {
    return UTTypeForIdentifier(identifier, allowUndeclared);
}

+ (instancetype)typeWithFilenameExtension:(NSString *)filenameExtension {
    return UTTypeForTag(filenameExtension, UTTagClassFilenameExtension, Data);
}

+ (instancetype)typeWithFilenameExtension:(NSString *)filenameExtension conformingToType:(UTType *)supertype {
    return UTTypeForTag(filenameExtension, UTTagClassFilenameExtension, supertype.identifier);
}

+ (instancetype)typeWithMIMEType:(NSString *)mimeType { return UTTypeForTag(mimeType, UTTagClassMIMEType, Data); }

+ (instancetype)typeWithMIMEType:(NSString *)mimeType conformingToType:(UTType *)supertype {
    return UTTypeForTag(mimeType, UTTagClassMIMEType, supertype.identifier);
}

@end

@implementation UTType (Tags)

+ (instancetype)typeWithTag:(NSString *)tag tagClass:(NSString *)tagClass conformingToType:(UTType *)supertype {
    return UTTypeForTag(tag, tagClass, supertype.identifier);
}

@end

@implementation UTType (LocalConstants)

+ (UTType *)exportedTypeWithIdentifier:(NSString *)identifier { return UTTypeForConstant(identifier); }

+ (UTType *)exportedTypeWithIdentifier:(NSString *)identifier conformingToType:(UTType *)parentType {
    return UTTypeForConstant(identifier);
}

+ (UTType *)importedTypeWithIdentifier:(NSString *)identifier { return UTTypeForConstant(identifier); }

+ (UTType *)importedTypeWithIdentifier:(NSString *)identifier conformingToType:(UTType *)parentType {
    return UTTypeForConstant(identifier);
}

@end
