// Placeholder bodies for what WebKitLegacy exports and this repository has not written yet.
#import <WebKit/WebKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"JavaScriptCore\"");
__asm__(".linker_option \"-framework\", \"Network\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "WebKitLegacy: %s is not implemented\n", name);
    abort();
}


@implementation DOMAbstractView
- (DOMDocument *)document { Stop(__func__); }
@end

@implementation DOMAttr
- (NSString *)name { Stop(__func__); }
- (BOOL)specified { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (DOMElement *)ownerElement { Stop(__func__); }
- (DOMCSSStyleDeclaration *)style { Stop(__func__); }
@end

@implementation DOMBlob
- (unsigned long long)size { Stop(__func__); }
@end

@implementation DOMCDATASection
@end

@implementation DOMCSSCharsetRule
- (NSString *)encoding { Stop(__func__); }
@end

@implementation DOMCSSFontFaceRule
- (DOMCSSStyleDeclaration *)style { Stop(__func__); }
@end

@implementation DOMCSSImportRule
- (NSString *)href { Stop(__func__); }
- (DOMMediaList *)media { Stop(__func__); }
- (DOMCSSStyleSheet *)styleSheet { Stop(__func__); }
@end

@implementation DOMCSSMediaRule
- (DOMMediaList *)media { Stop(__func__); }
- (DOMCSSRuleList *)cssRules { Stop(__func__); }
- (unsigned int)insertRule:(NSString *)rule index:(unsigned int)index { Stop(__func__); }
- (void)deleteRule:(unsigned int)index { Stop(__func__); }
- (unsigned int)insertRule:(NSString *)rule :(unsigned int)index { Stop(__func__); }
@end

@implementation DOMCSSPageRule
- (NSString *)selectorText { Stop(__func__); }
- (void)setSelectorText:(NSString *)value { Stop(__func__); }
- (DOMCSSStyleDeclaration *)style { Stop(__func__); }
@end

@implementation DOMCSSPrimitiveValue
- (unsigned short)primitiveType { Stop(__func__); }
- (void)setFloatValue:(unsigned short)unitType floatValue:(float)floatValue { Stop(__func__); }
- (float)getFloatValue:(unsigned short)unitType { Stop(__func__); }
- (void)setStringValue:(unsigned short)stringType stringValue:(NSString *)stringValue { Stop(__func__); }
- (NSString *)getStringValue { Stop(__func__); }
- (DOMCounter *)getCounterValue { Stop(__func__); }
- (DOMRect *)getRectValue { Stop(__func__); }
- (DOMRGBColor *)getRGBColorValue { Stop(__func__); }
- (void)setFloatValue:(unsigned short)unitType :(float)floatValue { Stop(__func__); }
- (void)setStringValue:(unsigned short)stringType :(NSString *)stringValue { Stop(__func__); }
@end

@implementation DOMCSSRule
- (unsigned short)type { Stop(__func__); }
- (NSString *)cssText { Stop(__func__); }
- (void)setCssText:(NSString *)value { Stop(__func__); }
- (DOMCSSStyleSheet *)parentStyleSheet { Stop(__func__); }
- (DOMCSSRule *)parentRule { Stop(__func__); }
@end

@implementation DOMCSSRuleList
- (unsigned int)length { Stop(__func__); }
- (DOMCSSRule *)item:(unsigned int)index { Stop(__func__); }
@end

@implementation DOMCSSStyleDeclaration
- (NSString *)cssText { Stop(__func__); }
- (void)setCssText:(NSString *)value { Stop(__func__); }
- (unsigned int)length { Stop(__func__); }
- (DOMCSSRule *)parentRule { Stop(__func__); }
- (NSString *)getPropertyValue:(NSString *)propertyName { Stop(__func__); }
- (DOMCSSValue *)getPropertyCSSValue:(NSString *)propertyName { Stop(__func__); }
- (NSString *)removeProperty:(NSString *)propertyName { Stop(__func__); }
- (NSString *)getPropertyPriority:(NSString *)propertyName { Stop(__func__); }
- (void)setProperty:(NSString *)propertyName value:(NSString *)value priority:(NSString *)priority { Stop(__func__); }
- (NSString *)item:(unsigned int)index { Stop(__func__); }
- (NSString *)getPropertyShorthand:(NSString *)propertyName { Stop(__func__); }
- (BOOL)isPropertyImplicit:(NSString *)propertyName { Stop(__func__); }
- (NSString *)azimuth { Stop(__func__); }
- (void)setAzimuth:(NSString *)azimuth { Stop(__func__); }
- (NSString *)background { Stop(__func__); }
- (void)setBackground:(NSString *)background { Stop(__func__); }
- (NSString *)backgroundAttachment { Stop(__func__); }
- (void)setBackgroundAttachment:(NSString *)backgroundAttachment { Stop(__func__); }
- (NSString *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSString *)backgroundColor { Stop(__func__); }
- (NSString *)backgroundImage { Stop(__func__); }
- (void)setBackgroundImage:(NSString *)backgroundImage { Stop(__func__); }
- (NSString *)backgroundPosition { Stop(__func__); }
- (void)setBackgroundPosition:(NSString *)backgroundPosition { Stop(__func__); }
- (NSString *)backgroundRepeat { Stop(__func__); }
- (void)setBackgroundRepeat:(NSString *)backgroundRepeat { Stop(__func__); }
- (NSString *)border { Stop(__func__); }
- (void)setBorder:(NSString *)border { Stop(__func__); }
- (NSString *)borderCollapse { Stop(__func__); }
- (void)setBorderCollapse:(NSString *)borderCollapse { Stop(__func__); }
- (NSString *)borderColor { Stop(__func__); }
- (void)setBorderColor:(NSString *)borderColor { Stop(__func__); }
- (NSString *)borderSpacing { Stop(__func__); }
- (void)setBorderSpacing:(NSString *)borderSpacing { Stop(__func__); }
- (NSString *)borderStyle { Stop(__func__); }
- (void)setBorderStyle:(NSString *)borderStyle { Stop(__func__); }
- (NSString *)borderTop { Stop(__func__); }
- (void)setBorderTop:(NSString *)borderTop { Stop(__func__); }
- (NSString *)borderRight { Stop(__func__); }
- (void)setBorderRight:(NSString *)borderRight { Stop(__func__); }
- (NSString *)borderBottom { Stop(__func__); }
- (void)setBorderBottom:(NSString *)borderBottom { Stop(__func__); }
- (NSString *)borderLeft { Stop(__func__); }
- (void)setBorderLeft:(NSString *)borderLeft { Stop(__func__); }
- (NSString *)borderTopColor { Stop(__func__); }
- (void)setBorderTopColor:(NSString *)borderTopColor { Stop(__func__); }
- (NSString *)borderRightColor { Stop(__func__); }
- (void)setBorderRightColor:(NSString *)borderRightColor { Stop(__func__); }
- (NSString *)borderBottomColor { Stop(__func__); }
- (void)setBorderBottomColor:(NSString *)borderBottomColor { Stop(__func__); }
- (NSString *)borderLeftColor { Stop(__func__); }
- (void)setBorderLeftColor:(NSString *)borderLeftColor { Stop(__func__); }
- (NSString *)borderTopStyle { Stop(__func__); }
- (void)setBorderTopStyle:(NSString *)borderTopStyle { Stop(__func__); }
- (NSString *)borderRightStyle { Stop(__func__); }
- (void)setBorderRightStyle:(NSString *)borderRightStyle { Stop(__func__); }
- (NSString *)borderBottomStyle { Stop(__func__); }
- (void)setBorderBottomStyle:(NSString *)borderBottomStyle { Stop(__func__); }
- (NSString *)borderLeftStyle { Stop(__func__); }
- (void)setBorderLeftStyle:(NSString *)borderLeftStyle { Stop(__func__); }
- (NSString *)borderTopWidth { Stop(__func__); }
- (void)setBorderTopWidth:(NSString *)borderTopWidth { Stop(__func__); }
- (NSString *)borderRightWidth { Stop(__func__); }
- (void)setBorderRightWidth:(NSString *)borderRightWidth { Stop(__func__); }
- (NSString *)borderBottomWidth { Stop(__func__); }
- (void)setBorderBottomWidth:(NSString *)borderBottomWidth { Stop(__func__); }
- (NSString *)borderLeftWidth { Stop(__func__); }
- (void)setBorderLeftWidth:(NSString *)borderLeftWidth { Stop(__func__); }
- (NSString *)borderWidth { Stop(__func__); }
- (void)setBorderWidth:(NSString *)borderWidth { Stop(__func__); }
- (NSString *)bottom { Stop(__func__); }
- (void)setBottom:(NSString *)bottom { Stop(__func__); }
- (NSString *)captionSide { Stop(__func__); }
- (void)setCaptionSide:(NSString *)captionSide { Stop(__func__); }
- (NSString *)clear { Stop(__func__); }
- (void)setClear:(NSString *)clear { Stop(__func__); }
- (NSString *)clip { Stop(__func__); }
- (void)setClip:(NSString *)clip { Stop(__func__); }
- (NSString *)color { Stop(__func__); }
- (void)setColor:(NSString *)color { Stop(__func__); }
- (NSString *)content { Stop(__func__); }
- (void)setContent:(NSString *)content { Stop(__func__); }
- (NSString *)counterIncrement { Stop(__func__); }
- (void)setCounterIncrement:(NSString *)counterIncrement { Stop(__func__); }
- (NSString *)counterReset { Stop(__func__); }
- (void)setCounterReset:(NSString *)counterReset { Stop(__func__); }
- (NSString *)cue { Stop(__func__); }
- (void)setCue:(NSString *)cue { Stop(__func__); }
- (NSString *)cueAfter { Stop(__func__); }
- (void)setCueAfter:(NSString *)cueAfter { Stop(__func__); }
- (NSString *)cueBefore { Stop(__func__); }
- (void)setCueBefore:(NSString *)cueBefore { Stop(__func__); }
- (NSString *)cursor { Stop(__func__); }
- (void)setCursor:(NSString *)cursor { Stop(__func__); }
- (NSString *)direction { Stop(__func__); }
- (void)setDirection:(NSString *)direction { Stop(__func__); }
- (NSString *)display { Stop(__func__); }
- (void)setDisplay:(NSString *)display { Stop(__func__); }
- (NSString *)elevation { Stop(__func__); }
- (void)setElevation:(NSString *)elevation { Stop(__func__); }
- (NSString *)emptyCells { Stop(__func__); }
- (void)setEmptyCells:(NSString *)emptyCells { Stop(__func__); }
- (NSString *)cssFloat { Stop(__func__); }
- (void)setCssFloat:(NSString *)cssFloat { Stop(__func__); }
- (NSString *)font { Stop(__func__); }
- (void)setFont:(NSString *)font { Stop(__func__); }
- (NSString *)fontFamily { Stop(__func__); }
- (void)setFontFamily:(NSString *)fontFamily { Stop(__func__); }
- (NSString *)fontSize { Stop(__func__); }
- (void)setFontSize:(NSString *)fontSize { Stop(__func__); }
- (NSString *)fontSizeAdjust { Stop(__func__); }
- (void)setFontSizeAdjust:(NSString *)fontSizeAdjust { Stop(__func__); }
- (NSString *)fontStretch { Stop(__func__); }
- (void)setFontStretch:(NSString *)fontStretch { Stop(__func__); }
- (NSString *)fontStyle { Stop(__func__); }
- (void)setFontStyle:(NSString *)fontStyle { Stop(__func__); }
- (NSString *)fontVariant { Stop(__func__); }
- (void)setFontVariant:(NSString *)fontVariant { Stop(__func__); }
- (NSString *)fontWeight { Stop(__func__); }
- (void)setFontWeight:(NSString *)fontWeight { Stop(__func__); }
- (NSString *)height { Stop(__func__); }
- (void)setHeight:(NSString *)height { Stop(__func__); }
- (NSString *)left { Stop(__func__); }
- (void)setLeft:(NSString *)left { Stop(__func__); }
- (NSString *)letterSpacing { Stop(__func__); }
- (void)setLetterSpacing:(NSString *)letterSpacing { Stop(__func__); }
- (NSString *)lineHeight { Stop(__func__); }
- (void)setLineHeight:(NSString *)lineHeight { Stop(__func__); }
- (NSString *)listStyle { Stop(__func__); }
- (void)setListStyle:(NSString *)listStyle { Stop(__func__); }
- (NSString *)listStyleImage { Stop(__func__); }
- (void)setListStyleImage:(NSString *)listStyleImage { Stop(__func__); }
- (NSString *)listStylePosition { Stop(__func__); }
- (void)setListStylePosition:(NSString *)listStylePosition { Stop(__func__); }
- (NSString *)listStyleType { Stop(__func__); }
- (void)setListStyleType:(NSString *)listStyleType { Stop(__func__); }
- (NSString *)margin { Stop(__func__); }
- (void)setMargin:(NSString *)margin { Stop(__func__); }
- (NSString *)marginTop { Stop(__func__); }
- (void)setMarginTop:(NSString *)marginTop { Stop(__func__); }
- (NSString *)marginRight { Stop(__func__); }
- (void)setMarginRight:(NSString *)marginRight { Stop(__func__); }
- (NSString *)marginBottom { Stop(__func__); }
- (void)setMarginBottom:(NSString *)marginBottom { Stop(__func__); }
- (NSString *)marginLeft { Stop(__func__); }
- (void)setMarginLeft:(NSString *)marginLeft { Stop(__func__); }
- (NSString *)markerOffset { Stop(__func__); }
- (void)setMarkerOffset:(NSString *)markerOffset { Stop(__func__); }
- (NSString *)marks { Stop(__func__); }
- (void)setMarks:(NSString *)marks { Stop(__func__); }
- (NSString *)maxHeight { Stop(__func__); }
- (void)setMaxHeight:(NSString *)maxHeight { Stop(__func__); }
- (NSString *)maxWidth { Stop(__func__); }
- (void)setMaxWidth:(NSString *)maxWidth { Stop(__func__); }
- (NSString *)minHeight { Stop(__func__); }
- (void)setMinHeight:(NSString *)minHeight { Stop(__func__); }
- (NSString *)minWidth { Stop(__func__); }
- (void)setMinWidth:(NSString *)minWidth { Stop(__func__); }
- (NSString *)orphans { Stop(__func__); }
- (void)setOrphans:(NSString *)orphans { Stop(__func__); }
- (NSString *)outline { Stop(__func__); }
- (void)setOutline:(NSString *)outline { Stop(__func__); }
- (NSString *)outlineColor { Stop(__func__); }
- (void)setOutlineColor:(NSString *)outlineColor { Stop(__func__); }
- (NSString *)outlineStyle { Stop(__func__); }
- (void)setOutlineStyle:(NSString *)outlineStyle { Stop(__func__); }
- (NSString *)outlineWidth { Stop(__func__); }
- (void)setOutlineWidth:(NSString *)outlineWidth { Stop(__func__); }
- (NSString *)overflow { Stop(__func__); }
- (void)setOverflow:(NSString *)overflow { Stop(__func__); }
- (NSString *)padding { Stop(__func__); }
- (void)setPadding:(NSString *)padding { Stop(__func__); }
- (NSString *)paddingTop { Stop(__func__); }
- (void)setPaddingTop:(NSString *)paddingTop { Stop(__func__); }
- (NSString *)paddingRight { Stop(__func__); }
- (void)setPaddingRight:(NSString *)paddingRight { Stop(__func__); }
- (NSString *)paddingBottom { Stop(__func__); }
- (void)setPaddingBottom:(NSString *)paddingBottom { Stop(__func__); }
- (NSString *)paddingLeft { Stop(__func__); }
- (void)setPaddingLeft:(NSString *)paddingLeft { Stop(__func__); }
- (NSString *)page { Stop(__func__); }
- (void)setPage:(NSString *)page { Stop(__func__); }
- (NSString *)pageBreakAfter { Stop(__func__); }
- (void)setPageBreakAfter:(NSString *)pageBreakAfter { Stop(__func__); }
- (NSString *)pageBreakBefore { Stop(__func__); }
- (void)setPageBreakBefore:(NSString *)pageBreakBefore { Stop(__func__); }
- (NSString *)pageBreakInside { Stop(__func__); }
- (void)setPageBreakInside:(NSString *)pageBreakInside { Stop(__func__); }
- (NSString *)pause { Stop(__func__); }
- (void)setPause:(NSString *)pause { Stop(__func__); }
- (NSString *)pauseAfter { Stop(__func__); }
- (void)setPauseAfter:(NSString *)pauseAfter { Stop(__func__); }
- (NSString *)pauseBefore { Stop(__func__); }
- (void)setPauseBefore:(NSString *)pauseBefore { Stop(__func__); }
- (NSString *)pitch { Stop(__func__); }
- (void)setPitch:(NSString *)pitch { Stop(__func__); }
- (NSString *)pitchRange { Stop(__func__); }
- (void)setPitchRange:(NSString *)pitchRange { Stop(__func__); }
- (NSString *)playDuring { Stop(__func__); }
- (void)setPlayDuring:(NSString *)playDuring { Stop(__func__); }
- (NSString *)position { Stop(__func__); }
- (void)setPosition:(NSString *)position { Stop(__func__); }
- (NSString *)quotes { Stop(__func__); }
- (void)setQuotes:(NSString *)quotes { Stop(__func__); }
- (NSString *)richness { Stop(__func__); }
- (void)setRichness:(NSString *)richness { Stop(__func__); }
- (NSString *)right { Stop(__func__); }
- (void)setRight:(NSString *)right { Stop(__func__); }
- (NSString *)size { Stop(__func__); }
- (void)setSize:(NSString *)size { Stop(__func__); }
- (NSString *)speak { Stop(__func__); }
- (void)setSpeak:(NSString *)speak { Stop(__func__); }
- (NSString *)speakHeader { Stop(__func__); }
- (void)setSpeakHeader:(NSString *)speakHeader { Stop(__func__); }
- (NSString *)speakNumeral { Stop(__func__); }
- (void)setSpeakNumeral:(NSString *)speakNumeral { Stop(__func__); }
- (NSString *)speakPunctuation { Stop(__func__); }
- (void)setSpeakPunctuation:(NSString *)speakPunctuation { Stop(__func__); }
- (NSString *)speechRate { Stop(__func__); }
- (void)setSpeechRate:(NSString *)speechRate { Stop(__func__); }
- (NSString *)stress { Stop(__func__); }
- (void)setStress:(NSString *)stress { Stop(__func__); }
- (NSString *)tableLayout { Stop(__func__); }
- (void)setTableLayout:(NSString *)tableLayout { Stop(__func__); }
- (NSString *)textAlign { Stop(__func__); }
- (void)setTextAlign:(NSString *)textAlign { Stop(__func__); }
- (NSString *)textDecoration { Stop(__func__); }
- (void)setTextDecoration:(NSString *)textDecoration { Stop(__func__); }
- (NSString *)textIndent { Stop(__func__); }
- (void)setTextIndent:(NSString *)textIndent { Stop(__func__); }
- (NSString *)textShadow { Stop(__func__); }
- (void)setTextShadow:(NSString *)textShadow { Stop(__func__); }
- (NSString *)textTransform { Stop(__func__); }
- (void)setTextTransform:(NSString *)textTransform { Stop(__func__); }
- (NSString *)top { Stop(__func__); }
- (void)setTop:(NSString *)top { Stop(__func__); }
- (NSString *)unicodeBidi { Stop(__func__); }
- (void)setUnicodeBidi:(NSString *)unicodeBidi { Stop(__func__); }
- (NSString *)verticalAlign { Stop(__func__); }
- (void)setVerticalAlign:(NSString *)verticalAlign { Stop(__func__); }
- (NSString *)visibility { Stop(__func__); }
- (void)setVisibility:(NSString *)visibility { Stop(__func__); }
- (NSString *)voiceFamily { Stop(__func__); }
- (void)setVoiceFamily:(NSString *)voiceFamily { Stop(__func__); }
- (NSString *)volume { Stop(__func__); }
- (void)setVolume:(NSString *)volume { Stop(__func__); }
- (NSString *)whiteSpace { Stop(__func__); }
- (void)setWhiteSpace:(NSString *)whiteSpace { Stop(__func__); }
- (NSString *)widows { Stop(__func__); }
- (void)setWidows:(NSString *)widows { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)width { Stop(__func__); }
- (NSString *)wordSpacing { Stop(__func__); }
- (void)setWordSpacing:(NSString *)wordSpacing { Stop(__func__); }
- (NSString *)zIndex { Stop(__func__); }
- (void)setZIndex:(NSString *)zIndex { Stop(__func__); }
- (void)setProperty:(NSString *)propertyName :(NSString *)value :(NSString *)priority { Stop(__func__); }
@end

@implementation DOMCSSStyleRule
- (NSString *)selectorText { Stop(__func__); }
- (void)setSelectorText:(NSString *)value { Stop(__func__); }
- (DOMCSSStyleDeclaration *)style { Stop(__func__); }
@end

@implementation DOMCSSStyleSheet
- (DOMCSSRule *)ownerRule { Stop(__func__); }
- (DOMCSSRuleList *)cssRules { Stop(__func__); }
- (DOMCSSRuleList *)rules { Stop(__func__); }
- (unsigned int)insertRule:(NSString *)rule index:(unsigned int)index { Stop(__func__); }
- (void)deleteRule:(unsigned int)index { Stop(__func__); }
- (int)addRule:(NSString *)selector style:(NSString *)style index:(unsigned int)index { Stop(__func__); }
- (void)removeRule:(unsigned int)index { Stop(__func__); }
- (unsigned int)insertRule:(NSString *)rule :(unsigned int)index { Stop(__func__); }
@end

@implementation DOMCSSUnknownRule
@end

@implementation DOMCSSValue
- (NSString *)cssText { Stop(__func__); }
- (void)setCssText:(NSString *)value { Stop(__func__); }
- (unsigned short)cssValueType { Stop(__func__); }
@end

@implementation DOMCSSValueList
- (unsigned int)length { Stop(__func__); }
- (DOMCSSValue *)item:(unsigned int)index { Stop(__func__); }
@end

@implementation DOMCharacterData
- (NSString *)data { Stop(__func__); }
- (void)setData:(NSString *)value { Stop(__func__); }
- (unsigned int)length { Stop(__func__); }
- (NSString *)substringData:(unsigned int)offset length:(unsigned int)length { Stop(__func__); }
- (void)appendData:(NSString *)data { Stop(__func__); }
- (void)insertData:(unsigned int)offset data:(NSString *)data { Stop(__func__); }
- (void)deleteData:(unsigned int)offset length:(unsigned int)length { Stop(__func__); }
- (void)replaceData:(unsigned int)offset length:(unsigned int)length data:(NSString *)data { Stop(__func__); }
- (NSString *)substringData:(unsigned int)offset :(unsigned int)length { Stop(__func__); }
- (void)insertData:(unsigned int)offset :(NSString *)data { Stop(__func__); }
- (void)deleteData:(unsigned int)offset :(unsigned int)length { Stop(__func__); }
- (void)replaceData:(unsigned int)offset :(unsigned int)length :(NSString *)data { Stop(__func__); }
@end

@implementation DOMComment
@end

@implementation DOMCounter
- (NSString *)identifier { Stop(__func__); }
- (NSString *)listStyle { Stop(__func__); }
- (NSString *)separator { Stop(__func__); }
@end

@implementation DOMDocument
- (DOMDocumentType *)doctype { Stop(__func__); }
- (DOMImplementation *)implementation { Stop(__func__); }
- (DOMElement *)documentElement { Stop(__func__); }
- (NSString *)inputEncoding { Stop(__func__); }
- (NSString *)xmlEncoding { Stop(__func__); }
- (NSString *)xmlVersion { Stop(__func__); }
- (void)setXmlVersion:(NSString *)value { Stop(__func__); }
- (BOOL)xmlStandalone { Stop(__func__); }
- (void)setXmlStandalone:(BOOL)value { Stop(__func__); }
- (NSString *)documentURI { Stop(__func__); }
- (void)setDocumentURI:(NSString *)value { Stop(__func__); }
- (DOMAbstractView *)defaultView { Stop(__func__); }
- (DOMStyleSheetList *)styleSheets { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)referrer { Stop(__func__); }
- (NSString *)domain { Stop(__func__); }
- (NSString *)URL { Stop(__func__); }
- (NSString *)cookie { Stop(__func__); }
- (void)setCookie:(NSString *)value { Stop(__func__); }
- (DOMHTMLElement *)body { Stop(__func__); }
- (void)setBody:(DOMHTMLElement *)value { Stop(__func__); }
- (DOMHTMLCollection *)images { Stop(__func__); }
- (DOMHTMLCollection *)applets { Stop(__func__); }
- (DOMHTMLCollection *)links { Stop(__func__); }
- (DOMHTMLCollection *)forms { Stop(__func__); }
- (DOMHTMLCollection *)anchors { Stop(__func__); }
- (NSString *)lastModified { Stop(__func__); }
- (NSString *)charset { Stop(__func__); }
- (void)setCharset:(NSString *)value { Stop(__func__); }
- (NSString *)defaultCharset { Stop(__func__); }
- (NSString *)readyState { Stop(__func__); }
- (NSString *)characterSet { Stop(__func__); }
- (NSString *)preferredStylesheetSet { Stop(__func__); }
- (NSString *)selectedStylesheetSet { Stop(__func__); }
- (void)setSelectedStylesheetSet:(NSString *)value { Stop(__func__); }
- (DOMElement *)activeElement { Stop(__func__); }
- (DOMElement *)createElement:(NSString *)tagName { Stop(__func__); }
- (DOMDocumentFragment *)createDocumentFragment { Stop(__func__); }
- (DOMText *)createTextNode:(NSString *)data { Stop(__func__); }
- (DOMComment *)createComment:(NSString *)data { Stop(__func__); }
- (DOMCDATASection *)createCDATASection:(NSString *)data { Stop(__func__); }
- (DOMProcessingInstruction *)createProcessingInstruction:(NSString *)target data:(NSString *)data { Stop(__func__); }
- (DOMAttr *)createAttribute:(NSString *)name { Stop(__func__); }
- (DOMEntityReference *)createEntityReference:(NSString *)name { Stop(__func__); }
- (DOMNodeList *)getElementsByTagName:(NSString *)tagname { Stop(__func__); }
- (DOMNode *)importNode:(DOMNode *)importedNode deep:(BOOL)deep { Stop(__func__); }
- (DOMElement *)createElementNS:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName { Stop(__func__); }
- (DOMAttr *)createAttributeNS:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName { Stop(__func__); }
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (DOMNode *)adoptNode:(DOMNode *)source { Stop(__func__); }
- (DOMEvent *)createEvent:(NSString *)eventType { Stop(__func__); }
- (DOMRange *)createRange { Stop(__func__); }
- (DOMNodeIterator *)createNodeIterator:(DOMNode *)root whatToShow:(unsigned int)whatToShow filter:(id<DOMNodeFilter>)filter expandEntityReferences:(BOOL)expandEntityReferences { Stop(__func__); }
- (DOMTreeWalker *)createTreeWalker:(DOMNode *)root whatToShow:(unsigned int)whatToShow filter:(id<DOMNodeFilter>)filter expandEntityReferences:(BOOL)expandEntityReferences { Stop(__func__); }
- (DOMCSSStyleDeclaration *)getOverrideStyle:(DOMElement *)element pseudoElement:(NSString *)pseudoElement { Stop(__func__); }
- (DOMXPathExpression *)createExpression:(NSString *)expression resolver:(id<DOMXPathNSResolver>)resolver { Stop(__func__); }
- (id<DOMXPathNSResolver>)createNSResolver:(DOMNode *)nodeResolver { Stop(__func__); }
- (DOMXPathResult *)evaluate:(NSString *)expression contextNode:(DOMNode *)contextNode resolver:(id<DOMXPathNSResolver>)resolver type:(unsigned short)type inResult:(DOMXPathResult *)inResult { Stop(__func__); }
- (BOOL)execCommand:(NSString *)command userInterface:(BOOL)userInterface value:(NSString *)value { Stop(__func__); }
- (BOOL)execCommand:(NSString *)command userInterface:(BOOL)userInterface { Stop(__func__); }
- (BOOL)execCommand:(NSString *)command { Stop(__func__); }
- (BOOL)queryCommandEnabled:(NSString *)command { Stop(__func__); }
- (BOOL)queryCommandIndeterm:(NSString *)command { Stop(__func__); }
- (BOOL)queryCommandState:(NSString *)command { Stop(__func__); }
- (BOOL)queryCommandSupported:(NSString *)command { Stop(__func__); }
- (NSString *)queryCommandValue:(NSString *)command { Stop(__func__); }
- (DOMNodeList *)getElementsByName:(NSString *)elementName { Stop(__func__); }
- (DOMElement *)elementFromPoint:(int)x y:(int)y { Stop(__func__); }
- (DOMCSSStyleDeclaration *)createCSSStyleDeclaration { Stop(__func__); }
- (DOMCSSStyleDeclaration *)getComputedStyle:(DOMElement *)element pseudoElement:(NSString *)pseudoElement { Stop(__func__); }
- (DOMCSSRuleList *)getMatchedCSSRules:(DOMElement *)element pseudoElement:(NSString *)pseudoElement { Stop(__func__); }
- (DOMCSSRuleList *)getMatchedCSSRules:(DOMElement *)element pseudoElement:(NSString *)pseudoElement authorOnly:(BOOL)authorOnly { Stop(__func__); }
- (DOMNodeList *)getElementsByClassName:(NSString *)classNames { Stop(__func__); }
- (BOOL)hasFocus { Stop(__func__); }
- (void)webkitCancelFullScreen { Stop(__func__); }
- (DOMElement *)getElementById:(NSString *)elementId { Stop(__func__); }
- (DOMElement *)querySelector:(NSString *)selectors { Stop(__func__); }
- (DOMNodeList *)querySelectorAll:(NSString *)selectors { Stop(__func__); }
- (DOMProcessingInstruction *)createProcessingInstruction:(NSString *)target :(NSString *)data { Stop(__func__); }
- (DOMNode *)importNode:(DOMNode *)importedNode :(BOOL)deep { Stop(__func__); }
- (DOMElement *)createElementNS:(NSString *)namespaceURI :(NSString *)qualifiedName { Stop(__func__); }
- (DOMAttr *)createAttributeNS:(NSString *)namespaceURI :(NSString *)qualifiedName { Stop(__func__); }
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (DOMNodeIterator *)createNodeIterator:(DOMNode *)root :(unsigned int)whatToShow :(id<DOMNodeFilter>)filter :(BOOL)expandEntityReferences { Stop(__func__); }
- (DOMTreeWalker *)createTreeWalker:(DOMNode *)root :(unsigned int)whatToShow :(id<DOMNodeFilter>)filter :(BOOL)expandEntityReferences { Stop(__func__); }
- (DOMCSSStyleDeclaration *)getOverrideStyle:(DOMElement *)element :(NSString *)pseudoElement { Stop(__func__); }
- (DOMXPathExpression *)createExpression:(NSString *)expression :(id<DOMXPathNSResolver>)resolver { Stop(__func__); }
- (DOMXPathResult *)evaluate:(NSString *)expression :(DOMNode *)contextNode :(id<DOMXPathNSResolver>)resolver :(unsigned short)type :(DOMXPathResult *)inResult { Stop(__func__); }
- (DOMCSSStyleDeclaration *)getComputedStyle:(DOMElement *)element :(NSString *)pseudoElement { Stop(__func__); }
- (WebFrame *)webFrame { Stop(__func__); }
- (NSURL *)URLWithAttributeString:(NSString *)string { Stop(__func__); }
@end

@implementation DOMDocumentFragment
@end

@implementation DOMDocumentType
- (NSString *)name { Stop(__func__); }
- (DOMNamedNodeMap *)entities { Stop(__func__); }
- (DOMNamedNodeMap *)notations { Stop(__func__); }
- (NSString *)publicId { Stop(__func__); }
- (NSString *)systemId { Stop(__func__); }
- (NSString *)internalSubset { Stop(__func__); }
@end

@implementation DOMElement
- (NSString *)tagName { Stop(__func__); }
- (DOMCSSStyleDeclaration *)style { Stop(__func__); }
- (int)offsetLeft { Stop(__func__); }
- (int)offsetTop { Stop(__func__); }
- (int)offsetWidth { Stop(__func__); }
- (int)offsetHeight { Stop(__func__); }
- (int)clientLeft { Stop(__func__); }
- (int)clientTop { Stop(__func__); }
- (int)clientWidth { Stop(__func__); }
- (int)clientHeight { Stop(__func__); }
- (int)scrollLeft { Stop(__func__); }
- (void)setScrollLeft:(int)value { Stop(__func__); }
- (int)scrollTop { Stop(__func__); }
- (void)setScrollTop:(int)value { Stop(__func__); }
- (int)scrollWidth { Stop(__func__); }
- (int)scrollHeight { Stop(__func__); }
- (DOMElement *)offsetParent { Stop(__func__); }
- (NSString *)innerHTML { Stop(__func__); }
- (void)setInnerHTML:(NSString *)value { Stop(__func__); }
- (NSString *)outerHTML { Stop(__func__); }
- (void)setOuterHTML:(NSString *)value { Stop(__func__); }
- (NSString *)className { Stop(__func__); }
- (void)setClassName:(NSString *)value { Stop(__func__); }
- (NSString *)innerText { Stop(__func__); }
- (DOMElement *)previousElementSibling { Stop(__func__); }
- (DOMElement *)nextElementSibling { Stop(__func__); }
- (DOMElement *)firstElementChild { Stop(__func__); }
- (DOMElement *)lastElementChild { Stop(__func__); }
- (unsigned int)childElementCount { Stop(__func__); }
- (NSString *)getAttribute:(NSString *)name { Stop(__func__); }
- (void)setAttribute:(NSString *)name value:(NSString *)value { Stop(__func__); }
- (void)removeAttribute:(NSString *)name { Stop(__func__); }
- (DOMAttr *)getAttributeNode:(NSString *)name { Stop(__func__); }
- (DOMAttr *)setAttributeNode:(DOMAttr *)newAttr { Stop(__func__); }
- (DOMAttr *)removeAttributeNode:(DOMAttr *)oldAttr { Stop(__func__); }
- (DOMNodeList *)getElementsByTagName:(NSString *)name { Stop(__func__); }
- (NSString *)getAttributeNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (void)setAttributeNS:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName value:(NSString *)value { Stop(__func__); }
- (void)removeAttributeNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (DOMAttr *)getAttributeNodeNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (DOMAttr *)setAttributeNodeNS:(DOMAttr *)newAttr { Stop(__func__); }
- (BOOL)hasAttribute:(NSString *)name { Stop(__func__); }
- (BOOL)hasAttributeNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (void)focus { Stop(__func__); }
- (void)blur { Stop(__func__); }
- (void)scrollIntoView:(BOOL)alignWithTop { Stop(__func__); }
- (void)scrollIntoViewIfNeeded:(BOOL)centerIfNeeded { Stop(__func__); }
- (DOMNodeList *)getElementsByClassName:(NSString *)name { Stop(__func__); }
- (void)webkitRequestFullScreen:(unsigned short)flags { Stop(__func__); }
- (DOMElement *)querySelector:(NSString *)selectors { Stop(__func__); }
- (DOMNodeList *)querySelectorAll:(NSString *)selectors { Stop(__func__); }
- (void)setAttribute:(NSString *)name :(NSString *)value { Stop(__func__); }
- (NSString *)getAttributeNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (void)setAttributeNS:(NSString *)namespaceURI :(NSString *)qualifiedName :(NSString *)value { Stop(__func__); }
- (void)removeAttributeNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (DOMNodeList *)getElementsByTagNameNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (DOMAttr *)getAttributeNodeNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (BOOL)hasAttributeNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (void)scrollByLines:(int)lines { Stop(__func__); }
- (void)scrollByPages:(int)pages { Stop(__func__); }
- (NSImage *)image { Stop(__func__); }
@end

@implementation DOMEntity
- (NSString *)publicId { Stop(__func__); }
- (NSString *)systemId { Stop(__func__); }
- (NSString *)notationName { Stop(__func__); }
@end

@implementation DOMEntityReference
@end

@implementation DOMEvent
- (NSString *)type { Stop(__func__); }
- (id<DOMEventTarget>)target { Stop(__func__); }
- (id<DOMEventTarget>)currentTarget { Stop(__func__); }
- (unsigned short)eventPhase { Stop(__func__); }
- (BOOL)bubbles { Stop(__func__); }
- (BOOL)cancelable { Stop(__func__); }
- (DOMTimeStamp)timeStamp { Stop(__func__); }
- (id<DOMEventTarget>)srcElement { Stop(__func__); }
- (BOOL)returnValue { Stop(__func__); }
- (void)setReturnValue:(BOOL)value { Stop(__func__); }
- (BOOL)cancelBubble { Stop(__func__); }
- (void)setCancelBubble:(BOOL)value { Stop(__func__); }
- (void)stopPropagation { Stop(__func__); }
- (void)preventDefault { Stop(__func__); }
- (void)initEvent:(NSString *)eventTypeArg canBubbleArg:(BOOL)canBubbleArg cancelableArg:(BOOL)cancelableArg { Stop(__func__); }
- (void)initEvent:(NSString *)eventTypeArg :(BOOL)canBubbleArg :(BOOL)cancelableArg { Stop(__func__); }
@end

@implementation DOMFile
- (NSString *)name { Stop(__func__); }
@end

@implementation DOMFileList
- (unsigned int)length { Stop(__func__); }
- (DOMFile *)item:(unsigned int)index { Stop(__func__); }
@end

@implementation DOMHTMLAnchorElement
- (NSString *)charset { Stop(__func__); }
- (void)setCharset:(NSString *)value { Stop(__func__); }
- (NSString *)coords { Stop(__func__); }
- (void)setCoords:(NSString *)value { Stop(__func__); }
- (NSString *)hreflang { Stop(__func__); }
- (void)setHreflang:(NSString *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)rel { Stop(__func__); }
- (void)setRel:(NSString *)value { Stop(__func__); }
- (NSString *)rev { Stop(__func__); }
- (void)setRev:(NSString *)value { Stop(__func__); }
- (NSString *)shape { Stop(__func__); }
- (void)setShape:(NSString *)value { Stop(__func__); }
- (NSString *)target { Stop(__func__); }
- (void)setTarget:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
- (NSString *)text { Stop(__func__); }
- (NSURL *)absoluteLinkURL { Stop(__func__); }
- (NSString *)href { Stop(__func__); }
- (void)setHref:(NSString *)value { Stop(__func__); }
- (NSString *)protocol { Stop(__func__); }
- (NSString *)host { Stop(__func__); }
- (NSString *)hostname { Stop(__func__); }
- (NSString *)port { Stop(__func__); }
- (NSString *)pathname { Stop(__func__); }
- (NSString *)search { Stop(__func__); }
- (NSString *)hashName { Stop(__func__); }
@end

@implementation DOMHTMLAppletElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)alt { Stop(__func__); }
- (void)setAlt:(NSString *)value { Stop(__func__); }
- (NSString *)archive { Stop(__func__); }
- (void)setArchive:(NSString *)value { Stop(__func__); }
- (NSString *)code { Stop(__func__); }
- (void)setCode:(NSString *)value { Stop(__func__); }
- (NSString *)codeBase { Stop(__func__); }
- (void)setCodeBase:(NSString *)value { Stop(__func__); }
- (NSString *)height { Stop(__func__); }
- (void)setHeight:(NSString *)value { Stop(__func__); }
- (int)hspace { Stop(__func__); }
- (void)setHspace:(int)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)object { Stop(__func__); }
- (void)setObject:(NSString *)value { Stop(__func__); }
- (int)vspace { Stop(__func__); }
- (void)setVspace:(int)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLAreaElement
- (NSString *)alt { Stop(__func__); }
- (void)setAlt:(NSString *)value { Stop(__func__); }
- (NSString *)coords { Stop(__func__); }
- (void)setCoords:(NSString *)value { Stop(__func__); }
- (BOOL)noHref { Stop(__func__); }
- (void)setNoHref:(BOOL)value { Stop(__func__); }
- (NSString *)shape { Stop(__func__); }
- (void)setShape:(NSString *)value { Stop(__func__); }
- (NSString *)target { Stop(__func__); }
- (void)setTarget:(NSString *)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
- (NSURL *)absoluteLinkURL { Stop(__func__); }
- (NSString *)href { Stop(__func__); }
- (void)setHref:(NSString *)value { Stop(__func__); }
- (NSString *)protocol { Stop(__func__); }
- (NSString *)host { Stop(__func__); }
- (NSString *)hostname { Stop(__func__); }
- (NSString *)port { Stop(__func__); }
- (NSString *)pathname { Stop(__func__); }
- (NSString *)search { Stop(__func__); }
- (NSString *)hashName { Stop(__func__); }
@end

@implementation DOMHTMLBRElement
- (NSString *)clear { Stop(__func__); }
- (void)setClear:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLBaseElement
- (NSString *)href { Stop(__func__); }
- (void)setHref:(NSString *)value { Stop(__func__); }
- (NSString *)target { Stop(__func__); }
- (void)setTarget:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLBaseFontElement
- (NSString *)color { Stop(__func__); }
- (void)setColor:(NSString *)value { Stop(__func__); }
- (NSString *)face { Stop(__func__); }
- (void)setFace:(NSString *)value { Stop(__func__); }
- (NSString *)size { Stop(__func__); }
- (void)setSize:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLBodyElement
- (NSString *)aLink { Stop(__func__); }
- (void)setALink:(NSString *)value { Stop(__func__); }
- (NSString *)background { Stop(__func__); }
- (void)setBackground:(NSString *)value { Stop(__func__); }
- (NSString *)bgColor { Stop(__func__); }
- (void)setBgColor:(NSString *)value { Stop(__func__); }
- (NSString *)link { Stop(__func__); }
- (void)setLink:(NSString *)value { Stop(__func__); }
- (NSString *)text { Stop(__func__); }
- (void)setText:(NSString *)value { Stop(__func__); }
- (NSString *)vLink { Stop(__func__); }
- (void)setVLink:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLButtonElement
- (BOOL)autofocus { Stop(__func__); }
- (void)setAutofocus:(BOOL)value { Stop(__func__); }
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (BOOL)willValidate { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
- (void)click { Stop(__func__); }
@end

@implementation DOMHTMLCollection
- (unsigned int)length { Stop(__func__); }
- (DOMNode *)item:(unsigned int)index { Stop(__func__); }
- (DOMNode *)namedItem:(NSString *)name { Stop(__func__); }
- (DOMNodeList *)tags:(NSString *)name { Stop(__func__); }
@end

@implementation DOMHTMLDListElement
- (BOOL)compact { Stop(__func__); }
- (void)setCompact:(BOOL)value { Stop(__func__); }
@end

@implementation DOMHTMLDirectoryElement
- (BOOL)compact { Stop(__func__); }
- (void)setCompact:(BOOL)value { Stop(__func__); }
@end

@implementation DOMHTMLDivElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLDocument
- (DOMHTMLCollection *)embeds { Stop(__func__); }
- (DOMHTMLCollection *)plugins { Stop(__func__); }
- (DOMHTMLCollection *)scripts { Stop(__func__); }
- (int)width { Stop(__func__); }
- (int)height { Stop(__func__); }
- (NSString *)dir { Stop(__func__); }
- (void)setDir:(NSString *)value { Stop(__func__); }
- (NSString *)designMode { Stop(__func__); }
- (void)setDesignMode:(NSString *)value { Stop(__func__); }
- (NSString *)compatMode { Stop(__func__); }
- (NSString *)bgColor { Stop(__func__); }
- (void)setBgColor:(NSString *)value { Stop(__func__); }
- (NSString *)fgColor { Stop(__func__); }
- (void)setFgColor:(NSString *)value { Stop(__func__); }
- (NSString *)alinkColor { Stop(__func__); }
- (void)setAlinkColor:(NSString *)value { Stop(__func__); }
- (NSString *)linkColor { Stop(__func__); }
- (void)setLinkColor:(NSString *)value { Stop(__func__); }
- (NSString *)vlinkColor { Stop(__func__); }
- (void)setVlinkColor:(NSString *)value { Stop(__func__); }
- (void)open { Stop(__func__); }
- (void)close { Stop(__func__); }
- (void)write:(NSString *)text { Stop(__func__); }
- (void)writeln:(NSString *)text { Stop(__func__); }
- (void)clear { Stop(__func__); }
- (void)captureEvents { Stop(__func__); }
- (void)releaseEvents { Stop(__func__); }
- (DOMDocumentFragment *)createDocumentFragmentWithMarkupString:(NSString *)markupString baseURL:(NSURL *)baseURL { Stop(__func__); }
- (DOMDocumentFragment *)createDocumentFragmentWithText:(NSString *)text { Stop(__func__); }
@end

@implementation DOMHTMLElement
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)lang { Stop(__func__); }
- (void)setLang:(NSString *)value { Stop(__func__); }
- (NSString *)dir { Stop(__func__); }
- (void)setDir:(NSString *)value { Stop(__func__); }
- (int)tabIndex { Stop(__func__); }
- (void)setTabIndex:(int)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
- (NSString *)innerText { Stop(__func__); }
- (void)setInnerText:(NSString *)value { Stop(__func__); }
- (NSString *)outerText { Stop(__func__); }
- (void)setOuterText:(NSString *)value { Stop(__func__); }
- (NSString *)contentEditable { Stop(__func__); }
- (void)setContentEditable:(NSString *)value { Stop(__func__); }
- (BOOL)isContentEditable { Stop(__func__); }
- (NSString *)idName { Stop(__func__); }
- (void)setIdName:(NSString *)value { Stop(__func__); }
- (DOMHTMLCollection *)children { Stop(__func__); }
- (NSString *)titleDisplayString { Stop(__func__); }
- (void)click { Stop(__func__); }
@end

@implementation DOMHTMLEmbedElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (int)height { Stop(__func__); }
- (void)setHeight:(int)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)src { Stop(__func__); }
- (void)setSrc:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (int)width { Stop(__func__); }
- (void)setWidth:(int)value { Stop(__func__); }
@end

@implementation DOMHTMLFieldSetElement
- (DOMHTMLFormElement *)form { Stop(__func__); }
@end

@implementation DOMHTMLFontElement
- (NSString *)color { Stop(__func__); }
- (void)setColor:(NSString *)value { Stop(__func__); }
- (NSString *)face { Stop(__func__); }
- (void)setFace:(NSString *)value { Stop(__func__); }
- (NSString *)size { Stop(__func__); }
- (void)setSize:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLFormElement
- (NSString *)acceptCharset { Stop(__func__); }
- (void)setAcceptCharset:(NSString *)value { Stop(__func__); }
- (NSString *)action { Stop(__func__); }
- (void)setAction:(NSString *)value { Stop(__func__); }
- (NSString *)enctype { Stop(__func__); }
- (void)setEnctype:(NSString *)value { Stop(__func__); }
- (NSString *)encoding { Stop(__func__); }
- (void)setEncoding:(NSString *)value { Stop(__func__); }
- (NSString *)method { Stop(__func__); }
- (void)setMethod:(NSString *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)target { Stop(__func__); }
- (void)setTarget:(NSString *)value { Stop(__func__); }
- (DOMHTMLCollection *)elements { Stop(__func__); }
- (int)length { Stop(__func__); }
- (void)submit { Stop(__func__); }
- (void)reset { Stop(__func__); }
@end

@implementation DOMHTMLFrameElement
- (NSString *)frameBorder { Stop(__func__); }
- (void)setFrameBorder:(NSString *)value { Stop(__func__); }
- (NSString *)longDesc { Stop(__func__); }
- (void)setLongDesc:(NSString *)value { Stop(__func__); }
- (NSString *)marginHeight { Stop(__func__); }
- (void)setMarginHeight:(NSString *)value { Stop(__func__); }
- (NSString *)marginWidth { Stop(__func__); }
- (void)setMarginWidth:(NSString *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (BOOL)noResize { Stop(__func__); }
- (void)setNoResize:(BOOL)value { Stop(__func__); }
- (NSString *)scrolling { Stop(__func__); }
- (void)setScrolling:(NSString *)value { Stop(__func__); }
- (NSString *)src { Stop(__func__); }
- (void)setSrc:(NSString *)value { Stop(__func__); }
- (DOMDocument *)contentDocument { Stop(__func__); }
- (DOMAbstractView *)contentWindow { Stop(__func__); }
- (NSString *)location { Stop(__func__); }
- (void)setLocation:(NSString *)value { Stop(__func__); }
- (int)width { Stop(__func__); }
- (int)height { Stop(__func__); }
- (WebFrame *)contentFrame { Stop(__func__); }
@end

@implementation DOMHTMLFrameSetElement
- (NSString *)cols { Stop(__func__); }
- (void)setCols:(NSString *)value { Stop(__func__); }
- (NSString *)rows { Stop(__func__); }
- (void)setRows:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLHRElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (BOOL)noShade { Stop(__func__); }
- (void)setNoShade:(BOOL)value { Stop(__func__); }
- (NSString *)size { Stop(__func__); }
- (void)setSize:(NSString *)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLHeadElement
- (NSString *)profile { Stop(__func__); }
- (void)setProfile:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLHeadingElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLHtmlElement
- (NSString *)version { Stop(__func__); }
- (void)setVersion:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLIFrameElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)frameBorder { Stop(__func__); }
- (void)setFrameBorder:(NSString *)value { Stop(__func__); }
- (NSString *)height { Stop(__func__); }
- (void)setHeight:(NSString *)value { Stop(__func__); }
- (NSString *)longDesc { Stop(__func__); }
- (void)setLongDesc:(NSString *)value { Stop(__func__); }
- (NSString *)marginHeight { Stop(__func__); }
- (void)setMarginHeight:(NSString *)value { Stop(__func__); }
- (NSString *)marginWidth { Stop(__func__); }
- (void)setMarginWidth:(NSString *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)scrolling { Stop(__func__); }
- (void)setScrolling:(NSString *)value { Stop(__func__); }
- (NSString *)src { Stop(__func__); }
- (void)setSrc:(NSString *)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
- (DOMDocument *)contentDocument { Stop(__func__); }
- (DOMAbstractView *)contentWindow { Stop(__func__); }
- (WebFrame *)contentFrame { Stop(__func__); }
@end

@implementation DOMHTMLImageElement
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)alt { Stop(__func__); }
- (void)setAlt:(NSString *)value { Stop(__func__); }
- (NSString *)border { Stop(__func__); }
- (void)setBorder:(NSString *)value { Stop(__func__); }
- (int)height { Stop(__func__); }
- (void)setHeight:(int)value { Stop(__func__); }
- (int)hspace { Stop(__func__); }
- (void)setHspace:(int)value { Stop(__func__); }
- (BOOL)isMap { Stop(__func__); }
- (void)setIsMap:(BOOL)value { Stop(__func__); }
- (NSString *)longDesc { Stop(__func__); }
- (void)setLongDesc:(NSString *)value { Stop(__func__); }
- (NSString *)src { Stop(__func__); }
- (void)setSrc:(NSString *)value { Stop(__func__); }
- (NSString *)useMap { Stop(__func__); }
- (void)setUseMap:(NSString *)value { Stop(__func__); }
- (int)vspace { Stop(__func__); }
- (void)setVspace:(int)value { Stop(__func__); }
- (int)width { Stop(__func__); }
- (void)setWidth:(int)value { Stop(__func__); }
- (BOOL)complete { Stop(__func__); }
- (NSString *)lowsrc { Stop(__func__); }
- (void)setLowsrc:(NSString *)value { Stop(__func__); }
- (int)naturalHeight { Stop(__func__); }
- (int)naturalWidth { Stop(__func__); }
- (int)x { Stop(__func__); }
- (int)y { Stop(__func__); }
- (NSString *)altDisplayString { Stop(__func__); }
- (NSURL *)absoluteImageURL { Stop(__func__); }
@end

@implementation DOMHTMLInputElement
- (NSString *)accept { Stop(__func__); }
- (void)setAccept:(NSString *)value { Stop(__func__); }
- (NSString *)alt { Stop(__func__); }
- (void)setAlt:(NSString *)value { Stop(__func__); }
- (BOOL)autofocus { Stop(__func__); }
- (void)setAutofocus:(BOOL)value { Stop(__func__); }
- (BOOL)defaultChecked { Stop(__func__); }
- (void)setDefaultChecked:(BOOL)value { Stop(__func__); }
- (BOOL)checked { Stop(__func__); }
- (void)setChecked:(BOOL)value { Stop(__func__); }
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (DOMFileList *)files { Stop(__func__); }
- (void)setFiles:(DOMFileList *)value { Stop(__func__); }
- (BOOL)indeterminate { Stop(__func__); }
- (void)setIndeterminate:(BOOL)value { Stop(__func__); }
- (int)maxLength { Stop(__func__); }
- (void)setMaxLength:(int)value { Stop(__func__); }
- (BOOL)multiple { Stop(__func__); }
- (void)setMultiple:(BOOL)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (BOOL)readOnly { Stop(__func__); }
- (void)setReadOnly:(BOOL)value { Stop(__func__); }
- (NSString *)size { Stop(__func__); }
- (void)setSize:(NSString *)value { Stop(__func__); }
- (NSString *)src { Stop(__func__); }
- (void)setSrc:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (NSString *)defaultValue { Stop(__func__); }
- (void)setDefaultValue:(NSString *)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (BOOL)willValidate { Stop(__func__); }
- (int)selectionStart { Stop(__func__); }
- (void)setSelectionStart:(int)value { Stop(__func__); }
- (int)selectionEnd { Stop(__func__); }
- (void)setSelectionEnd:(int)value { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)useMap { Stop(__func__); }
- (void)setUseMap:(NSString *)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
- (NSString *)altDisplayString { Stop(__func__); }
- (NSURL *)absoluteImageURL { Stop(__func__); }
- (void)select { Stop(__func__); }
- (void)setSelectionRange:(int)start end:(int)end { Stop(__func__); }
- (void)click { Stop(__func__); }
@end

@implementation DOMHTMLLIElement
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (int)value { Stop(__func__); }
- (void)setValue:(int)value { Stop(__func__); }
@end

@implementation DOMHTMLLabelElement
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (NSString *)htmlFor { Stop(__func__); }
- (void)setHtmlFor:(NSString *)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLLegendElement
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLLinkElement
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (NSString *)charset { Stop(__func__); }
- (void)setCharset:(NSString *)value { Stop(__func__); }
- (NSString *)href { Stop(__func__); }
- (void)setHref:(NSString *)value { Stop(__func__); }
- (NSString *)hreflang { Stop(__func__); }
- (void)setHreflang:(NSString *)value { Stop(__func__); }
- (NSString *)media { Stop(__func__); }
- (void)setMedia:(NSString *)value { Stop(__func__); }
- (NSString *)rel { Stop(__func__); }
- (void)setRel:(NSString *)value { Stop(__func__); }
- (NSString *)rev { Stop(__func__); }
- (void)setRev:(NSString *)value { Stop(__func__); }
- (NSString *)target { Stop(__func__); }
- (void)setTarget:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (DOMStyleSheet *)sheet { Stop(__func__); }
- (NSURL *)absoluteLinkURL { Stop(__func__); }
@end

@implementation DOMHTMLMapElement
- (DOMHTMLCollection *)areas { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLMarqueeElement
- (void)start { Stop(__func__); }
- (void)stop { Stop(__func__); }
@end

@implementation DOMHTMLMenuElement
- (BOOL)compact { Stop(__func__); }
- (void)setCompact:(BOOL)value { Stop(__func__); }
@end

@implementation DOMHTMLMetaElement
- (NSString *)content { Stop(__func__); }
- (void)setContent:(NSString *)value { Stop(__func__); }
- (NSString *)httpEquiv { Stop(__func__); }
- (void)setHttpEquiv:(NSString *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)scheme { Stop(__func__); }
- (void)setScheme:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLModElement
- (NSString *)cite { Stop(__func__); }
- (void)setCite:(NSString *)value { Stop(__func__); }
- (NSString *)dateTime { Stop(__func__); }
- (void)setDateTime:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLOListElement
- (BOOL)compact { Stop(__func__); }
- (void)setCompact:(BOOL)value { Stop(__func__); }
- (int)start { Stop(__func__); }
- (void)setStart:(int)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLObjectElement
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (NSString *)code { Stop(__func__); }
- (void)setCode:(NSString *)value { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)archive { Stop(__func__); }
- (void)setArchive:(NSString *)value { Stop(__func__); }
- (NSString *)border { Stop(__func__); }
- (void)setBorder:(NSString *)value { Stop(__func__); }
- (NSString *)codeBase { Stop(__func__); }
- (void)setCodeBase:(NSString *)value { Stop(__func__); }
- (NSString *)codeType { Stop(__func__); }
- (void)setCodeType:(NSString *)value { Stop(__func__); }
- (NSString *)data { Stop(__func__); }
- (void)setData:(NSString *)value { Stop(__func__); }
- (BOOL)declare { Stop(__func__); }
- (void)setDeclare:(BOOL)value { Stop(__func__); }
- (NSString *)height { Stop(__func__); }
- (void)setHeight:(NSString *)value { Stop(__func__); }
- (int)hspace { Stop(__func__); }
- (void)setHspace:(int)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)standby { Stop(__func__); }
- (void)setStandby:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (NSString *)useMap { Stop(__func__); }
- (void)setUseMap:(NSString *)value { Stop(__func__); }
- (int)vspace { Stop(__func__); }
- (void)setVspace:(int)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
- (DOMDocument *)contentDocument { Stop(__func__); }
- (NSURL *)absoluteImageURL { Stop(__func__); }
- (WebFrame *)contentFrame { Stop(__func__); }
@end

@implementation DOMHTMLOptGroupElement
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLOptionElement
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (BOOL)defaultSelected { Stop(__func__); }
- (void)setDefaultSelected:(BOOL)value { Stop(__func__); }
- (BOOL)selected { Stop(__func__); }
- (void)setSelected:(BOOL)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (NSString *)text { Stop(__func__); }
- (int)index { Stop(__func__); }
@end

@implementation DOMHTMLOptionsCollection
- (int)selectedIndex { Stop(__func__); }
- (void)setSelectedIndex:(int)value { Stop(__func__); }
- (unsigned int)length { Stop(__func__); }
- (void)setLength:(unsigned int)value { Stop(__func__); }
- (DOMNode *)namedItem:(NSString *)name { Stop(__func__); }
- (void)add:(DOMHTMLOptionElement *)option index:(unsigned int)index { Stop(__func__); }
- (void)remove:(unsigned int)index { Stop(__func__); }
- (DOMNode *)item:(unsigned int)index { Stop(__func__); }
@end

@implementation DOMHTMLParagraphElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLParamElement
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (NSString *)valueType { Stop(__func__); }
- (void)setValueType:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLPreElement
- (int)width { Stop(__func__); }
- (void)setWidth:(int)value { Stop(__func__); }
- (BOOL)wrap { Stop(__func__); }
- (void)setWrap:(BOOL)value { Stop(__func__); }
@end

@implementation DOMHTMLQuoteElement
- (NSString *)cite { Stop(__func__); }
- (void)setCite:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLScriptElement
- (NSString *)text { Stop(__func__); }
- (void)setText:(NSString *)value { Stop(__func__); }
- (NSString *)htmlFor { Stop(__func__); }
- (void)setHtmlFor:(NSString *)value { Stop(__func__); }
- (NSString *)event { Stop(__func__); }
- (void)setEvent:(NSString *)value { Stop(__func__); }
- (NSString *)charset { Stop(__func__); }
- (void)setCharset:(NSString *)value { Stop(__func__); }
- (BOOL)defer { Stop(__func__); }
- (void)setDefer:(BOOL)value { Stop(__func__); }
- (NSString *)src { Stop(__func__); }
- (void)setSrc:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLSelectElement
- (BOOL)autofocus { Stop(__func__); }
- (void)setAutofocus:(BOOL)value { Stop(__func__); }
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (BOOL)multiple { Stop(__func__); }
- (void)setMultiple:(BOOL)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (int)size { Stop(__func__); }
- (void)setSize:(int)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (DOMHTMLOptionsCollection *)options { Stop(__func__); }
- (int)length { Stop(__func__); }
- (int)selectedIndex { Stop(__func__); }
- (void)setSelectedIndex:(int)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (BOOL)willValidate { Stop(__func__); }
- (DOMNode *)item:(unsigned int)index { Stop(__func__); }
- (DOMNode *)namedItem:(NSString *)name { Stop(__func__); }
- (void)add:(DOMHTMLElement *)element before:(DOMHTMLElement *)before { Stop(__func__); }
- (void)remove:(int)index { Stop(__func__); }
- (void)add:(DOMHTMLElement *)element :(DOMHTMLElement *)before { Stop(__func__); }
@end

@implementation DOMHTMLStyleElement
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (NSString *)media { Stop(__func__); }
- (void)setMedia:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (DOMStyleSheet *)sheet { Stop(__func__); }
@end

@implementation DOMHTMLTableCaptionElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLTableCellElement
- (int)cellIndex { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)axis { Stop(__func__); }
- (void)setAxis:(NSString *)value { Stop(__func__); }
- (NSString *)bgColor { Stop(__func__); }
- (void)setBgColor:(NSString *)value { Stop(__func__); }
- (NSString *)ch { Stop(__func__); }
- (void)setCh:(NSString *)value { Stop(__func__); }
- (NSString *)chOff { Stop(__func__); }
- (void)setChOff:(NSString *)value { Stop(__func__); }
- (int)colSpan { Stop(__func__); }
- (void)setColSpan:(int)value { Stop(__func__); }
- (int)rowSpan { Stop(__func__); }
- (void)setRowSpan:(int)value { Stop(__func__); }
- (NSString *)headers { Stop(__func__); }
- (void)setHeaders:(NSString *)value { Stop(__func__); }
- (NSString *)height { Stop(__func__); }
- (void)setHeight:(NSString *)value { Stop(__func__); }
- (BOOL)noWrap { Stop(__func__); }
- (void)setNoWrap:(BOOL)value { Stop(__func__); }
- (NSString *)vAlign { Stop(__func__); }
- (void)setVAlign:(NSString *)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
- (NSString *)abbr { Stop(__func__); }
- (void)setAbbr:(NSString *)value { Stop(__func__); }
- (NSString *)scope { Stop(__func__); }
- (void)setScope:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLTableColElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)ch { Stop(__func__); }
- (void)setCh:(NSString *)value { Stop(__func__); }
- (NSString *)chOff { Stop(__func__); }
- (void)setChOff:(NSString *)value { Stop(__func__); }
- (int)span { Stop(__func__); }
- (void)setSpan:(int)value { Stop(__func__); }
- (NSString *)vAlign { Stop(__func__); }
- (void)setVAlign:(NSString *)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLTableElement
- (DOMHTMLTableCaptionElement *)caption { Stop(__func__); }
- (void)setCaption:(DOMHTMLTableCaptionElement *)value { Stop(__func__); }
- (DOMHTMLTableSectionElement *)tHead { Stop(__func__); }
- (void)setTHead:(DOMHTMLTableSectionElement *)value { Stop(__func__); }
- (DOMHTMLTableSectionElement *)tFoot { Stop(__func__); }
- (void)setTFoot:(DOMHTMLTableSectionElement *)value { Stop(__func__); }
- (DOMHTMLCollection *)rows { Stop(__func__); }
- (DOMHTMLCollection *)tBodies { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)bgColor { Stop(__func__); }
- (void)setBgColor:(NSString *)value { Stop(__func__); }
- (NSString *)border { Stop(__func__); }
- (void)setBorder:(NSString *)value { Stop(__func__); }
- (NSString *)cellPadding { Stop(__func__); }
- (void)setCellPadding:(NSString *)value { Stop(__func__); }
- (NSString *)cellSpacing { Stop(__func__); }
- (void)setCellSpacing:(NSString *)value { Stop(__func__); }
- (NSString *)frameBorders { Stop(__func__); }
- (void)setFrameBorders:(NSString *)value { Stop(__func__); }
- (NSString *)rules { Stop(__func__); }
- (void)setRules:(NSString *)value { Stop(__func__); }
- (NSString *)summary { Stop(__func__); }
- (void)setSummary:(NSString *)value { Stop(__func__); }
- (NSString *)width { Stop(__func__); }
- (void)setWidth:(NSString *)value { Stop(__func__); }
- (DOMHTMLElement *)createTHead { Stop(__func__); }
- (void)deleteTHead { Stop(__func__); }
- (DOMHTMLElement *)createTFoot { Stop(__func__); }
- (void)deleteTFoot { Stop(__func__); }
- (DOMHTMLElement *)createCaption { Stop(__func__); }
- (void)deleteCaption { Stop(__func__); }
- (DOMHTMLElement *)insertRow:(int)index { Stop(__func__); }
- (void)deleteRow:(int)index { Stop(__func__); }
@end

@implementation DOMHTMLTableRowElement
- (int)rowIndex { Stop(__func__); }
- (int)sectionRowIndex { Stop(__func__); }
- (DOMHTMLCollection *)cells { Stop(__func__); }
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)bgColor { Stop(__func__); }
- (void)setBgColor:(NSString *)value { Stop(__func__); }
- (NSString *)ch { Stop(__func__); }
- (void)setCh:(NSString *)value { Stop(__func__); }
- (NSString *)chOff { Stop(__func__); }
- (void)setChOff:(NSString *)value { Stop(__func__); }
- (NSString *)vAlign { Stop(__func__); }
- (void)setVAlign:(NSString *)value { Stop(__func__); }
- (DOMHTMLElement *)insertCell:(int)index { Stop(__func__); }
- (void)deleteCell:(int)index { Stop(__func__); }
@end

@implementation DOMHTMLTableSectionElement
- (NSString *)align { Stop(__func__); }
- (void)setAlign:(NSString *)value { Stop(__func__); }
- (NSString *)ch { Stop(__func__); }
- (void)setCh:(NSString *)value { Stop(__func__); }
- (NSString *)chOff { Stop(__func__); }
- (void)setChOff:(NSString *)value { Stop(__func__); }
- (NSString *)vAlign { Stop(__func__); }
- (void)setVAlign:(NSString *)value { Stop(__func__); }
- (DOMHTMLCollection *)rows { Stop(__func__); }
- (DOMHTMLElement *)insertRow:(int)index { Stop(__func__); }
- (void)deleteRow:(int)index { Stop(__func__); }
@end

@implementation DOMHTMLTextAreaElement
- (BOOL)autofocus { Stop(__func__); }
- (void)setAutofocus:(BOOL)value { Stop(__func__); }
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (DOMHTMLFormElement *)form { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (BOOL)readOnly { Stop(__func__); }
- (void)setReadOnly:(BOOL)value { Stop(__func__); }
- (int)rows { Stop(__func__); }
- (void)setRows:(int)value { Stop(__func__); }
- (int)cols { Stop(__func__); }
- (void)setCols:(int)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (NSString *)defaultValue { Stop(__func__); }
- (void)setDefaultValue:(NSString *)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
- (BOOL)willValidate { Stop(__func__); }
- (int)selectionStart { Stop(__func__); }
- (void)setSelectionStart:(int)value { Stop(__func__); }
- (int)selectionEnd { Stop(__func__); }
- (void)setSelectionEnd:(int)value { Stop(__func__); }
- (NSString *)accessKey { Stop(__func__); }
- (void)setAccessKey:(NSString *)value { Stop(__func__); }
- (void)select { Stop(__func__); }
- (void)setSelectionRange:(int)start end:(int)end { Stop(__func__); }
@end

@implementation DOMHTMLTitleElement
- (NSString *)text { Stop(__func__); }
- (void)setText:(NSString *)value { Stop(__func__); }
@end

@implementation DOMHTMLUListElement
- (BOOL)compact { Stop(__func__); }
- (void)setCompact:(BOOL)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
@end

@implementation DOMImplementation
- (BOOL)hasFeature:(NSString *)feature version:(NSString *)version { Stop(__func__); }
- (DOMDocumentType *)createDocumentType:(NSString *)qualifiedName publicId:(NSString *)publicId systemId:(NSString *)systemId { Stop(__func__); }
- (DOMDocument *)createDocument:(NSString *)namespaceURI qualifiedName:(NSString *)qualifiedName doctype:(DOMDocumentType *)doctype { Stop(__func__); }
- (DOMCSSStyleSheet *)createCSSStyleSheet:(NSString *)title media:(NSString *)media { Stop(__func__); }
- (DOMHTMLDocument *)createHTMLDocument:(NSString *)title { Stop(__func__); }
- (BOOL)hasFeature:(NSString *)feature :(NSString *)version { Stop(__func__); }
- (DOMDocumentType *)createDocumentType:(NSString *)qualifiedName :(NSString *)publicId :(NSString *)systemId { Stop(__func__); }
- (DOMDocument *)createDocument:(NSString *)namespaceURI :(NSString *)qualifiedName :(DOMDocumentType *)doctype { Stop(__func__); }
- (DOMCSSStyleSheet *)createCSSStyleSheet:(NSString *)title :(NSString *)media { Stop(__func__); }
@end

@implementation DOMKeyboardEvent
- (NSString *)keyIdentifier { Stop(__func__); }
- (unsigned int)location { Stop(__func__); }
- (unsigned int)keyLocation { Stop(__func__); }
- (BOOL)ctrlKey { Stop(__func__); }
- (BOOL)shiftKey { Stop(__func__); }
- (BOOL)altKey { Stop(__func__); }
- (BOOL)metaKey { Stop(__func__); }
- (BOOL)altGraphKey { Stop(__func__); }
- (int)keyCode { Stop(__func__); }
- (int)charCode { Stop(__func__); }
- (BOOL)getModifierState:(NSString *)keyIdentifierArg { Stop(__func__); }
- (void)initKeyboardEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view keyIdentifier:(NSString *)keyIdentifier location:(unsigned int)location ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey altGraphKey:(BOOL)altGraphKey { Stop(__func__); }
- (void)initKeyboardEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view keyIdentifier:(NSString *)keyIdentifier location:(unsigned int)location ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey { Stop(__func__); }
- (void)initKeyboardEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view keyIdentifier:(NSString *)keyIdentifier keyLocation:(unsigned int)keyLocation ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey altGraphKey:(BOOL)altGraphKey { Stop(__func__); }
- (void)initKeyboardEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view keyIdentifier:(NSString *)keyIdentifier keyLocation:(unsigned int)keyLocation ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey { Stop(__func__); }
@end

@implementation DOMMediaList
- (NSString *)mediaText { Stop(__func__); }
- (void)setMediaText:(NSString *)value { Stop(__func__); }
- (unsigned int)length { Stop(__func__); }
- (NSString *)item:(unsigned int)index { Stop(__func__); }
- (void)deleteMedium:(NSString *)oldMedium { Stop(__func__); }
- (void)appendMedium:(NSString *)newMedium { Stop(__func__); }
@end

@implementation DOMMouseEvent
- (int)screenX { Stop(__func__); }
- (int)screenY { Stop(__func__); }
- (int)clientX { Stop(__func__); }
- (int)clientY { Stop(__func__); }
- (BOOL)ctrlKey { Stop(__func__); }
- (BOOL)shiftKey { Stop(__func__); }
- (BOOL)altKey { Stop(__func__); }
- (BOOL)metaKey { Stop(__func__); }
- (short)button { Stop(__func__); }
- (id<DOMEventTarget>)relatedTarget { Stop(__func__); }
- (int)offsetX { Stop(__func__); }
- (int)offsetY { Stop(__func__); }
- (int)x { Stop(__func__); }
- (int)y { Stop(__func__); }
- (DOMNode *)fromElement { Stop(__func__); }
- (DOMNode *)toElement { Stop(__func__); }
- (void)initMouseEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view detail:(int)detail screenX:(int)screenX screenY:(int)screenY clientX:(int)clientX clientY:(int)clientY ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey button:(unsigned short)button relatedTarget:(id<DOMEventTarget>)relatedTarget { Stop(__func__); }
- (void)initMouseEvent:(NSString *)type :(BOOL)canBubble :(BOOL)cancelable :(DOMAbstractView *)view :(int)detail :(int)screenX :(int)screenY :(int)clientX :(int)clientY :(BOOL)ctrlKey :(BOOL)altKey :(BOOL)shiftKey :(BOOL)metaKey :(unsigned short)button :(id<DOMEventTarget>)relatedTarget { Stop(__func__); }
@end

@implementation DOMMutationEvent
- (DOMNode *)relatedNode { Stop(__func__); }
- (NSString *)prevValue { Stop(__func__); }
- (NSString *)newValue { Stop(__func__); }
- (NSString *)attrName { Stop(__func__); }
- (unsigned short)attrChange { Stop(__func__); }
- (void)initMutationEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable relatedNode:(DOMNode *)relatedNode prevValue:(NSString *)prevValue newValue:(NSString *)newValue attrName:(NSString *)attrName attrChange:(unsigned short)attrChange { Stop(__func__); }
- (void)initMutationEvent:(NSString *)type :(BOOL)canBubble :(BOOL)cancelable :(DOMNode *)relatedNode :(NSString *)prevValue :(NSString *)newValue :(NSString *)attrName :(unsigned short)attrChange { Stop(__func__); }
@end

@implementation DOMNamedNodeMap
- (unsigned int)length { Stop(__func__); }
- (DOMNode *)getNamedItem:(NSString *)name { Stop(__func__); }
- (DOMNode *)setNamedItem:(DOMNode *)node { Stop(__func__); }
- (DOMNode *)removeNamedItem:(NSString *)name { Stop(__func__); }
- (DOMNode *)item:(unsigned int)index { Stop(__func__); }
- (DOMNode *)getNamedItemNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (DOMNode *)setNamedItemNS:(DOMNode *)node { Stop(__func__); }
- (DOMNode *)removeNamedItemNS:(NSString *)namespaceURI localName:(NSString *)localName { Stop(__func__); }
- (DOMNode *)getNamedItemNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
- (DOMNode *)removeNamedItemNS:(NSString *)namespaceURI :(NSString *)localName { Stop(__func__); }
@end

@implementation DOMNode
- (NSString *)nodeName { Stop(__func__); }
- (NSString *)nodeValue { Stop(__func__); }
- (void)setNodeValue:(NSString *)value { Stop(__func__); }
- (unsigned short)nodeType { Stop(__func__); }
- (DOMNode *)parentNode { Stop(__func__); }
- (DOMNodeList *)childNodes { Stop(__func__); }
- (DOMNode *)firstChild { Stop(__func__); }
- (DOMNode *)lastChild { Stop(__func__); }
- (DOMNode *)previousSibling { Stop(__func__); }
- (DOMNode *)nextSibling { Stop(__func__); }
- (DOMDocument *)ownerDocument { Stop(__func__); }
- (NSString *)namespaceURI { Stop(__func__); }
- (NSString *)prefix { Stop(__func__); }
- (void)setPrefix:(NSString *)value { Stop(__func__); }
- (NSString *)localName { Stop(__func__); }
- (DOMNamedNodeMap *)attributes { Stop(__func__); }
- (NSString *)baseURI { Stop(__func__); }
- (NSString *)textContent { Stop(__func__); }
- (void)setTextContent:(NSString *)value { Stop(__func__); }
- (DOMElement *)parentElement { Stop(__func__); }
- (BOOL)isContentEditable { Stop(__func__); }
- (DOMNode *)insertBefore:(DOMNode *)newChild refChild:(DOMNode *)refChild { Stop(__func__); }
- (DOMNode *)replaceChild:(DOMNode *)newChild oldChild:(DOMNode *)oldChild { Stop(__func__); }
- (DOMNode *)removeChild:(DOMNode *)oldChild { Stop(__func__); }
- (DOMNode *)appendChild:(DOMNode *)newChild { Stop(__func__); }
- (BOOL)hasChildNodes { Stop(__func__); }
- (DOMNode *)cloneNode:(BOOL)deep { Stop(__func__); }
- (void)normalize { Stop(__func__); }
- (BOOL)isSupported:(NSString *)feature version:(NSString *)version { Stop(__func__); }
- (BOOL)hasAttributes { Stop(__func__); }
- (BOOL)isSameNode:(DOMNode *)other { Stop(__func__); }
- (BOOL)isEqualNode:(DOMNode *)other { Stop(__func__); }
- (NSString *)lookupPrefix:(NSString *)namespaceURI { Stop(__func__); }
- (NSString *)lookupNamespaceURI:(NSString *)prefix { Stop(__func__); }
- (BOOL)isDefaultNamespace:(NSString *)namespaceURI { Stop(__func__); }
- (unsigned short)compareDocumentPosition:(DOMNode *)other { Stop(__func__); }
- (BOOL)contains:(DOMNode *)other { Stop(__func__); }
- (NSRect)boundingBox { Stop(__func__); }
- (NSArray *)lineBoxRects { Stop(__func__); }
- (DOMNode *)insertBefore:(DOMNode *)newChild :(DOMNode *)refChild { Stop(__func__); }
- (DOMNode *)replaceChild:(DOMNode *)newChild :(DOMNode *)oldChild { Stop(__func__); }
- (BOOL)isSupported:(NSString *)feature :(NSString *)version { Stop(__func__); }
- (WebArchive *)webArchive { Stop(__func__); }
- (void)addEventListener:(NSString *)type listener:(id<DOMEventListener>)listener useCapture:(BOOL)useCapture { Stop(__func__); }
- (void)removeEventListener:(NSString *)type listener:(id<DOMEventListener>)listener useCapture:(BOOL)useCapture { Stop(__func__); }
- (BOOL)dispatchEvent:(DOMEvent *)event { Stop(__func__); }
- (void)addEventListener:(NSString *)type :(id<DOMEventListener>)listener :(BOOL)useCapture { Stop(__func__); }
- (void)removeEventListener:(NSString *)type :(id<DOMEventListener>)listener :(BOOL)useCapture { Stop(__func__); }
@end

@implementation DOMNodeIterator
- (DOMNode *)root { Stop(__func__); }
- (unsigned int)whatToShow { Stop(__func__); }
- (id<DOMNodeFilter>)filter { Stop(__func__); }
- (BOOL)expandEntityReferences { Stop(__func__); }
- (DOMNode *)referenceNode { Stop(__func__); }
- (BOOL)pointerBeforeReferenceNode { Stop(__func__); }
- (DOMNode *)nextNode { Stop(__func__); }
- (DOMNode *)previousNode { Stop(__func__); }
- (void)detach { Stop(__func__); }
@end

@implementation DOMNodeList
- (unsigned int)length { Stop(__func__); }
- (DOMNode *)item:(unsigned int)index { Stop(__func__); }
@end

@implementation DOMObject
- (DOMStyleSheet *)sheet { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation DOMOverflowEvent
- (unsigned short)orient { Stop(__func__); }
- (BOOL)horizontalOverflow { Stop(__func__); }
- (BOOL)verticalOverflow { Stop(__func__); }
- (void)initOverflowEvent:(unsigned short)orient horizontalOverflow:(BOOL)horizontalOverflow verticalOverflow:(BOOL)verticalOverflow { Stop(__func__); }
@end

@implementation DOMProcessingInstruction
- (NSString *)target { Stop(__func__); }
- (DOMStyleSheet *)sheet { Stop(__func__); }
@end

@implementation DOMProgressEvent
- (BOOL)lengthComputable { Stop(__func__); }
- (unsigned long long)loaded { Stop(__func__); }
- (unsigned long long)total { Stop(__func__); }
@end

@implementation DOMRGBColor
- (DOMCSSPrimitiveValue *)red { Stop(__func__); }
- (DOMCSSPrimitiveValue *)green { Stop(__func__); }
- (DOMCSSPrimitiveValue *)blue { Stop(__func__); }
- (DOMCSSPrimitiveValue *)alpha { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
@end

@implementation DOMRange
- (DOMNode *)startContainer { Stop(__func__); }
- (int)startOffset { Stop(__func__); }
- (DOMNode *)endContainer { Stop(__func__); }
- (int)endOffset { Stop(__func__); }
- (BOOL)collapsed { Stop(__func__); }
- (DOMNode *)commonAncestorContainer { Stop(__func__); }
- (NSString *)text { Stop(__func__); }
- (void)setStart:(DOMNode *)refNode offset:(int)offset { Stop(__func__); }
- (void)setEnd:(DOMNode *)refNode offset:(int)offset { Stop(__func__); }
- (void)setStartBefore:(DOMNode *)refNode { Stop(__func__); }
- (void)setStartAfter:(DOMNode *)refNode { Stop(__func__); }
- (void)setEndBefore:(DOMNode *)refNode { Stop(__func__); }
- (void)setEndAfter:(DOMNode *)refNode { Stop(__func__); }
- (void)collapse:(BOOL)toStart { Stop(__func__); }
- (void)selectNode:(DOMNode *)refNode { Stop(__func__); }
- (void)selectNodeContents:(DOMNode *)refNode { Stop(__func__); }
- (short)compareBoundaryPoints:(unsigned short)how sourceRange:(DOMRange *)sourceRange { Stop(__func__); }
- (void)deleteContents { Stop(__func__); }
- (DOMDocumentFragment *)extractContents { Stop(__func__); }
- (DOMDocumentFragment *)cloneContents { Stop(__func__); }
- (void)insertNode:(DOMNode *)newNode { Stop(__func__); }
- (void)surroundContents:(DOMNode *)newParent { Stop(__func__); }
- (DOMRange *)cloneRange { Stop(__func__); }
- (NSString *)toString { Stop(__func__); }
- (void)detach { Stop(__func__); }
- (DOMDocumentFragment *)createContextualFragment:(NSString *)html { Stop(__func__); }
- (short)compareNode:(DOMNode *)refNode { Stop(__func__); }
- (BOOL)intersectsNode:(DOMNode *)refNode { Stop(__func__); }
- (short)comparePoint:(DOMNode *)refNode offset:(int)offset { Stop(__func__); }
- (BOOL)isPointInRange:(DOMNode *)refNode offset:(int)offset { Stop(__func__); }
- (void)setStart:(DOMNode *)refNode :(int)offset { Stop(__func__); }
- (void)setEnd:(DOMNode *)refNode :(int)offset { Stop(__func__); }
- (short)compareBoundaryPoints:(unsigned short)how :(DOMRange *)sourceRange { Stop(__func__); }
- (WebArchive *)webArchive { Stop(__func__); }
- (NSString *)markupString { Stop(__func__); }
@end

@implementation DOMRect
- (DOMCSSPrimitiveValue *)top { Stop(__func__); }
- (DOMCSSPrimitiveValue *)right { Stop(__func__); }
- (DOMCSSPrimitiveValue *)bottom { Stop(__func__); }
- (DOMCSSPrimitiveValue *)left { Stop(__func__); }
@end

@implementation DOMStyleSheet
- (NSString *)type { Stop(__func__); }
- (BOOL)disabled { Stop(__func__); }
- (void)setDisabled:(BOOL)value { Stop(__func__); }
- (DOMNode *)ownerNode { Stop(__func__); }
- (DOMStyleSheet *)parentStyleSheet { Stop(__func__); }
- (NSString *)href { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (DOMMediaList *)media { Stop(__func__); }
@end

@implementation DOMStyleSheetList
- (unsigned int)length { Stop(__func__); }
- (DOMStyleSheet *)item:(unsigned int)index { Stop(__func__); }
@end

@implementation DOMText
- (NSString *)wholeText { Stop(__func__); }
- (DOMText *)splitText:(unsigned int)offset { Stop(__func__); }
- (DOMText *)replaceWholeText:(NSString *)content { Stop(__func__); }
@end

@implementation DOMTreeWalker
- (DOMNode *)root { Stop(__func__); }
- (unsigned int)whatToShow { Stop(__func__); }
- (id<DOMNodeFilter>)filter { Stop(__func__); }
- (BOOL)expandEntityReferences { Stop(__func__); }
- (DOMNode *)currentNode { Stop(__func__); }
- (void)setCurrentNode:(DOMNode *)value { Stop(__func__); }
- (DOMNode *)parentNode { Stop(__func__); }
- (DOMNode *)firstChild { Stop(__func__); }
- (DOMNode *)lastChild { Stop(__func__); }
- (DOMNode *)previousSibling { Stop(__func__); }
- (DOMNode *)nextSibling { Stop(__func__); }
- (DOMNode *)previousNode { Stop(__func__); }
- (DOMNode *)nextNode { Stop(__func__); }
@end

@implementation DOMUIEvent
- (DOMAbstractView *)view { Stop(__func__); }
- (int)detail { Stop(__func__); }
- (int)keyCode { Stop(__func__); }
- (int)charCode { Stop(__func__); }
- (int)layerX { Stop(__func__); }
- (int)layerY { Stop(__func__); }
- (int)pageX { Stop(__func__); }
- (int)pageY { Stop(__func__); }
- (int)which { Stop(__func__); }
- (void)initUIEvent:(NSString *)type canBubble:(BOOL)canBubble cancelable:(BOOL)cancelable view:(DOMAbstractView *)view detail:(int)detail { Stop(__func__); }
- (void)initUIEvent:(NSString *)type :(BOOL)canBubble :(BOOL)cancelable :(DOMAbstractView *)view :(int)detail { Stop(__func__); }
@end

@implementation DOMWheelEvent
- (int)wheelDeltaX { Stop(__func__); }
- (int)wheelDeltaY { Stop(__func__); }
- (int)wheelDelta { Stop(__func__); }
- (BOOL)isHorizontal { Stop(__func__); }
- (void)initWheelEvent:(int)wheelDeltaX wheelDeltaY:(int)wheelDeltaY view:(DOMAbstractView *)view screenX:(int)screenX screenY:(int)screenY clientX:(int)clientX clientY:(int)clientY ctrlKey:(BOOL)ctrlKey altKey:(BOOL)altKey shiftKey:(BOOL)shiftKey metaKey:(BOOL)metaKey { Stop(__func__); }
@end

@implementation DOMXPathExpression
- (DOMXPathResult *)evaluate:(DOMNode *)contextNode type:(unsigned short)type inResult:(DOMXPathResult *)inResult { Stop(__func__); }
- (DOMXPathResult *)evaluate:(DOMNode *)contextNode :(unsigned short)type :(DOMXPathResult *)inResult { Stop(__func__); }
@end

@implementation DOMXPathResult
- (unsigned short)resultType { Stop(__func__); }
- (double)numberValue { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (BOOL)booleanValue { Stop(__func__); }
- (DOMNode *)singleNodeValue { Stop(__func__); }
- (BOOL)invalidIteratorState { Stop(__func__); }
- (unsigned int)snapshotLength { Stop(__func__); }
- (DOMNode *)iterateNext { Stop(__func__); }
- (DOMNode *)snapshotItem:(unsigned int)index { Stop(__func__); }
@end

@implementation WebDownload
@end
