#import "Internal.h"

@implementation PDFAction {
    @package
    NSString *_actionType;
}
- (NSString *)type { return _actionType ?: @""; }
- (id)copyWithZone:(NSZone *)zone {
    PDFAction *copy = [[self.class allocWithZone:zone] init];
    copy->_actionType = _actionType;
    return copy;
}
@end

@implementation PDFActionGoTo
- (instancetype)initWithDestination:(PDFDestination *)destination {
    if ((self = [super init])) {
        _actionType = @"GoTo";
        _destination = destination;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] initWithDestination:[_destination copy]]; }
- (NSString *)description {
    PDFPage *page = _destination.page;
    return [NSString stringWithFormat:@"GoTo Action - Go to page %@", page.label];
}
@end

/// The names of actions, by number, and what they do.
static NSArray<NSArray<NSString *> *> *ActionNames(void) {
    return @[@[@"None", @"Do nothing"], @[@"NextPage", @"Go to next page"], @[@"PrevPage", @"Go to previous page"], @[@"FirstPage", @"Go to first page"],
             @[@"LastPage", @"Go to last page"], @[@"GoBack", @"Go back"], @[@"GoForward", @"Go forward"], @[@"GoToPage", @"Go to page"],
             @[@"Find", @"Find"], @[@"Print", @"Print"], @[@"ZoomIn", @"Zoom in"], @[@"ZoomOut", @"Zoom out"]];
}
PDFActionNamedName PDFActionNumber(NSString *name) {
    NSUInteger index = [ActionNames() indexOfObjectPassingTest:^BOOL(NSArray<NSString *> *names, NSUInteger i, BOOL *stop) { return [names[0] isEqual:name]; }];
    return index == NSNotFound ? kPDFActionNamedNone : (PDFActionNamedName)index;
}

@implementation PDFActionNamed
- (instancetype)initWithName:(PDFActionNamedName)name {
    if ((self = [super init])) {
        _actionType = @"Named";
        _name = name;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [(PDFActionNamed *)[self.class allocWithZone:zone] initWithName:_name]; }
- (NSString *)description {
    NSUInteger index = (NSUInteger)_name;
    return [NSString stringWithFormat:@"Named Action - %@", ActionNames()[index < ActionNames().count ? index : 0][1]];
}
@end

@implementation PDFActionRemoteGoTo
- (instancetype)initWithPageIndex:(NSUInteger)index atPoint:(NSPoint)point fileURL:(NSURL *)url {
    if ((self = [super init])) {
        _actionType = @"GoToR";
        _pageIndex = index;
        _point = point;
        _URL = [url copy];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] initWithPageIndex:_pageIndex atPoint:_point fileURL:_URL]; }
@end

@implementation PDFActionResetForm
- (instancetype)init {
    if ((self = [super init])) {
        _actionType = @"ResetForm";
        _fieldsIncludedAreCleared = YES;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    PDFActionResetForm *copy = [[self.class allocWithZone:zone] init];
    copy.fields = _fields;
    copy.fieldsIncludedAreCleared = _fieldsIncludedAreCleared;
    return copy;
}
- (NSString *)description { return @"ResetForm Action - Reset forms"; }
@end

@implementation PDFActionURL
- (instancetype)initWithURL:(NSURL *)url {
    if ((self = [super init])) {
        _actionType = @"URI";
        _URL = [url copy];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] initWithURL:(id _Nonnull)_URL]; }
- (NSString *)description { return [NSString stringWithFormat:@"URL Action - %@", _URL]; }
@end
