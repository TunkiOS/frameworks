#import <CoreServices/CoreServices.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The kind of a reference to a file, which holds an alias record.
QTKIT_EXTERN NSString * const QTDataReferenceTypeFile;
/// The kind of a reference to memory in a handle.
QTKIT_EXTERN NSString * const QTDataReferenceTypeHandle;
/// The kind of a reference to memory at an address.
QTKIT_EXTERN NSString * const QTDataReferenceTypePointer;
/// The kind of a reference to a resource.
QTKIT_EXTERN NSString * const QTDataReferenceTypeResource;
/// The kind of a reference to a URL.
QTKIT_EXTERN NSString * const QTDataReferenceTypeURL;

/// Where a movie's data is: a file, a URL or memory.
@interface QTDataReference : NSObject <NSSecureCoding>
/// A reference of a kind, from a copy of what a handle holds.
+ (nullable id)dataReferenceWithDataRef:(Handle _Nullable)dataRef type:(NSString *)type;
/// A reference of a kind, from what that kind stores.
+ (nullable id)dataReferenceWithDataRefData:(NSData *)dataRefData type:(NSString *)type;
/// A reference to the file at a full path.
+ (nullable id)dataReferenceWithReferenceToFile:(NSString *)fileName;
/// A reference to what a URL names.
+ (nullable id)dataReferenceWithReferenceToURL:(NSURL *)url;
/// A reference to bytes in memory.
+ (nullable id)dataReferenceWithReferenceToData:(NSData *)data;
/// A reference to bytes in memory, with the name and type a file of them would have.
+ (nullable id)dataReferenceWithReferenceToData:(NSData *)data name:(nullable NSString *)name MIMEType:(nullable NSString *)MIMEType;
/// A reference of a kind, from a copy of what a handle holds.
- (nullable instancetype)initWithDataRef:(Handle _Nullable)dataRef type:(NSString *)type;
/// A reference of a kind, from what that kind stores.
- (nullable instancetype)initWithDataRefData:(NSData *)dataRefData type:(NSString *)type;
/// A reference to the file at a full path.
- (nullable instancetype)initWithReferenceToFile:(NSString *)fileName;
/// A reference to what a URL names.
- (nullable instancetype)initWithReferenceToURL:(NSURL *)url;
/// A reference to bytes in memory.
- (nullable instancetype)initWithReferenceToData:(NSData *)data;
/// A reference to bytes in memory, with the name and type a file of them would have.
- (nullable instancetype)initWithReferenceToData:(NSData *)data name:(nullable NSString *)name MIMEType:(nullable NSString *)MIMEType;
/// The reference's data in a handle, which is valid until the reference changes or goes away.
- (Handle _Nullable)dataRef;
/// The reference's data: what its kind stores.
- (nullable NSData *)dataRefData;
/// The kind of reference, as one of the constants above.
- (nullable NSString *)dataRefType;
/// The path of the file referred to, or nil when it is not a file.
- (nullable NSString *)referenceFile;
/// The URL referred to. For a file, it is made from the path.
- (nullable NSURL *)referenceURL;
/// The bytes of a reference to memory, or nil for any other.
- (nullable NSData *)referenceData;
/// The file name a reference to memory was given.
- (nullable NSString *)name;
/// The MIME type a reference to memory was given.
- (nullable NSString *)MIMEType;
/// Replaces the reference's data with a copy of what a handle holds.
- (void)setDataRef:(Handle _Nullable)dataRef;
/// Changes the kind of reference.
- (void)setDataRefType:(NSString *)type;
@end

NS_ASSUME_NONNULL_END
