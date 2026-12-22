#import "Bridge.h"

// Actions and the categories that have them.

@implementation UNNotificationActionIcon {
    NSString *_name;
    BOOL _isSystem;
}

- (instancetype)initWithName:(NSString *)name system:(BOOL)isSystem {
    if ((self = [super init])) {
        _name = [name copy];
        _isSystem = isSystem;
    }
    return self;
}

+ (instancetype)iconWithTemplateImageName:(NSString *)templateImageName { return [[self alloc] initWithName:templateImageName system:NO]; }
+ (instancetype)iconWithSystemImageName:(NSString *)systemImageName { return [[self alloc] initWithName:systemImageName system:YES]; }

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UNNotificationActionIcon.class]) return NO;
    UNNotificationActionIcon *other = object;
    return UNSame(_name, other->_name) && _isSystem == other->_isSystem;
}
- (NSUInteger)hash { return _name.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_name forKey:@"name"];
    [coder encodeBool:_isSystem forKey:@"system"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithName:[coder decodeObjectOfClass:NSString.class forKey:@"name"] system:[coder decodeBoolForKey:@"system"]];
}
@end

@implementation UNNotificationAction

- (instancetype)initWithIdentifier:(NSString *)identifier title:(NSString *)title options:(UNNotificationActionOptions)options icon:(UNNotificationActionIcon *)icon {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _title = [title copy];
        _options = options;
        _icon = [icon copy];
    }
    return self;
}

+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title options:(UNNotificationActionOptions)options {
    return [self actionWithIdentifier:identifier title:title options:options icon:nil];
}
+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title options:(UNNotificationActionOptions)options icon:(UNNotificationActionIcon *)icon {
    return [[self alloc] initWithIdentifier:identifier title:title options:options icon:icon];
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if ([object class] != self.class) return NO;
    UNNotificationAction *other = object;
    return UNSame(_identifier, other.identifier) && UNSame(_title, other.title) && _options == other.options && UNSame(_icon, other.icon);
}
- (NSUInteger)hash { return _identifier.hash; }
- (NSString *)description {
    NSString *(^has)(UNNotificationActionOptions) = ^(UNNotificationActionOptions option) { return self.options & option ? @"YES" : @"NO"; };
    return [NSString stringWithFormat:@"<%@: %p; identifier: %@, title: %@, icon: %@, isAuthenticationRequired: %@, isDestructive: %@, isForeground: %@>",
                                      self.class, self, _identifier, _title, _icon, has(UNNotificationActionOptionAuthenticationRequired),
                                      has(UNNotificationActionOptionDestructive), has(UNNotificationActionOptionForeground)];
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_title forKey:@"title"];
    [coder encodeInteger:(NSInteger)_options forKey:@"options"];
    [coder encodeObject:_icon forKey:@"icon"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"identifier"]
                              title:[coder decodeObjectOfClass:NSString.class forKey:@"title"]
                            options:(UNNotificationActionOptions)[coder decodeIntegerForKey:@"options"]
                               icon:[coder decodeObjectOfClass:UNNotificationActionIcon.class forKey:@"icon"]];
}
@end

@implementation UNTextInputNotificationAction

+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title options:(UNNotificationActionOptions)options icon:(UNNotificationActionIcon *)icon {
    return [self actionWithIdentifier:identifier title:title options:options icon:icon textInputButtonTitle:@"" textInputPlaceholder:@""];
}
+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title options:(UNNotificationActionOptions)options
                textInputButtonTitle:(NSString *)textInputButtonTitle textInputPlaceholder:(NSString *)textInputPlaceholder {
    return [self actionWithIdentifier:identifier title:title options:options icon:nil textInputButtonTitle:textInputButtonTitle textInputPlaceholder:textInputPlaceholder];
}
+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title options:(UNNotificationActionOptions)options icon:(UNNotificationActionIcon *)icon
                textInputButtonTitle:(NSString *)textInputButtonTitle textInputPlaceholder:(NSString *)textInputPlaceholder {
    UNTextInputNotificationAction *action = [[self alloc] initWithIdentifier:identifier title:title options:options icon:icon];
    action->_textInputButtonTitle = [textInputButtonTitle copy];
    action->_textInputPlaceholder = [textInputPlaceholder copy];
    return action;
}

- (BOOL)isEqual:(id)object {
    return [super isEqual:object] && UNSame(_textInputButtonTitle, [object textInputButtonTitle]) && UNSame(_textInputPlaceholder, [object textInputPlaceholder]);
}
- (NSUInteger)hash { return super.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_textInputButtonTitle forKey:@"textInputButtonTitle"];
    [coder encodeObject:_textInputPlaceholder forKey:@"textInputPlaceholder"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _textInputButtonTitle = [coder decodeObjectOfClass:NSString.class forKey:@"textInputButtonTitle"];
        _textInputPlaceholder = [coder decodeObjectOfClass:NSString.class forKey:@"textInputPlaceholder"];
    }
    return self;
}
@end

@implementation UNNotificationCategory

+ (instancetype)categoryWithIdentifier:(NSString *)identifier actions:(NSArray<UNNotificationAction *> *)actions intentIdentifiers:(NSArray<NSString *> *)intentIdentifiers
                               options:(UNNotificationCategoryOptions)options {
    return [self categoryWithIdentifier:identifier actions:actions intentIdentifiers:intentIdentifiers hiddenPreviewsBodyPlaceholder:@"" options:options];
}
+ (instancetype)categoryWithIdentifier:(NSString *)identifier actions:(NSArray<UNNotificationAction *> *)actions intentIdentifiers:(NSArray<NSString *> *)intentIdentifiers
         hiddenPreviewsBodyPlaceholder:(NSString *)hiddenPreviewsBodyPlaceholder options:(UNNotificationCategoryOptions)options {
    return [self categoryWithIdentifier:identifier actions:actions intentIdentifiers:intentIdentifiers hiddenPreviewsBodyPlaceholder:hiddenPreviewsBodyPlaceholder
                  categorySummaryFormat:@"" options:options];
}
+ (instancetype)categoryWithIdentifier:(NSString *)identifier actions:(NSArray<UNNotificationAction *> *)actions intentIdentifiers:(NSArray<NSString *> *)intentIdentifiers
         hiddenPreviewsBodyPlaceholder:(NSString *)hiddenPreviewsBodyPlaceholder categorySummaryFormat:(NSString *)categorySummaryFormat
                               options:(UNNotificationCategoryOptions)options {
    UNNotificationCategory *category = [self new];
    category->_identifier = [identifier copy];
    category->_actions = [actions copy] ?: @[];
    category->_intentIdentifiers = [intentIdentifiers copy] ?: @[];
    category->_hiddenPreviewsBodyPlaceholder = [hiddenPreviewsBodyPlaceholder copy] ?: @"";
    category->_categorySummaryFormat = [categorySummaryFormat copy] ?: @"";
    category->_options = options;
    return category;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UNNotificationCategory.class]) return NO;
    UNNotificationCategory *other = object;
    return UNSame(_identifier, other.identifier) && UNSame(_actions, other.actions) && UNSame(_intentIdentifiers, other.intentIdentifiers) && _options == other.options
        && UNSame(_hiddenPreviewsBodyPlaceholder, other.hiddenPreviewsBodyPlaceholder) && UNSame(_categorySummaryFormat, other.categorySummaryFormat);
}
- (NSUInteger)hash { return _identifier.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_actions forKey:@"actions"];
    [coder encodeObject:_intentIdentifiers forKey:@"intentIdentifiers"];
    [coder encodeObject:_hiddenPreviewsBodyPlaceholder forKey:@"hiddenPreviewsBodyPlaceholder"];
    [coder encodeObject:_categorySummaryFormat forKey:@"categorySummaryFormat"];
    [coder encodeInteger:(NSInteger)_options forKey:@"options"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSSet *actions = [NSSet setWithObjects:NSArray.class, UNNotificationAction.class, nil], *strings = [NSSet setWithObjects:NSArray.class, NSString.class, nil];
    return [self.class categoryWithIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"identifier"]
                                      actions:[coder decodeObjectOfClasses:actions forKey:@"actions"]
                            intentIdentifiers:[coder decodeObjectOfClasses:strings forKey:@"intentIdentifiers"]
                hiddenPreviewsBodyPlaceholder:[coder decodeObjectOfClass:NSString.class forKey:@"hiddenPreviewsBodyPlaceholder"]
                        categorySummaryFormat:[coder decodeObjectOfClass:NSString.class forKey:@"categorySummaryFormat"]
                                      options:(UNNotificationCategoryOptions)[coder decodeIntegerForKey:@"options"]];
}
@end
