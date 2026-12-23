#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <float.h>

// The classes Interface Builder's archives name that no public header
// declares: stand-ins for objects made when the nib loads, and the parts of
// a segmented control, a stack view and a text view. Programs reach them by
// name or through an unarchiver, so they are Objective-C classes with
// exported symbols. The names, defaults and archive keys were observed on
// macOS 27.0 through the runtime and keyed archives, and are pinned by
// PrivateClassTests and NibStateTests.

/// Writes an object under the key when there is one.
static void EncodePresent(NSCoder *coder, id object, NSString *key) {
    if (object != nil) [coder encodeObject:object forKey:key];
}

/// The class a stand-in names, or the fallback for a name nothing has.
static Class NamedClass(NSString *name, Class fallback) {
    Class found = name == nil ? Nil : NSClassFromString(name);
    return found ?: fallback;
}

// MARK: - Custom objects

/// Stands for an object of a class the program names.
@interface NSCustomObject : NSObject <NSCoding>
@property (copy) NSString *className;
@property (strong) id object;
- (id)nibInstantiate;
@end

@implementation NSCustomObject
@synthesize className = _className, object = _object;

- (instancetype)init {
    if ((self = [super init])) _className = @"NSObject";
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) _className = [[coder decodeObjectForKey:@"NSClassName"] copy];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_className forKey:@"NSClassName"]; }

/// The object, made the first time and kept; the application for its class.
- (id)nibInstantiate {
    if (_object == nil) {
        Class cls = NamedClass(_className, [NSObject class]);
        _object = [cls isSubclassOfClass:[NSApplication class]] ? [NSApplication sharedApplication] : [[cls alloc] init];
    }
    return _object;
}
@end

// MARK: - Custom resources

/// Stands for an image, sound or color the program keeps under a name.
@interface NSCustomResource : NSObject <NSCoding>
@property (copy) NSString *className;
@property (copy) NSString *resourceName;
@property (copy) NSString *resourceCatalogName;
@property (copy) NSNumber *imageIsTemplate;
@property (strong) NSImageSymbolConfiguration *imageSymbolConfiguration;
@property double variableValue;
- (id)loadImageWithName:(NSString *)name;
- (id)loadSoundWithName:(NSString *)name;
@end

@implementation NSCustomResource
@synthesize className = _className;

- (instancetype)init {
    if ((self = [super init])) {
        _className = @"";
        _resourceName = @"";
        _resourceCatalogName = @"";
        _variableValue = INFINITY;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        _className = [[coder decodeObjectForKey:@"NSClassName"] copy];
        _resourceName = [[coder decodeObjectForKey:@"NSResourceName"] copy];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_className forKey:@"NSClassName"];
    [coder encodeObject:_resourceName forKey:@"NSResourceName"];
}

/// The image of the name; an empty one that has the name when there is none.
- (id)loadImageWithName:(NSString *)name {
    NSImage *image = [NSImage imageNamed:name];
    if (image == nil) {
        image = [[NSImage alloc] initWithSize:NSZeroSize];
        [image setName:name];
    }
    return image;
}
/// The sound of the name, or nil.
- (id)loadSoundWithName:(NSString *)name { return [NSSound soundNamed:name]; }

/// The resource takes the stand-in's place in what is read; one of another class is nothing.
- (id)awakeAfterUsingCoder:(NSCoder *)coder {
    if ([_className isEqualToString:@"NSImage"]) return [self loadImageWithName:_resourceName];
    if ([_className isEqualToString:@"NSSound"]) return [self loadSoundWithName:_resourceName];
    if ([_className isEqualToString:@"NSColor"]) return [NSColor colorNamed:_resourceName];
    return nil;
}
@end

// MARK: - Custom views

/// Stands for a view of a class the program names.
@interface NSCustomView : NSView
@property (copy) NSString *className;
@end

@implementation NSCustomView
@synthesize className = _customClassName;

- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) _customClassName = @"NSView";
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _customClassName = [[coder decodeObjectForKey:@"NSClassName"] copy];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_customClassName forKey:@"NSClassName"];
}
@end

// MARK: - Window templates

/// The bits of "NSWTFlags".
enum {
    TemplateHidesOnDeactivate = 0x80000000u,
    TemplateDeferred = 0x20000000u,
    TemplateOneShot = 0x10000000u,
    TemplateWantsColor = 0x04000000u,
    TemplateDynamicDepth = 0x02000000u,
    TemplateInactiveToolTips = 0x2000u,
    TemplateKeyViewLoop = 0x800u,
    TemplatePositionShift = 19,
};

/// Describes a window made when the nib loads.
@interface NSWindowTemplate : NSObject <NSCoding, NSUserInterfaceItemIdentification>
@property (copy) NSString *className, *title, *subtitle, *frameAutosaveName, *tabbingIdentifier;
@property (copy) NSUserInterfaceItemIdentifier identifier, userInterfaceItemIdentifier;
@property (strong) id toolbar;
@property (strong) NSAppearance *appearance;
@property (strong) NSViewController *contentViewController;
@property NSUInteger styleMask, backingType, autoPositionMask, interfaceStyle, collectionBehavior, windowBackingLocation, windowSharingType;
@property NSInteger level, animationBehavior, titleVisibility, toolbarStyle, tabbingMode, titlebarSeparatorStyle, contentTitlebarSeparatorStyle;
@property NSSize minSize, maxSize, contentMinSize, contentMaxSize, minFullScreenContentSize, maxFullScreenContentSize;
@property BOOL minFullScreenContentSizeIsSet, maxFullScreenContentSizeIsSet;
@property BOOL hasShadow, showsToolbarButton, autorecalculatesKeyViewLoop, allowsToolTipsWhenApplicationIsInactive, titlebarAppearsTransparent;
@property (getter=isReleasedWhenClosed) BOOL releasedWhenClosed;
@property (getter=isDeferred) BOOL deferred;
@property (getter=isOneShot) BOOL oneShot;
@property (getter=isRestorable) BOOL restorable;
@property BOOL hidesOnDeactivate, wantsToBeColor;
@property (getter=hasDynamicDepthLimit) BOOL dynamicDepthLimit;
- (id)nibInstantiate;
@end

@implementation NSWindowTemplate {
    NSRect _windowRect, _screenRect;
    NSView *_windowView;
}
@synthesize className = _className;

- (instancetype)init {
    if ((self = [super init])) {
        _backingType = NSBackingStoreBuffered;
        _hasShadow = _releasedWhenClosed = _showsToolbarButton = YES;
        _windowSharingType = 1;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        _styleMask = [coder decodeIntegerForKey:@"NSWindowStyleMask"];
        _backingType = [coder decodeIntegerForKey:@"NSWindowBacking"];
        _windowRect = [coder decodeRectForKey:@"NSWindowRect"];
        _screenRect = [coder decodeRectForKey:@"NSScreenRect"];
        _title = [[coder decodeObjectForKey:@"NSWindowTitle"] copy];
        _subtitle = [[coder decodeObjectForKey:@"NSWindowSubtitle"] copy];
        _className = [[coder decodeObjectForKey:@"NSWindowClass"] copy];
        _toolbar = [coder decodeObjectForKey:@"NSViewClass"];
        _windowView = [coder decodeObjectForKey:@"NSWindowView"];
        _userInterfaceItemIdentifier = [[coder decodeObjectForKey:@"NSUserInterfaceItemIdentifier"] copy];
        _restorable = [coder decodeBoolForKey:@"NSWindowIsRestorable"];
        _minSize = [coder decodeSizeForKey:@"NSMinSize"];
        _maxSize = [coder decodeSizeForKey:@"NSMaxSize"];
        _contentMinSize = [coder decodeSizeForKey:@"NSWindowContentMinSize"];
        _contentMaxSize = [coder decodeSizeForKey:@"NSWindowContentMaxSize"];
        _frameAutosaveName = [[coder decodeObjectForKey:@"NSFrameAutosaveName"] copy];
        _titleVisibility = [coder decodeIntegerForKey:@"NSWindowTitleVisibility"];
        _toolbarStyle = [coder decodeIntegerForKey:@"NSWindowToolbarStyle"];
        _tabbingMode = [coder decodeIntegerForKey:@"NSWindowTabbingMode"];
        _tabbingIdentifier = [[coder decodeObjectForKey:@"NSWindowTabbingIdentifier"] copy];
        _windowBackingLocation = [coder decodeIntegerForKey:@"NSWindowBackingLocation"];
        _collectionBehavior = [coder decodeIntegerForKey:@"NSWindowCollectionBehavior"];
        _animationBehavior = [coder decodeIntegerForKey:@"NSWindowAnimationBehavior"];
        _level = [coder decodeIntegerForKey:@"NSWindowLevel"];
        _titlebarSeparatorStyle = [coder decodeIntegerForKey:@"NSTitlebarSeparatorStyle"];
        _contentTitlebarSeparatorStyle = [coder decodeIntegerForKey:@"NSContentTitlebarSeparatorStyle"];
        uint32_t flags = (uint32_t)[coder decodeInt64ForKey:@"NSWTFlags"];
        _hidesOnDeactivate = (flags & TemplateHidesOnDeactivate) != 0;
        _deferred = (flags & TemplateDeferred) != 0;
        _oneShot = (flags & TemplateOneShot) != 0;
        _wantsToBeColor = (flags & TemplateWantsColor) != 0;
        _dynamicDepthLimit = (flags & TemplateDynamicDepth) != 0;
        _allowsToolTipsWhenApplicationIsInactive = (flags & TemplateInactiveToolTips) != 0;
        _autorecalculatesKeyViewLoop = (flags & TemplateKeyViewLoop) != 0;
        _autoPositionMask = (flags >> TemplatePositionShift) & 0x3F;
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    if (_styleMask != 0) [coder encodeInteger:_styleMask forKey:@"NSWindowStyleMask"];
    [coder encodeInteger:_backingType forKey:@"NSWindowBacking"];
    [coder encodeRect:_windowRect forKey:@"NSWindowRect"];
    [coder encodeRect:_screenRect forKey:@"NSScreenRect"];
    [coder encodeObject:_title forKey:@"NSWindowTitle"];
    [coder encodeObject:_subtitle forKey:@"NSWindowSubtitle"];
    [coder encodeObject:_className forKey:@"NSWindowClass"];
    [coder encodeObject:_toolbar forKey:@"NSViewClass"];
    [coder encodeObject:_windowView forKey:@"NSWindowView"];
    [coder encodeObject:_userInterfaceItemIdentifier forKey:@"NSUserInterfaceItemIdentifier"];
    [coder encodeBool:_restorable forKey:@"NSWindowIsRestorable"];
    if (!NSEqualSizes(_minSize, NSZeroSize)) [coder encodeSize:_minSize forKey:@"NSMinSize"];
    if (!NSEqualSizes(_maxSize, NSZeroSize)) [coder encodeSize:_maxSize forKey:@"NSMaxSize"];
    if (!NSEqualSizes(_contentMinSize, NSZeroSize)) [coder encodeSize:_contentMinSize forKey:@"NSWindowContentMinSize"];
    if (!NSEqualSizes(_contentMaxSize, NSZeroSize)) [coder encodeSize:_contentMaxSize forKey:@"NSWindowContentMaxSize"];
    EncodePresent(coder, _frameAutosaveName, @"NSFrameAutosaveName");
    EncodePresent(coder, _tabbingIdentifier, @"NSWindowTabbingIdentifier");
    struct { NSInteger value; __unsafe_unretained NSString *key; } numbers[] = {
        {_titleVisibility, @"NSWindowTitleVisibility"}, {_toolbarStyle, @"NSWindowToolbarStyle"}, {_tabbingMode, @"NSWindowTabbingMode"},
        {(NSInteger)_windowBackingLocation, @"NSWindowBackingLocation"}, {(NSInteger)_collectionBehavior, @"NSWindowCollectionBehavior"},
        {_animationBehavior, @"NSWindowAnimationBehavior"}, {_level, @"NSWindowLevel"},
        {_titlebarSeparatorStyle, @"NSTitlebarSeparatorStyle"}, {_contentTitlebarSeparatorStyle, @"NSContentTitlebarSeparatorStyle"},
    };
    for (size_t index = 0; index < sizeof(numbers) / sizeof(numbers[0]); index++) {
        if (numbers[index].value != 0) [coder encodeInteger:numbers[index].value forKey:numbers[index].key];
    }
    uint32_t flags = (uint32_t)(_autoPositionMask & 0x3F) << TemplatePositionShift;
    if (_hidesOnDeactivate) flags |= TemplateHidesOnDeactivate;
    if (_deferred) flags |= TemplateDeferred;
    if (_oneShot) flags |= TemplateOneShot;
    if (_wantsToBeColor) flags |= TemplateWantsColor;
    if (_dynamicDepthLimit) flags |= TemplateDynamicDepth;
    if (_allowsToolTipsWhenApplicationIsInactive) flags |= TemplateInactiveToolTips;
    if (_autorecalculatesKeyViewLoop) flags |= TemplateKeyViewLoop;
    [coder encodeInt:(int)flags forKey:@"NSWTFlags"];
}

/// The class of the window made.
- (Class)windowClassForNibInstantiate {
    Class cls = NamedClass(_className, [NSWindow class]);
    return [cls isSubclassOfClass:[NSWindow class]] ? cls : [NSWindow class];
}

/// Makes the window, not shown.
- (id)nibInstantiate {
    NSWindow *window = [[[self windowClassForNibInstantiate] alloc] initWithContentRect:_windowRect styleMask:_styleMask
                                                                                backing:_backingType defer:_deferred];
    [self applyToWindow:window];
    if (_windowView != nil) window.contentView = _windowView;
    if (_toolbar != nil) window.toolbar = _toolbar;
    return window;
}

/// Gives a window the template's settings, but not its view and toolbar.
- (void)applyToWindow:(NSWindow *)window {
    if (_title != nil) window.title = _title;
    if (_subtitle != nil) window.subtitle = _subtitle;
    if (!NSEqualSizes(_minSize, NSZeroSize)) window.minSize = _minSize;
    if (!NSEqualSizes(_maxSize, NSZeroSize)) window.maxSize = _maxSize;
    if (!NSEqualSizes(_contentMinSize, NSZeroSize)) window.contentMinSize = _contentMinSize;
    if (!NSEqualSizes(_contentMaxSize, NSZeroSize)) window.contentMaxSize = _contentMaxSize;
    if (_userInterfaceItemIdentifier != nil) window.identifier = _userInterfaceItemIdentifier;
    if (_tabbingIdentifier != nil) window.tabbingIdentifier = _tabbingIdentifier;
    window.titleVisibility = _titleVisibility;
    window.toolbarStyle = _toolbarStyle;
    window.tabbingMode = _tabbingMode;
    window.titlebarSeparatorStyle = _titlebarSeparatorStyle;
    if (_collectionBehavior != 0) window.collectionBehavior = _collectionBehavior;
    if (_animationBehavior != 0) window.animationBehavior = _animationBehavior;
    if (_level != 0) window.level = _level;
    if (_hidesOnDeactivate) window.hidesOnDeactivate = YES;
    window.titlebarAppearsTransparent = _titlebarAppearsTransparent;
    window.autorecalculatesKeyViewLoop = _autorecalculatesKeyViewLoop;
    window.allowsToolTipsWhenApplicationIsInactive = _allowsToolTipsWhenApplicationIsInactive;
    window.hasShadow = _hasShadow;
    window.releasedWhenClosed = _releasedWhenClosed;
    window.restorable = _restorable;
    if (_frameAutosaveName.length > 0) [window setFrameAutosaveName:_frameAutosaveName];
}
@end

// MARK: - Bindings

/// Binds one of the source's properties to a key path of the destination when a nib loads.
@interface NSNibBindingConnector : NSNibConnector
@property (nonatomic, copy) NSString *binding;
@property (nonatomic, copy) NSString *keyPath;
@property (copy) NSDictionary *options;
@end

@implementation NSNibBindingConnector
@synthesize binding = _binding, keyPath = _keyPath;

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _binding = [[coder decodeObjectForKey:@"NSBinding"] copy];
        _keyPath = [[coder decodeObjectForKey:@"NSKeyPath"] copy];
        _options = [[coder decodeObjectForKey:@"NSOptions"] copy];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_binding forKey:@"NSBinding"];
    [coder encodeObject:_keyPath forKey:@"NSKeyPath"];
    EncodePresent(coder, _options, @"NSOptions");
    [coder encodeInt:2 forKey:@"NSNibBindingConnectorVersion"];
}

/// The label names both, once both are set.
- (void)updateBindingLabel {
    if (_binding != nil && _keyPath != nil) self.label = [NSString stringWithFormat:@"%@: %@", _binding, _keyPath];
}
- (void)setBinding:(NSString *)binding {
    _binding = [binding copy];
    [self updateBindingLabel];
}
- (void)setKeyPath:(NSString *)keyPath {
    _keyPath = [keyPath copy];
    [self updateBindingLabel];
}

- (void)establishConnection {
    if (self.source == nil || self.destination == nil || _binding == nil) return;
    [(NSObject *)self.source bind:_binding toObject:self.destination withKeyPath:_keyPath options:_options];
}
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p> for binding '%@' with key path '%@', options: %@", self.class, self, _binding, _keyPath, _options ?: @"none"];
}
@end

// MARK: - Object data

/// The root of a nib's archive: its objects, their names, parents and
/// numbers, and the connections between them.
@interface NSIBObjectData : NSObject <NSCoding>
@property (strong) id rootObject, firstResponder;
@property (copy) NSString *targetFramework;
@property (strong) NSArray *connections;
@property (strong) NSSet *visibleWindows;
@property NSUInteger nextObjectID;
@property BOOL shouldEncodeDesigntimeData;
@property (readonly) NSMapTable *objectTable, *nameTable, *classTable, *oidTable;
@end

@implementation NSIBObjectData

- (instancetype)init {
    if ((self = [super init])) {
        _targetFramework = @"IBCocoaFramework";
        _nextObjectID = 1;
        _connections = [NSMutableArray array];
        _visibleWindows = [NSMutableSet set];
        _shouldEncodeDesigntimeData = YES;
        _objectTable = [NSMapTable strongToStrongObjectsMapTable];
        _nameTable = [NSMapTable strongToStrongObjectsMapTable];
        _classTable = [NSMapTable strongToStrongObjectsMapTable];
        _oidTable = [NSMapTable strongToStrongObjectsMapTable];
    }
    return self;
}

/// Reads a table archived as a list of keys and a list of values.
- (void)readTable:(NSMapTable *)table named:(NSString *)name from:(NSCoder *)coder {
    NSArray *keys = [coder decodeObjectForKey:[name stringByAppendingString:@"Keys"]];
    NSArray *values = [coder decodeObjectForKey:[name stringByAppendingString:@"Values"]];
    for (NSUInteger index = 0; index < MIN(keys.count, values.count); index++) [table setObject:values[index] forKey:keys[index]];
}
- (void)writeTable:(NSMapTable *)table named:(NSString *)name to:(NSCoder *)coder {
    NSMutableArray *keys = [NSMutableArray array], *values = [NSMutableArray array];
    for (id key in table) {
        [keys addObject:key];
        [values addObject:[table objectForKey:key]];
    }
    [coder encodeObject:keys forKey:[name stringByAppendingString:@"Keys"]];
    [coder encodeObject:values forKey:[name stringByAppendingString:@"Values"]];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        _rootObject = [coder decodeObjectForKey:@"NSRoot"];
        [self readTable:_objectTable named:@"NSObjects" from:coder];
        [self readTable:_nameTable named:@"NSNames" from:coder];
        [self readTable:_classTable named:@"NSClasses" from:coder];
        [self readTable:_oidTable named:@"NSOids" from:coder];
        _connections = [coder decodeObjectForKey:@"NSConnections"] ?: _connections;
        _visibleWindows = [coder decodeObjectForKey:@"NSVisibleWindows"] ?: _visibleWindows;
        _targetFramework = [[coder decodeObjectForKey:@"NSFramework"] copy];
        _nextObjectID = [coder decodeIntegerForKey:@"NSNextOid"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_rootObject forKey:@"NSRoot"];
    [self writeTable:_objectTable named:@"NSObjects" to:coder];
    [self writeTable:_nameTable named:@"NSNames" to:coder];
    [self writeTable:_classTable named:@"NSClasses" to:coder];
    [self writeTable:_oidTable named:@"NSOids" to:coder];
    [coder encodeObject:_connections forKey:@"NSConnections"];
    [coder encodeObject:_visibleWindows forKey:@"NSVisibleWindows"];
    [coder encodeObject:_targetFramework forKey:@"NSFramework"];
    [coder encodeInteger:_nextObjectID forKey:@"NSNextOid"];
    [coder encodeObject:@[] forKey:@"NSAccessibilityConnectors"];
    [coder encodeObject:@[] forKey:@"NSAccessibilityOidsKeys"];
    [coder encodeObject:@[] forKey:@"NSAccessibilityOidsValues"];
}

/// The object itself, or what a stand-in makes.
- (id)instantiateObject:(id)object {
    return [object respondsToSelector:@selector(nibInstantiate)] ? [object nibInstantiate] : object;
}

/// Makes the objects of the archive with the owner in the root's place,
/// makes the connections, and shows the visible windows. The objects whose
/// parent is the root go in the list.
- (void)nibInstantiateWithOwner:(id)owner options:(NSDictionary *)options topLevelObjects:(NSMutableArray *)topLevelObjects {
    NSMapTable *made = [NSMapTable strongToStrongObjectsMapTable];
    if (_rootObject != nil && owner != nil) [made setObject:owner forKey:_rootObject];
    for (id object in _objectTable) {
        if (object == _rootObject) continue;
        id instance = [self instantiateObject:object];
        if (instance == nil) continue;
        [made setObject:instance forKey:object];
        if ([_objectTable objectForKey:object] == _rootObject) [topLevelObjects addObject:instance];
    }
    for (NSNibConnector *connector in _connections) {
        for (id object in made) [connector replaceObject:object withObject:[made objectForKey:object]];
        [connector establishConnection];
    }
    for (id object in made) [(NSObject *)[made objectForKey:object] awakeFromNib];
    for (id window in _visibleWindows) [(NSWindow *)([made objectForKey:window] ?: window) orderFront:nil];
}
- (void)nibInstantiateWithOwner:(id)owner topLevelObjects:(NSMutableArray *)topLevelObjects {
    [self nibInstantiateWithOwner:owner options:nil topLevelObjects:topLevelObjects];
}
- (void)nibInstantiateWithOwner:(id)owner { [self nibInstantiateWithOwner:owner options:nil topLevelObjects:nil]; }
@end

// MARK: - Button images

/// The picture of a check box, radio button or disclosure triangle, by name.
/// One object stands for each name.
@interface NSButtonImageSource : NSObject <NSCoding, NSCopying>
@property (readonly) NSString *name;
@property (readonly) NSSize imageSize;
+ (instancetype)buttonImageSourceWithName:(NSString *)name;
@end

@implementation NSButtonImageSource

+ (NSDictionary<NSString *, NSButtonImageSource *> *)sources {
    static NSDictionary *sources;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableDictionary *made = [NSMutableDictionary dictionary];
        for (NSString *name in @[@"NSSwitch", @"NSRadioButton", @"NSTriangleLeft", @"NSTriangleRight"]) {
            NSButtonImageSource *source = [[NSButtonImageSource alloc] init];
            source->_name = name;
            source->_imageSize = [name hasPrefix:@"NSTriangle"] ? NSMakeSize(13, 13) : NSMakeSize(18, 18);
            made[name] = source;
        }
        sources = [made copy];
    });
    return sources;
}
+ (instancetype)buttonImageSourceWithName:(NSString *)name { return name == nil ? nil : [self sources][name]; }
+ (instancetype)sharedCheckButtonSource { return [self buttonImageSourceWithName:@"NSSwitch"]; }
+ (instancetype)sharedRadioButtonSource { return [self buttonImageSourceWithName:@"NSRadioButton"]; }
+ (instancetype)sharedTriangleLeftButtonSource { return [self buttonImageSourceWithName:@"NSTriangleLeft"]; }
+ (instancetype)sharedTriangleRightButtonSource { return [self buttonImageSourceWithName:@"NSTriangleRight"]; }

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [NSButtonImageSource buttonImageSourceWithName:[coder decodeObjectForKey:@"NSImageName"]];
}
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_name forKey:@"NSImageName"]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

// MARK: - Segments

/// One segment of a segmented cell, as archives keep it.
@interface NSSegmentItem : NSObject <NSCoding, NSCopying>
@property (copy) NSString *label, *toolTip;
@property (strong) NSImage *image, *alternateImage;
@property (strong) NSMenu *menu;
@property CGFloat width;
@property NSInteger tag;
@property NSImageScaling imageScaling;
@property NSTextAlignment textAlignment;
@property BOOL disabled, selected, highlighted, showsMenuIndicator;
@end

@implementation NSSegmentItem

- (instancetype)init {
    if ((self = [super init])) {
        _imageScaling = NSImageScaleNone;
        _textAlignment = NSTextAlignmentCenter;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        _label = [[coder decodeObjectForKey:@"NSSegmentItemLabel"] copy];
        _toolTip = [[coder decodeObjectForKey:@"NSSegmentItemTooltip"] copy];
        _image = [coder decodeObjectForKey:@"NSSegmentItemImage"];
        _menu = [coder decodeObjectForKey:@"NSSegmentItemMenu"];
        _width = [coder decodeDoubleForKey:@"NSSegmentItemWidth"];
        _tag = [coder decodeIntegerForKey:@"NSSegmentItemTag"];
        _disabled = [coder decodeBoolForKey:@"NSSegmentItemDisabled"];
        _selected = [coder decodeBoolForKey:@"NSSegmentItemSelected"];
        _showsMenuIndicator = [coder decodeBoolForKey:@"NSSegmentItemShowMenuIndicator"];
        if ([coder containsValueForKey:@"NSSegmentItemImageScaling"]) _imageScaling = [coder decodeIntegerForKey:@"NSSegmentItemImageScaling"];
        if ([coder containsValueForKey:@"NSSegmentItemAlignment"]) _textAlignment = [coder decodeIntegerForKey:@"NSSegmentItemAlignment"];
    }
    return self;
}

/// Writes what differs from a new segment, and always how images scale.
- (void)encodeWithCoder:(NSCoder *)coder {
    EncodePresent(coder, _label, @"NSSegmentItemLabel");
    EncodePresent(coder, _toolTip, @"NSSegmentItemTooltip");
    EncodePresent(coder, _image, @"NSSegmentItemImage");
    EncodePresent(coder, _menu, @"NSSegmentItemMenu");
    if (_width != 0) [coder encodeDouble:_width forKey:@"NSSegmentItemWidth"];
    if (_tag != 0) [coder encodeInteger:_tag forKey:@"NSSegmentItemTag"];
    if (_disabled) [coder encodeBool:YES forKey:@"NSSegmentItemDisabled"];
    if (_selected) [coder encodeBool:YES forKey:@"NSSegmentItemSelected"];
    if (_showsMenuIndicator) [coder encodeBool:YES forKey:@"NSSegmentItemShowMenuIndicator"];
    [coder encodeInteger:_imageScaling forKey:@"NSSegmentItemImageScaling"];
    if (_textAlignment != NSTextAlignmentCenter) [coder encodeInteger:_textAlignment forKey:@"NSSegmentItemAlignment"];
}

- (id)copyWithZone:(NSZone *)zone {
    NSSegmentItem *copy = [[NSSegmentItem alloc] init];
    copy.label = _label;
    copy.toolTip = _toolTip;
    copy.image = _image;
    copy.alternateImage = _alternateImage;
    copy.menu = _menu;
    copy.width = _width;
    copy.tag = _tag;
    copy.imageScaling = _imageScaling;
    copy.textAlignment = _textAlignment;
    copy.disabled = _disabled;
    copy.selected = _selected;
    copy.highlighted = _highlighted;
    copy.showsMenuIndicator = _showsMenuIndicator;
    return copy;
}
@end

// MARK: - Shared text settings

/// The settings of the text views that share a layout manager, by archive
/// key. The views keep their own; this carries them in and out of archives.
@interface NSTextViewSharedData : NSObject <NSCoding>
@property (copy) NSDictionary<NSString *, id> *archivedValues;
@end

@implementation NSTextViewSharedData

- (instancetype)init {
    if ((self = [super init])) _archivedValues = @{};
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        NSMutableDictionary *values = [NSMutableDictionary dictionary];
        for (NSString *key in @[@"NSBackgroundColor", @"NSDefaultParagraphStyle", @"NSInsertionColor", @"NSLinkAttributes", @"NSMarkedAttributes",
                                @"NSSelectedAttributes", @"NSTextHighlightAttributes"]) values[key] = [coder decodeObjectForKey:key];
        for (NSString *key in @[@"NSFlags", @"NSMoreFlags", @"NSPreferredTextFinderStyle", @"NSTextCheckingTypes", @"NSAutomaticTextCompletionDisabled"]) {
            if ([coder containsValueForKey:key]) values[key] = @([coder decodeInt64ForKey:key]);
        }
        _archivedValues = [values copy];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [_archivedValues enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        if (![value isKindOfClass:[NSNumber class]]) [coder encodeObject:value forKey:key];
        else if ([key isEqualToString:@"NSFlags"] || [key isEqualToString:@"NSMoreFlags"]) [coder encodeInt:[value intValue] forKey:key];
        else [coder encodeInt64:[value longLongValue] forKey:key];
    }];
}
@end

// MARK: - Stack containers

/// One gravity area of a stack view: its views, and how each is spaced and dropped.
@interface NSStackViewContainer : NSView
@property (nonatomic, weak) NSStackView *stackView;
@property (nonatomic, copy) NSArray<NSView *> *views;
@property (readonly) NSMapTable<NSView *, NSNumber *> *visibilityPriorityMapping, *customSpaceMapping;
- (instancetype)initWithStackView:(NSStackView *)stackView;
@end

@implementation NSStackViewContainer
@synthesize views = _views;

/// A container only belongs to a stack.
- (instancetype)initWithFrame:(NSRect)frame {
    [NSException raise:NSInternalInconsistencyException format:@"%s is not supported, using -initWithStackView: instead.", __func__];
    return nil;
}
- (instancetype)initWithStackView:(NSStackView *)stackView {
    if ((self = [super initWithFrame:NSZeroRect])) {
        _stackView = stackView;
        _views = @[];
        self.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _stackView = [coder decodeObjectForKey:@"NSStackViewContainerStackView"];
        _views = [[coder decodeObjectForKey:@"NSStackViewContainerNonDroppedViews"] copy] ?: @[];
        _visibilityPriorityMapping = [coder decodeObjectForKey:@"NSStackViewContainerVisibilityPriorities"];
        _customSpaceMapping = [coder decodeObjectForKey:@"NSStackViewContainerViewToCustomAfterSpaceMap"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeConditionalObject:_stackView forKey:@"NSStackViewContainerStackView"];
    [coder encodeObject:_views forKey:@"NSStackViewContainerNonDroppedViews"];
    [coder encodeObject:_visibilityPriorityMapping forKey:@"NSStackViewContainerVisibilityPriorities"];
    [coder encodeObject:_customSpaceMapping forKey:@"NSStackViewContainerViewToCustomAfterSpaceMap"];
}
- (BOOL)shouldBeArchived { return NO; }

- (BOOL)containsView:(NSView *)view { return [_views containsObject:view]; }
- (void)insertView:(NSView *)view atIndex:(NSUInteger)index {
    NSMutableArray *views = [_views mutableCopy];
    [views insertObject:view atIndex:MIN(index, views.count)];
    self.views = views;
}
- (void)removeView:(NSView *)view {
    NSMutableArray *views = [_views mutableCopy];
    [views removeObjectIdenticalTo:view];
    self.views = views;
}

/// The view's priority, required unless set.
- (float)visibilityPriorityForView:(NSView *)view {
    NSNumber *found = [_visibilityPriorityMapping objectForKey:view];
    return found == nil ? NSStackViewVisibilityPriorityMustHold : found.floatValue;
}
- (void)setVisibilityPriority:(float)priority forView:(NSView *)view {
    if (_visibilityPriorityMapping == nil) _visibilityPriorityMapping = [NSMapTable strongToStrongObjectsMapTable];
    [_visibilityPriorityMapping setObject:@(priority) forKey:view];
}
/// The space after the view, the stack's own unless set.
- (CGFloat)customSpacingAfterView:(NSView *)view {
    NSNumber *found = [_customSpaceMapping objectForKey:view];
    return found == nil ? NSStackViewSpacingUseDefault : found.doubleValue;
}
- (void)setCustomSpacing:(CGFloat)spacing afterView:(NSView *)view {
    if (_customSpaceMapping == nil) _customSpaceMapping = [NSMapTable strongToStrongObjectsMapTable];
    [_customSpaceMapping setObject:@(spacing) forKey:view];
}
@end
#endif
