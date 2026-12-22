#import "Internal.h"
#pragma clang diagnostic ignored "-Wincomplete-implementation"

// The classes that annotations had before one class came to do for all of them. Most of their methods are PDFAnnotation's.

@interface PDFAnnotation (Types)
+ (NSString *)defaultType;
@end

Class PDFAnnotationClassForType(NSString *type, NSString *field) {
    if ([type isEqual:@"/Widget"]) {
        NSDictionary *classes = @{@"/Tx": PDFAnnotationTextWidget.class, @"/Btn": PDFAnnotationButtonWidget.class, @"/Ch": PDFAnnotationChoiceWidget.class};
        return classes[field ?: @""] ?: PDFAnnotation.class;
    }
    NSDictionary *classes = @{
        @"/Text": PDFAnnotationText.class, @"/Link": PDFAnnotationLink.class, @"/FreeText": PDFAnnotationFreeText.class, @"/Line": PDFAnnotationLine.class,
        @"/Square": PDFAnnotationSquare.class, @"/Circle": PDFAnnotationCircle.class, @"/Highlight": PDFAnnotationMarkup.class,
        @"/Underline": PDFAnnotationMarkup.class, @"/StrikeOut": PDFAnnotationMarkup.class, @"/Ink": PDFAnnotationInk.class,
        @"/Stamp": PDFAnnotationStamp.class, @"/Popup": PDFAnnotationPopup.class,
    };
    return classes[type ?: @""] ?: PDFAnnotation.class;
}

@implementation PDFAnnotationCircle
+ (NSString *)defaultType { return @"Circle"; }
@end
@implementation PDFAnnotationFreeText
+ (NSString *)defaultType { return @"FreeText"; }
@end
@implementation PDFAnnotationInk
+ (NSString *)defaultType { return @"Ink"; }
@end
@implementation PDFAnnotationLine
+ (NSString *)defaultType { return @"Line"; }
@end
@implementation PDFAnnotationLink
+ (NSString *)defaultType { return @"Link"; }
@end
@implementation PDFAnnotationMarkup
+ (NSString *)defaultType { return @"Highlight"; }
@end
@implementation PDFAnnotationPopup
+ (NSString *)defaultType { return @"Popup"; }
- (void)setIsOpen:(BOOL)isOpen { self.open = isOpen; }
@end
@implementation PDFAnnotationSquare
+ (NSString *)defaultType { return @"Square"; }
@end
@implementation PDFAnnotationStamp
+ (NSString *)defaultType { return @"Stamp"; }
- (NSString *)name { return self.stampName; }
- (void)setName:(NSString *)name { self.stampName = name; }
@end
@implementation PDFAnnotationText
+ (NSString *)defaultType { return @"Text"; }
@end

@implementation PDFAnnotationButtonWidget
+ (NSString *)defaultType { return @"Widget"; }
- (instancetype)initWithBounds:(NSRect)bounds {
    if ((self = [super initWithBounds:bounds])) self.widgetFieldType = PDFAnnotationWidgetSubtypeButton;
    return self;
}
- (PDFWidgetControlType)controlType { return self.widgetControlType; }
- (void)setControlType:(PDFWidgetControlType)type { self.widgetControlType = type; }
- (NSInteger)state { return self.buttonWidgetState; }
- (void)setState:(NSInteger)state { self.buttonWidgetState = state; }
- (NSString *)onStateValue { return self.buttonWidgetStateString; }
- (void)setOnStateValue:(NSString *)name { self.buttonWidgetStateString = name; }
@end

@implementation PDFAnnotationChoiceWidget
+ (NSString *)defaultType { return @"Widget"; }
- (instancetype)initWithBounds:(NSRect)bounds {
    if ((self = [super initWithBounds:bounds])) self.widgetFieldType = PDFAnnotationWidgetSubtypeChoice;
    return self;
}
- (NSString *)stringValue { return self.widgetStringValue; }
- (void)setStringValue:(NSString *)value { self.widgetStringValue = value; }
- (void)setIsListChoice:(BOOL)isList { self.listChoice = isList; }
@end

@implementation PDFAnnotationTextWidget
+ (NSString *)defaultType { return @"Widget"; }
- (instancetype)initWithBounds:(NSRect)bounds {
    if ((self = [super initWithBounds:bounds])) self.widgetFieldType = PDFAnnotationWidgetSubtypeText;
    return self;
}
- (NSString *)stringValue { return self.widgetStringValue; }
- (void)setStringValue:(NSString *)value { self.widgetStringValue = value; }
- (NSAttributedString *)attributedStringValue {
    return [[NSAttributedString alloc] initWithString:self.widgetStringValue ?: @"" attributes:@{NSFontAttributeName: self.font, NSForegroundColorAttributeName: self.fontColor}];
}
- (void)setAttributedStringValue:(NSAttributedString *)value { self.widgetStringValue = value.string; }
- (NSInteger)rotation { return ((PDFAppearanceCharacteristics *)[self valueForAnnotationKey:PDFAnnotationKeyWidgetAppearanceDictionary]).rotation; }
- (void)setRotation:(int)rotation {
    PDFAppearanceCharacteristics *characteristics = [self valueForAnnotationKey:PDFAnnotationKeyWidgetAppearanceDictionary] ?: [PDFAppearanceCharacteristics new];
    characteristics.rotation = rotation;
    [self setValue:characteristics forAnnotationKey:PDFAnnotationKeyWidgetAppearanceDictionary];
}
- (void)setIsMultiline:(BOOL)multiline { self.multiline = multiline; }
@end
