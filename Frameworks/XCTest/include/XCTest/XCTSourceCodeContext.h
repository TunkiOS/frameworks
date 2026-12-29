#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A line of a source file.
__attribute__((objc_subclassing_restricted))
@interface XCTSourceCodeLocation : NSObject <NSSecureCoding>

/// Makes a location from a file's URL and a line number.
- (instancetype)initWithFileURL:(NSURL *)fileURL lineNumber:(NSInteger)lineNumber NS_DESIGNATED_INITIALIZER;
/// Makes a location from a file's path and a line number.
- (instancetype)initWithFilePath:(NSString *)filePath lineNumber:(NSInteger)lineNumber;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The source file.
@property (readonly) NSURL *fileURL;
/// The line in it.
@property (readonly) NSInteger lineNumber;

@end

/// What an address of a call stack stands for: a symbol of an image, and its place in the source if known.
__attribute__((objc_subclassing_restricted))
@interface XCTSourceCodeSymbolInfo : NSObject <NSSecureCoding>

/// Makes the description of a symbol.
- (instancetype)initWithImageName:(NSString *)imageName
                       symbolName:(NSString *)symbolName
                         location:(nullable XCTSourceCodeLocation *)location NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The image the symbol is in.
@property (readonly, copy) NSString *imageName;
/// The symbol's name.
@property (readonly, copy) NSString *symbolName;
/// Where the symbol is in the source, if known.
@property (readonly, nullable) XCTSourceCodeLocation *location;

@end

/// One frame of a call stack.
__attribute__((objc_subclassing_restricted))
@interface XCTSourceCodeFrame : NSObject <NSSecureCoding>

/// Makes a frame from an address and what is known of its symbol.
- (instancetype)initWithAddress:(uint64_t)address symbolInfo:(nullable XCTSourceCodeSymbolInfo *)symbolInfo NS_DESIGNATED_INITIALIZER;
/// Makes a frame from an address alone.
- (instancetype)initWithAddress:(uint64_t)address;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The frame's address.
@property (readonly) uint64_t address;
/// The symbol at the address, if it has been looked up.
@property (readonly, nullable) XCTSourceCodeSymbolInfo *symbolInfo;
/// Why the symbol could not be looked up, if it could not.
@property (readonly, nullable) NSError *symbolicationError;

/// Looks up the symbol at the address; returns nil and sets `outError` if it cannot.
- (nullable XCTSourceCodeSymbolInfo *)symbolInfoWithError:(NSError **)outError;

@end

/// Where in the code something happened: a call stack, and a line of source.
__attribute__((objc_subclassing_restricted))
@interface XCTSourceCodeContext : NSObject <NSSecureCoding>

/// Makes a context from frames and a location.
- (instancetype)initWithCallStack:(NSArray<XCTSourceCodeFrame *> *)callStack
                         location:(nullable XCTSourceCodeLocation *)location NS_DESIGNATED_INITIALIZER;
/// Makes a context from return addresses and a location.
- (instancetype)initWithCallStackAddresses:(NSArray<NSNumber *> *)callStackAddresses
                                  location:(nullable XCTSourceCodeLocation *)location;
/// Makes a context of the caller's stack and a location.
- (instancetype)initWithLocation:(nullable XCTSourceCodeLocation *)location;
/// Makes a context of the caller's stack, with no location.
- (instancetype)init;

/// The frames of the call stack.
@property (readonly, copy) NSArray<XCTSourceCodeFrame *> *callStack;
/// The line of source, if there is one.
@property (readonly, nullable) XCTSourceCodeLocation *location;

@end

NS_ASSUME_NONNULL_END
