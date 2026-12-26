/* Reading XML from its start to its end, with a delegate told of each part.
 * See NSXMLParser in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_XMLPARSER_H
#define _SYSROOT_NS_XMLPARSER_H

#include <Foundation/NSError.h>
#include <Foundation/NSObject.h>

@class NSData, NSDictionary<KeyType, ObjectType>, NSInputStream, NSSet<ObjectType>, NSString, NSURL;
@protocol NSXMLParserDelegate;

NS_ASSUME_NONNULL_BEGIN

/* Which entities outside the document are loaded. */
typedef NS_ENUM(NSUInteger, NSXMLParserExternalEntityResolvingPolicy) {
    NSXMLParserResolveExternalEntitiesNever NS_SWIFT_NAME(never) = 0,
    NSXMLParserResolveExternalEntitiesNoNetwork NS_SWIFT_NAME(noNetwork) = 1,
    NSXMLParserResolveExternalEntitiesSameOriginOnly NS_SWIFT_NAME(sameOriginOnly) = 2,
    NSXMLParserResolveExternalEntitiesAlways NS_SWIFT_NAME(always) = 3
} NS_SWIFT_NAME(XMLParser.ExternalEntityResolvingPolicy);

FOUNDATION_EXPORT NS_SWIFT_NAME(XMLParser)
@interface NSXMLParser : NSObject

- (instancetype)initWithData:(NSData *)data NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url;
- (instancetype)initWithStream:(NSInputStream *)stream;
@property (nullable, assign) id<NSXMLParserDelegate> delegate;

/* Returns when all is read, or at an error. */
- (BOOL)parse;
- (void)abortParsing;
@property (nullable, readonly, copy) NSError *parserError;

/* What the delegate is told of namespaces and entities. */
@property BOOL shouldProcessNamespaces;
@property BOOL shouldReportNamespacePrefixes;
@property BOOL shouldResolveExternalEntities;
@property NSXMLParserExternalEntityResolvingPolicy externalEntityResolvingPolicy;
@property (nullable, copy) NSSet<NSURL *> *allowedExternalEntityURLs;

@end

/* Where the parser is, for a message. */
@interface NSXMLParser (NSXMLParserLocatorAdditions)
@property (nullable, readonly, copy) NSString *publicID;
@property (nullable, readonly, copy) NSString *systemID;
@property (readonly) NSInteger lineNumber;
@property (readonly) NSInteger columnNumber;
@end

NS_SWIFT_NAME(XMLParserDelegate)
@protocol NSXMLParserDelegate <NSObject>
@optional

- (void)parserDidStartDocument:(NSXMLParser *)parser;
- (void)parserDidEndDocument:(NSXMLParser *)parser;
- (void)parser:(NSXMLParser *)parser parseErrorOccurred:(NSError *)error;
- (void)parser:(NSXMLParser *)parser validationErrorOccurred:(NSError *)error;

/* Elements, and the prefixes that hold inside them. */
- (void)parser:(NSXMLParser *)parser
    didStartElement:(NSString *)name
       namespaceURI:(nullable NSString *)uri
      qualifiedName:(nullable NSString *)qualified
         attributes:(NSDictionary<NSString *, NSString *> *)attributes;
- (void)parser:(NSXMLParser *)parser
    didEndElement:(NSString *)name
     namespaceURI:(nullable NSString *)uri
    qualifiedName:(nullable NSString *)qualified;
- (void)parser:(NSXMLParser *)parser didStartMappingPrefix:(NSString *)prefix toURI:(NSString *)uri;
- (void)parser:(NSXMLParser *)parser didEndMappingPrefix:(NSString *)prefix;

/* What is between the tags. Text may come in several pieces. */
- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)text;
- (void)parser:(NSXMLParser *)parser foundIgnorableWhitespace:(NSString *)space;
- (void)parser:(NSXMLParser *)parser foundCDATA:(NSData *)data;
- (void)parser:(NSXMLParser *)parser foundComment:(NSString *)comment;
- (void)parser:(NSXMLParser *)parser foundProcessingInstructionWithTarget:(NSString *)target data:(nullable NSString *)data;
- (nullable NSData *)parser:(NSXMLParser *)parser resolveExternalEntityName:(NSString *)name systemID:(nullable NSString *)systemID;

/* The declarations of a DTD. */
- (void)parser:(NSXMLParser *)parser foundElementDeclarationWithName:(NSString *)name model:(NSString *)model;
- (void)parser:(NSXMLParser *)parser
    foundAttributeDeclarationWithName:(NSString *)name
                           forElement:(NSString *)element
                                 type:(nullable NSString *)type
                         defaultValue:(nullable NSString *)value;
- (void)parser:(NSXMLParser *)parser foundInternalEntityDeclarationWithName:(NSString *)name value:(nullable NSString *)value;
- (void)parser:(NSXMLParser *)parser
    foundExternalEntityDeclarationWithName:(NSString *)name
                                  publicID:(nullable NSString *)publicID
                                  systemID:(nullable NSString *)systemID;
- (void)parser:(NSXMLParser *)parser
    foundUnparsedEntityDeclarationWithName:(NSString *)name
                                  publicID:(nullable NSString *)publicID
                                  systemID:(nullable NSString *)systemID
                              notationName:(nullable NSString *)notation;
- (void)parser:(NSXMLParser *)parser
    foundNotationDeclarationWithName:(NSString *)name
                            publicID:(nullable NSString *)publicID
                            systemID:(nullable NSString *)systemID;

@end

/* What can be wrong with a document. The numbers up to 94 are libxml2's. */
FOUNDATION_EXPORT const NSErrorDomain NSXMLParserErrorDomain __attribute__((__swift_name__("XMLParser.errorDomain")));
typedef NS_ENUM(NSInteger, NSXMLParserError) {
    /* The parser itself, and where the document begins and ends. */
    NSXMLParserInternalError = 1,
    NSXMLParserOutOfMemoryError = 2,
    NSXMLParserDocumentStartError = 3,
    NSXMLParserEmptyDocumentError = 4,
    NSXMLParserPrematureDocumentEndError = 5,
    /* References to characters and entities. */
    NSXMLParserInvalidHexCharacterRefError = 6,
    NSXMLParserInvalidDecimalCharacterRefError = 7,
    NSXMLParserInvalidCharacterRefError = 8,
    NSXMLParserInvalidCharacterError = 9,
    NSXMLParserCharacterRefAtEOFError = 10,
    NSXMLParserCharacterRefInPrologError = 11,
    NSXMLParserCharacterRefInEpilogError = 12,
    NSXMLParserCharacterRefInDTDError = 13,
    NSXMLParserEntityRefAtEOFError = 14,
    NSXMLParserEntityRefInPrologError = 15,
    NSXMLParserEntityRefInEpilogError = 16,
    NSXMLParserEntityRefInDTDError = 17,
    NSXMLParserParsedEntityRefAtEOFError = 18,
    NSXMLParserParsedEntityRefInPrologError = 19,
    NSXMLParserParsedEntityRefInEpilogError = 20,
    NSXMLParserParsedEntityRefInInternalSubsetError = 21,
    NSXMLParserEntityReferenceWithoutNameError = 22,
    NSXMLParserEntityReferenceMissingSemiError = 23,
    NSXMLParserParsedEntityRefNoNameError = 24,
    NSXMLParserParsedEntityRefMissingSemiError = 25,
    NSXMLParserUndeclaredEntityError = 26,
    /* Entities, encodings and strings. */
    NSXMLParserUnparsedEntityError = 28,
    NSXMLParserEntityIsExternalError = 29,
    NSXMLParserEntityIsParameterError = 30,
    NSXMLParserUnknownEncodingError = 31,
    NSXMLParserEncodingNotSupportedError = 32,
    NSXMLParserStringNotStartedError = 33,
    NSXMLParserStringNotClosedError = 34,
    NSXMLParserNamespaceDeclarationError = 35,
    NSXMLParserEntityNotStartedError = 36,
    NSXMLParserEntityNotFinishedError = 37,
    NSXMLParserLessThanSymbolInAttributeError = 38,
    /* Attributes and literals. */
    NSXMLParserAttributeNotStartedError = 39,
    NSXMLParserAttributeNotFinishedError = 40,
    NSXMLParserAttributeHasNoValueError = 41,
    NSXMLParserAttributeRedefinedError = 42,
    NSXMLParserLiteralNotStartedError = 43,
    NSXMLParserLiteralNotFinishedError = 44,
    /* Comments, instructions and declarations. */
    NSXMLParserCommentNotFinishedError = 45,
    NSXMLParserProcessingInstructionNotStartedError = 46,
    NSXMLParserProcessingInstructionNotFinishedError = 47,
    NSXMLParserNotationNotStartedError = 48,
    NSXMLParserNotationNotFinishedError = 49,
    NSXMLParserAttributeListNotStartedError = 50,
    NSXMLParserAttributeListNotFinishedError = 51,
    NSXMLParserMixedContentDeclNotStartedError = 52,
    NSXMLParserMixedContentDeclNotFinishedError = 53,
    NSXMLParserElementContentDeclNotStartedError = 54,
    NSXMLParserElementContentDeclNotFinishedError = 55,
    NSXMLParserXMLDeclNotStartedError = 56,
    NSXMLParserXMLDeclNotFinishedError = 57,
    NSXMLParserConditionalSectionNotStartedError = 58,
    NSXMLParserConditionalSectionNotFinishedError = 59,
    NSXMLParserExternalSubsetNotFinishedError = 60,
    NSXMLParserDOCTYPEDeclNotFinishedError = 61,
    /* Things out of place, and things missing. */
    NSXMLParserMisplacedCDATAEndStringError = 62,
    NSXMLParserCDATANotFinishedError = 63,
    NSXMLParserMisplacedXMLDeclarationError = 64,
    NSXMLParserSpaceRequiredError = 65,
    NSXMLParserSeparatorRequiredError = 66,
    NSXMLParserNMTOKENRequiredError = 67,
    NSXMLParserNAMERequiredError = 68,
    NSXMLParserPCDATARequiredError = 69,
    NSXMLParserURIRequiredError = 70,
    NSXMLParserPublicIdentifierRequiredError = 71,
    NSXMLParserLTRequiredError = 72,
    NSXMLParserGTRequiredError = 73,
    NSXMLParserLTSlashRequiredError = 74,
    NSXMLParserEqualExpectedError = 75,
    NSXMLParserTagNameMismatchError = 76,
    NSXMLParserUnfinishedTagError = 77,
    NSXMLParserStandaloneValueError = 78,
    NSXMLParserInvalidEncodingNameError = 79,
    /* The rest. */
    NSXMLParserCommentContainsDoubleHyphenError = 80,
    NSXMLParserInvalidEncodingError = 81,
    NSXMLParserExternalStandaloneEntityError = 82,
    NSXMLParserInvalidConditionalSectionError = 83,
    NSXMLParserEntityValueRequiredError = 84,
    NSXMLParserNotWellBalancedError = 85,
    NSXMLParserExtraContentError = 86,
    NSXMLParserInvalidCharacterInEntityError = 87,
    NSXMLParserParsedEntityRefInInternalError = 88,
    NSXMLParserEntityRefLoopError = 89,
    NSXMLParserEntityBoundaryError = 90,
    NSXMLParserInvalidURIError = 91,
    NSXMLParserURIFragmentError = 92,
    NSXMLParserNoDTDError = 94,
    /* The delegate stopped it. */
    NSXMLParserDelegateAbortedParseError = 512
} NS_SWIFT_NAME(XMLParser.ErrorCode);

NS_ASSUME_NONNULL_END

#endif
