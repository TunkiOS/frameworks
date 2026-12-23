#import "Internal.h"

// What a file says beyond its pages' contents, read through Core Graphics.

/// How deep arrays and dictionaries are followed. A file can hold ones that contain themselves.
enum { MaximumDepth = 8 };

static NSString *Text(CGPDFStringRef string) { return CFBridgingRelease(CGPDFStringCopyTextString(string)) ?: @""; }

/// An object of a file as one of ours: a name begins with a slash, and streams are left out.
static id Value(CGPDFObjectRef object, NSInteger depth) {
    if (!object || depth > MaximumDepth) return nil;
    switch (CGPDFObjectGetType(object)) {
    case kCGPDFObjectTypeBoolean: { CGPDFBoolean v = 0; CGPDFObjectGetValue(object, kCGPDFObjectTypeBoolean, &v); return @((BOOL)v); }
    case kCGPDFObjectTypeInteger: { CGPDFInteger v = 0; CGPDFObjectGetValue(object, kCGPDFObjectTypeInteger, &v); return @(v); }
    case kCGPDFObjectTypeReal: { CGPDFReal v = 0; CGPDFObjectGetValue(object, kCGPDFObjectTypeReal, &v); return @(v); }
    case kCGPDFObjectTypeName: { const char *v = ""; CGPDFObjectGetValue(object, kCGPDFObjectTypeName, &v); return [NSString stringWithFormat:@"/%s", v]; }
    case kCGPDFObjectTypeString: { CGPDFStringRef v = NULL; CGPDFObjectGetValue(object, kCGPDFObjectTypeString, &v); return Text(v); }
    case kCGPDFObjectTypeArray: {
        CGPDFArrayRef v = NULL;
        CGPDFObjectGetValue(object, kCGPDFObjectTypeArray, &v);
        NSMutableArray *result = [NSMutableArray new];
        for (size_t i = 0; i < CGPDFArrayGetCount(v); i++) {
            CGPDFObjectRef item = NULL;
            [result addObject:(CGPDFArrayGetObject(v, i, &item) ? Value(item, depth + 1) : nil) ?: NSNull.null];
        }
        return result;
    }
    default: return nil;
    }
}
static id ValueForKey(CGPDFDictionaryRef dictionary, const char *key) {
    CGPDFObjectRef object = NULL;
    return dictionary && CGPDFDictionaryGetObject(dictionary, key, &object) ? Value(object, 0) : nil;
}
static BOOL IsNumbers(id value, NSUInteger count) {
    if (![value isKindOfClass:NSArray.class] || (count && [value count] != count)) return NO;
    for (id item in value) if (![item isKindOfClass:NSNumber.class]) return NO;
    return YES;
}
static NSDate *Date(CGPDFDictionaryRef dictionary, const char *key) {
    CGPDFStringRef string = NULL;
    return CGPDFDictionaryGetString(dictionary, key, &string) ? CFBridgingRelease(CGPDFStringCopyDate(string)) : nil;
}

/// A tree of names, whose leaves hold the names and what they stand for by turns.
static CGPDFObjectRef FindName(CGPDFDictionaryRef node, NSString *name, NSInteger depth) {
    if (depth > MaximumDepth * 2) return NULL;
    CGPDFArrayRef names = NULL, kids = NULL;
    if (CGPDFDictionaryGetArray(node, "Names", &names)) {
        for (size_t i = 0; i + 1 < CGPDFArrayGetCount(names); i += 2) {
            CGPDFStringRef key = NULL;
            CGPDFObjectRef object = NULL;
            if (CGPDFArrayGetString(names, i, &key) && [Text(key) isEqual:name] && CGPDFArrayGetObject(names, i + 1, &object)) return object;
        }
    }
    if (CGPDFDictionaryGetArray(node, "Kids", &kids)) {
        for (size_t i = 0; i < CGPDFArrayGetCount(kids); i++) {
            CGPDFDictionaryRef kid = NULL;
            CGPDFObjectRef object = CGPDFArrayGetDictionary(kids, i, &kid) ? FindName(kid, name, depth + 1) : NULL;
            if (object) return object;
        }
    }
    return NULL;
}
static CGPDFObjectRef NamedDestination(PDFDocument *document, NSString *name) {
    CGPDFDictionaryRef catalog = CGPDFDocumentGetCatalog(document.documentRef), old = NULL, names = NULL, tree = NULL;
    CGPDFObjectRef object = NULL;
    if (CGPDFDictionaryGetDictionary(catalog, "Dests", &old) && CGPDFDictionaryGetObject(old, name.UTF8String, &object)) return object;
    if (CGPDFDictionaryGetDictionary(catalog, "Names", &names) && CGPDFDictionaryGetDictionary(names, "Dests", &tree)) return FindName(tree, name, 0);
    return NULL;
}

/// A place in a document: an array of a page, how it is fitted and numbers, a dictionary with that array, or a name for it.
static PDFDestination *Destination(CGPDFObjectRef object, PDFDocument *document, NSInteger depth) {
    if (!object || depth > 2) return nil;
    CGPDFObjectType type = CGPDFObjectGetType(object);
    if (type == kCGPDFObjectTypeString || type == kCGPDFObjectTypeName) {
        NSString *name = Value(object, 0);
        return Destination(NamedDestination(document, type == kCGPDFObjectTypeName ? [name substringFromIndex:1] : name), document, depth + 1);
    }
    CGPDFDictionaryRef dictionary = NULL, pageDictionary = NULL;
    if (type == kCGPDFObjectTypeDictionary) {
        CGPDFObjectRef inner = NULL;
        CGPDFObjectGetValue(object, type, &dictionary);
        return CGPDFDictionaryGetObject(dictionary, "D", &inner) ? Destination(inner, document, depth + 1) : nil;
    }
    CGPDFArrayRef array = NULL;
    if (type != kCGPDFObjectTypeArray || !CGPDFObjectGetValue(object, type, &array)) return nil;
    CGPDFInteger index = 0;
    PDFPage *page = CGPDFArrayGetDictionary(array, 0, &pageDictionary) ? [document pageForDictionary:pageDictionary]
        : CGPDFArrayGetInteger(array, 0, &index) && index >= 0 ? [document pageAtIndex:(NSUInteger)index] : nil;
    if (!page) return nil;
    const char *fit = "";
    CGPDFArrayGetName(array, 1, &fit);
    CGPDFReal (^number)(size_t) = ^(size_t position) {
        CGPDFReal value = 0;
        return CGPDFArrayGetNumber(array, position, &value) ? value : (CGPDFReal)kPDFDestinationUnspecifiedValue;
    };
    NSPoint point = NSMakePoint(kPDFDestinationUnspecifiedValue, kPDFDestinationUnspecifiedValue);
    CGFloat zoom = kPDFDestinationUnspecifiedValue;
    if (!strcmp(fit, "XYZ")) {
        point = NSMakePoint(number(2), number(3));
        // A zoom of 0 leaves it as it is.
        if (number(4) != 0) zoom = number(4);
    } else if (!strcmp(fit, "FitH") || !strcmp(fit, "FitBH")) {
        point.y = number(2);
    } else if (!strcmp(fit, "FitV") || !strcmp(fit, "FitBV")) {
        point.x = number(2);
    } else if (!strcmp(fit, "FitR")) {
        point = NSMakePoint(number(2), number(5));
    }
    PDFDestination *result = [[PDFDestination alloc] initWithPage:page atPoint:point];
    result.zoom = zoom;
    return result;
}

static PDFAction *Action(CGPDFDictionaryRef dictionary, PDFDocument *document) {
    NSString *type = ValueForKey(dictionary, "S");
    if ([type isEqual:@"/URI"]) {
        NSString *address = ValueForKey(dictionary, "URI");
        NSURL *url = [address isKindOfClass:NSString.class] ? [NSURL URLWithString:address] : nil;
        return url ? [[PDFActionURL alloc] initWithURL:url] : nil;
    }
    if ([type isEqual:@"/GoTo"]) {
        CGPDFObjectRef place = NULL;
        PDFDestination *destination = CGPDFDictionaryGetObject(dictionary, "D", &place) ? Destination(place, document, 0) : nil;
        return destination ? [[PDFActionGoTo alloc] initWithDestination:destination] : nil;
    }
    if ([type isEqual:@"/Named"]) {
        NSString *name = ValueForKey(dictionary, "N");
        return [name isKindOfClass:NSString.class] && name.length ? [[PDFActionNamed alloc] initWithName:PDFActionNumber([name substringFromIndex:1])] : nil;
    }
    if ([type isEqual:@"/GoToR"]) {
        CGPDFDictionaryRef file = NULL;
        NSString *path = CGPDFDictionaryGetDictionary(dictionary, "F", &file) ? ValueForKey(file, "F") : ValueForKey(dictionary, "F");
        NSArray *place = ValueForKey(dictionary, "D");
        if (![path isKindOfClass:NSString.class]) return nil;
        BOOL isArray = [place isKindOfClass:NSArray.class] && place.count && [place[0] isKindOfClass:NSNumber.class];
        CGFloat (^number)(NSUInteger) = ^(NSUInteger i) { return isArray && place.count > i && [place[i] isKindOfClass:NSNumber.class] ? [place[i] doubleValue] : 0; };
        NSURL *url = [NSURL fileURLWithPath:path relativeToURL:document.documentURL.URLByDeletingLastPathComponent];
        return [[PDFActionRemoteGoTo alloc] initWithPageIndex:(NSUInteger)MAX(number(0), 0) atPoint:NSMakePoint(number(2), number(3)) fileURL:url];
    }
    if ([type isEqual:@"/ResetForm"]) {
        PDFActionResetForm *action = [PDFActionResetForm new];
        NSMutableArray *fields = [NSMutableArray new];
        for (id field in [ValueForKey(dictionary, "Fields") isKindOfClass:NSArray.class] ? ValueForKey(dictionary, "Fields") : @[])
            if ([field isKindOfClass:NSString.class]) [fields addObject:field];
        action.fields = fields.count ? fields : nil;
        // The first flag says that the fields are the ones to keep.
        NSNumber *flags = ValueForKey(dictionary, "Flags");
        action.fieldsIncludedAreCleared = ![flags isKindOfClass:NSNumber.class] || !(flags.integerValue & 1);
        return action;
    }
    return nil;
}

static PDFBorder *Border(CGPDFDictionaryRef dictionary) {
    CGPDFDictionaryRef style = NULL;
    PDFBorder *border = [PDFBorder new];
    if (CGPDFDictionaryGetDictionary(dictionary, "BS", &style)) {
        NSNumber *width = ValueForKey(style, "W");
        NSString *name = ValueForKey(style, "S");
        if ([width isKindOfClass:NSNumber.class]) border.lineWidth = width.doubleValue;
        NSUInteger index = [@[@"/S", @"/D", @"/B", @"/I", @"/U"] indexOfObject:name ?: @""];
        if (index != NSNotFound) border.style = (PDFBorderStyle)index;
        if (IsNumbers(ValueForKey(style, "D"), 0)) border.dashPattern = ValueForKey(style, "D");
        return border;
    }
    NSArray *numbers = ValueForKey(dictionary, "Border");
    if (![numbers isKindOfClass:NSArray.class] || numbers.count < 3 || ![numbers[2] isKindOfClass:NSNumber.class]) return nil;
    border.lineWidth = [numbers[2] doubleValue];
    if (numbers.count > 3 && IsNumbers(numbers[3], 0) && [numbers[3] count]) {
        border.style = kPDFBorderStyleDashed;
        border.dashPattern = numbers[3];
    }
    return border;
}
static NSBezierPath *Path(NSArray<NSNumber *> *numbers) {
    NSBezierPath *path = [NSBezierPath bezierPath];
    for (NSUInteger i = 0; i + 1 < numbers.count; i += 2) {
        NSPoint point = NSMakePoint(numbers[i].doubleValue, numbers[i + 1].doubleValue);
        i ? [path lineToPoint:point] : [path moveToPoint:point];
    }
    return path;
}

/// A value of a form field, which the field's parent may have.
static id FieldValue(CGPDFDictionaryRef dictionary, const char *key) {
    for (NSInteger depth = 0; dictionary && depth < MaximumDepth; depth++) {
        id value = ValueForKey(dictionary, key);
        if (value) return value;
        CGPDFDictionaryRef parent = NULL;
        dictionary = CGPDFDictionaryGetDictionary(dictionary, "Parent", &parent) ? parent : NULL;
    }
    return nil;
}

static PDFAnnotation *Annotation(CGPDFDictionaryRef dictionary, PDFDocument *document) {
    NSString *type = ValueForKey(dictionary, "Subtype");
    NSArray *rect = ValueForKey(dictionary, "Rect");
    if (![type isKindOfClass:NSString.class] || !IsNumbers(rect, 4)) return nil;
    NSMutableDictionary<NSString *, id> *values = [NSMutableDictionary new];
    CGRect bounds = CGRectStandardize(CGRectMake([rect[0] doubleValue], [rect[1] doubleValue], [rect[2] doubleValue] - [rect[0] doubleValue], [rect[3] doubleValue] - [rect[1] doubleValue]));
    values[@"/Rect"] = [NSValue valueWithRect:bounds];
    values[@"/Subtype"] = type;
    // The annotation takes only values of the right kind.
    for (NSString *key in @[@"Contents", @"NM", @"F", @"H", @"Name", @"Open", @"DA", @"Q", @"L", @"LE", @"AS"]) values[[@"/" stringByAppendingString:key]] = ValueForKey(dictionary, key.UTF8String);
    for (NSString *key in @[@"C", @"IC"]) {
        id numbers = ValueForKey(dictionary, key.UTF8String);
        if (IsNumbers(numbers, 0)) values[[@"/" stringByAppendingString:key]] = PDFColorWithComponents(numbers);
    }
    values[@"/M"] = Date(dictionary, "M");
    values[@"/Border"] = Border(dictionary);
    if (IsNumbers(values[@"/L"], 4) == NO) values[@"/L"] = nil;
    NSArray *lineEnds = values[@"/LE"];
    if (![lineEnds isKindOfClass:NSArray.class] || lineEnds.count != 2 || ![lineEnds[0] isKindOfClass:NSString.class] || ![lineEnds[1] isKindOfClass:NSString.class]) values[@"/LE"] = nil;
    NSArray<NSNumber *> *quads = ValueForKey(dictionary, "QuadPoints");
    if (IsNumbers(quads, 0)) {
        NSMutableArray *points = [NSMutableArray new];
        for (NSUInteger i = 0; i + 1 < quads.count; i += 2) [points addObject:[NSValue valueWithPoint:NSMakePoint(quads[i].doubleValue, quads[i + 1].doubleValue)]];
        values[@"/QuadPoints"] = points;
    }
    NSArray *ink = ValueForKey(dictionary, "InkList");
    if ([ink isKindOfClass:NSArray.class]) {
        NSMutableArray *paths = [NSMutableArray new];
        for (id stroke in ink) if (IsNumbers(stroke, 0)) [paths addObject:Path(stroke)];
        values[@"/InkList"] = paths;
    }
    CGPDFDictionaryRef action = NULL, look = NULL, ignored = NULL;
    CGPDFObjectRef place = NULL;
    if (CGPDFDictionaryGetDictionary(dictionary, "A", &action)) values[@"/A"] = Action(action, document);
    if (CGPDFDictionaryGetObject(dictionary, "Dest", &place)) values[@"/Dest"] = Destination(place, document, 0);
    if ([type isEqual:@"/Widget"]) {
        for (NSString *key in @[@"FT", @"Ff", @"MaxLen", @"Opt", @"T", @"TU"]) values[[@"/" stringByAppendingString:key]] = FieldValue(dictionary, key.UTF8String);
        for (NSString *key in @[@"V", @"DV"]) {
            id value = FieldValue(dictionary, key.UTF8String);
            // The state of a button is a name.
            if ([value isKindOfClass:NSString.class] && [value hasPrefix:@"/"] && [values[@"/FT"] isEqual:@"/Btn"]) value = [value substringFromIndex:1];
            values[[@"/" stringByAppendingString:key]] = value;
        }
        if (CGPDFDictionaryGetDictionary(dictionary, "MK", &look)) {
            PDFAppearanceCharacteristics *characteristics = [PDFAppearanceCharacteristics new];
            id background = ValueForKey(look, "BG"), edge = ValueForKey(look, "BC"), caption = ValueForKey(look, "CA"), rotation = ValueForKey(look, "R");
            if (IsNumbers(background, 0)) characteristics.backgroundColor = PDFColorWithComponents(background);
            if (IsNumbers(edge, 0)) characteristics.borderColor = PDFColorWithComponents(edge);
            if ([caption isKindOfClass:NSString.class]) characteristics.caption = caption;
            if ([rotation isKindOfClass:NSNumber.class]) characteristics.rotation = [rotation integerValue];
            values[@"/MK"] = characteristics;
        }
    } else {
        values[@"/T"] = ValueForKey(dictionary, "T");
    }
    Class class = [document classForAnnotationClass:PDFAnnotationClassForType(type, values[@"/FT"]) type:[type substringFromIndex:1]];
    PDFAnnotation *annotation = [[class alloc] initWithFileValues:values hasAppearance:CGPDFDictionaryGetDictionary(dictionary, "AP", &ignored)];
    // The state that a button has when it is on is the other one that it has a picture for.
    CGPDFDictionaryRef pictures = NULL, normal = NULL;
    if ([values[@"/FT"] isEqual:@"/Btn"] && CGPDFDictionaryGetDictionary(dictionary, "AP", &pictures) && CGPDFDictionaryGetDictionary(pictures, "N", &normal)) {
        __block NSString *on = nil;
        CGPDFDictionaryApplyBlock(normal, ^bool(const char *key, CGPDFObjectRef value, void *info) {
            if (strcmp(key, "Off")) on = @(key);
            return !on;
        }, NULL);
        if (on) annotation.buttonWidgetStateString = on;
    }
    return annotation;
}

NSArray<PDFAnnotation *> *PDFReadAnnotations(CGPDFPageRef page, PDFDocument *document) {
    NSMutableArray<PDFAnnotation *> *result = [NSMutableArray new];
    CGPDFArrayRef array = NULL;
    if (!page || !CGPDFDictionaryGetArray(CGPDFPageGetDictionary(page), "Annots", &array)) return result;
    for (size_t i = 0; i < CGPDFArrayGetCount(array); i++) {
        CGPDFDictionaryRef dictionary = NULL;
        PDFAnnotation *annotation = CGPDFArrayGetDictionary(array, i, &dictionary) ? Annotation(dictionary, document) : nil;
        if (annotation) [result addObject:annotation];
    }
    return result;
}

/// Reads an item with the ones below it. `count` limits how many are read, as a file can hold a circle.
static PDFOutline *Item(CGPDFDictionaryRef dictionary, PDFDocument *document, NSInteger *count) {
    PDFOutline *item = [PDFOutline new];
    NSString *title = ValueForKey(dictionary, "Title");
    if ([title isKindOfClass:NSString.class]) item.label = title;
    NSNumber *open = ValueForKey(dictionary, "Count");
    item.isOpen = [open isKindOfClass:NSNumber.class] && open.integerValue > 0;
    CGPDFDictionaryRef action = NULL, child = NULL, next = NULL;
    CGPDFObjectRef place = NULL;
    if (CGPDFDictionaryGetObject(dictionary, "Dest", &place)) item.destination = Destination(place, document, 0);
    else if (CGPDFDictionaryGetDictionary(dictionary, "A", &action)) item.action = Action(action, document);
    BOOL hasChild = CGPDFDictionaryGetDictionary(dictionary, "First", &child);
    while (hasChild && --*count > 0) {
        [item insertChild:Item(child, document, count) atIndex:item.numberOfChildren];
        hasChild = CGPDFDictionaryGetDictionary(child, "Next", &next);
        child = next;
    }
    return item;
}
PDFOutline *PDFReadOutline(CGPDFDocumentRef file, PDFDocument *document) {
    CGPDFDictionaryRef root = NULL, first = NULL;
    if (!file || !CGPDFDictionaryGetDictionary(CGPDFDocumentGetCatalog(file), "Outlines", &root) || !CGPDFDictionaryGetDictionary(root, "First", &first)) return nil;
    NSInteger count = 10000;
    return Item(root, document, &count);
}

NSDictionary *PDFReadAttributes(CGPDFDocumentRef file) {
    NSMutableDictionary *result = [NSMutableDictionary new];
    CGPDFDictionaryRef info = file ? CGPDFDocumentGetInfo(file) : NULL;
    if (!info) return result;
    for (NSString *key in @[PDFDocumentTitleAttribute, PDFDocumentAuthorAttribute, PDFDocumentSubjectAttribute, PDFDocumentCreatorAttribute, PDFDocumentProducerAttribute]) {
        id text = ValueForKey(info, key.UTF8String);
        if ([text isKindOfClass:NSString.class]) result[key] = text;
    }
    for (NSString *key in @[PDFDocumentCreationDateAttribute, PDFDocumentModificationDateAttribute]) result[key] = Date(info, key.UTF8String);
    NSString *keywords = ValueForKey(info, "Keywords");
    if ([keywords isKindOfClass:NSString.class] && keywords.length) {
        NSMutableArray *words = [NSMutableArray new];
        for (NSString *word in [keywords componentsSeparatedByString:@","]) {
            NSString *trimmed = [word stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            if (trimmed.length) [words addObject:trimmed];
        }
        result[PDFDocumentKeywordsAttribute] = words;
    }
    return result;
}
