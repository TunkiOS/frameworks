// Placeholder bodies for what XCTest's headers here declare; this repository has not written the framework.
// Written by hand, in the form Scripts/scaffold-framework.py gives the frameworks of the SDK.
#import <XCTest/XCTest.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "XCTest: %s is not implemented\n", name);
    abort();
}

// No placeholder initializer calls another, which the designated ones are declared to need.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

void XCTExpectFailure(NSString *failureReason) { Stop(__func__); }
void XCTExpectFailureWithOptions(NSString *failureReason, XCTExpectedFailureOptions *options) { Stop(__func__); }
void XCTExpectFailureInBlock(NSString *failureReason, NS_NOESCAPE void (^failingBlock)(void)) { Stop(__func__); }
void XCTExpectFailureWithOptionsInBlock(NSString *failureReason, XCTExpectedFailureOptions *options, NS_NOESCAPE void (^failingBlock)(void)) { Stop(__func__); }
void _XCTPreformattedFailureHandler(XCTestCase *test, BOOL expected, NSString *filePath, NSUInteger lineNumber, NSString *condition, NSString *message) { Stop(__func__); }

// Exported, and declared by no header: the test case running on the calling thread, which the Swift overlay asks for.
XCTestCase *_XCTCurrentTestCase(void);
XCTestCase *_XCTCurrentTestCase(void) { Stop(__func__); }

@implementation XCTest
- (NSUInteger)testCaseCount { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (Class)testRunClass { Stop(__func__); }
- (void)runTest { Stop(__func__); }
- (void)setUpWithCompletionHandler:(void (^)(NSError *error))completion { Stop(__func__); }
- (BOOL)setUpWithError:(NSError **)error { Stop(__func__); }
- (void)setUp { Stop(__func__); }
- (void)tearDown { Stop(__func__); }
- (BOOL)tearDownWithError:(NSError **)error { Stop(__func__); }
- (void)tearDownWithCompletionHandler:(void (^)(NSError *error))completion { Stop(__func__); }
@end

@implementation XCTAttachment
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithUniformTypeIdentifier:(NSString *)identifier name:(NSString *)name payload:(NSData *)payload userInfo:(NSDictionary *)userInfo { Stop(__func__); }
+ (instancetype)attachmentWithUniformTypeIdentifier:(NSString *)identifier name:(NSString *)name payload:(NSData *)payload userInfo:(NSDictionary *)userInfo { Stop(__func__); }
- (NSString *)uniformTypeIdentifier { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSDictionary *)userInfo { Stop(__func__); }
- (void)setUserInfo:(NSDictionary *)value { Stop(__func__); }
- (XCTAttachmentLifetime)lifetime { Stop(__func__); }
- (void)setLifetime:(XCTAttachmentLifetime)value { Stop(__func__); }
+ (instancetype)attachmentWithData:(NSData *)payload { Stop(__func__); }
+ (instancetype)attachmentWithData:(NSData *)payload uniformTypeIdentifier:(NSString *)identifier { Stop(__func__); }
+ (instancetype)attachmentWithString:(NSString *)string { Stop(__func__); }
+ (instancetype)attachmentWithArchivableObject:(id<NSSecureCoding>)object { Stop(__func__); }
+ (instancetype)attachmentWithArchivableObject:(id<NSSecureCoding>)object uniformTypeIdentifier:(NSString *)identifier { Stop(__func__); }
+ (instancetype)attachmentWithPlistObject:(id)object { Stop(__func__); }
+ (instancetype)attachmentWithContentsOfFileAtURL:(NSURL *)url { Stop(__func__); }
+ (instancetype)attachmentWithContentsOfFileAtURL:(NSURL *)url uniformTypeIdentifier:(NSString *)identifier { Stop(__func__); }
+ (instancetype)attachmentWithCompressedContentsOfDirectoryAtURL:(NSURL *)url { Stop(__func__); }
#if TARGET_OS_OSX
+ (instancetype)attachmentWithImage:(NSImage *)image { Stop(__func__); }
+ (instancetype)attachmentWithImage:(NSImage *)image quality:(XCTImageQuality)quality { Stop(__func__); }
#else
+ (instancetype)attachmentWithImage:(UIImage *)image { Stop(__func__); }
+ (instancetype)attachmentWithImage:(UIImage *)image quality:(XCTImageQuality)quality { Stop(__func__); }
#endif
@end

@implementation XCTSourceCodeLocation
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithFileURL:(NSURL *)fileURL lineNumber:(NSInteger)lineNumber { Stop(__func__); }
- (instancetype)initWithFilePath:(NSString *)filePath lineNumber:(NSInteger)lineNumber { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
- (NSInteger)lineNumber { Stop(__func__); }
@end

@implementation XCTSourceCodeSymbolInfo
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithImageName:(NSString *)imageName symbolName:(NSString *)symbolName location:(XCTSourceCodeLocation *)location { Stop(__func__); }
- (NSString *)imageName { Stop(__func__); }
- (NSString *)symbolName { Stop(__func__); }
- (XCTSourceCodeLocation *)location { Stop(__func__); }
@end

@implementation XCTSourceCodeFrame
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithAddress:(uint64_t)address symbolInfo:(XCTSourceCodeSymbolInfo *)symbolInfo { Stop(__func__); }
- (instancetype)initWithAddress:(uint64_t)address { Stop(__func__); }
- (uint64_t)address { Stop(__func__); }
- (XCTSourceCodeSymbolInfo *)symbolInfo { Stop(__func__); }
- (NSError *)symbolicationError { Stop(__func__); }
- (XCTSourceCodeSymbolInfo *)symbolInfoWithError:(NSError **)outError { Stop(__func__); }
@end

@implementation XCTSourceCodeContext
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCallStack:(NSArray<XCTSourceCodeFrame *> *)callStack location:(XCTSourceCodeLocation *)location { Stop(__func__); }
- (instancetype)initWithCallStackAddresses:(NSArray<NSNumber *> *)callStackAddresses location:(XCTSourceCodeLocation *)location { Stop(__func__); }
- (instancetype)initWithLocation:(XCTSourceCodeLocation *)location { Stop(__func__); }
- (instancetype)init { Stop(__func__); }
- (NSArray<XCTSourceCodeFrame *> *)callStack { Stop(__func__); }
- (XCTSourceCodeLocation *)location { Stop(__func__); }
@end

@implementation XCTIssue
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (id)copyWithZone:(NSZone *)zone { Stop(__func__); }
- (id)mutableCopyWithZone:(NSZone *)zone { Stop(__func__); }
- (instancetype)initWithType:(XCTIssueType)type compactDescription:(NSString *)compactDescription detailedDescription:(NSString *)detailedDescription sourceCodeContext:(XCTSourceCodeContext *)sourceCodeContext associatedError:(NSError *)associatedError attachments:(NSArray<XCTAttachment *> *)attachments { Stop(__func__); }
- (instancetype)initWithType:(XCTIssueType)type compactDescription:(NSString *)compactDescription detailedDescription:(NSString *)detailedDescription sourceCodeContext:(XCTSourceCodeContext *)sourceCodeContext associatedError:(NSError *)associatedError attachments:(NSArray<XCTAttachment *> *)attachments severity:(XCTIssueSeverity)severity { Stop(__func__); }
- (instancetype)initWithType:(XCTIssueType)type compactDescription:(NSString *)compactDescription severity:(XCTIssueSeverity)severity { Stop(__func__); }
- (instancetype)initWithType:(XCTIssueType)type compactDescription:(NSString *)compactDescription { Stop(__func__); }
- (XCTIssueType)type { Stop(__func__); }
- (NSString *)compactDescription { Stop(__func__); }
- (NSString *)detailedDescription { Stop(__func__); }
- (XCTSourceCodeContext *)sourceCodeContext { Stop(__func__); }
- (NSError *)associatedError { Stop(__func__); }
- (NSArray<XCTAttachment *> *)attachments { Stop(__func__); }
- (XCTIssueSeverity)severity { Stop(__func__); }
- (BOOL)isFailure { Stop(__func__); }
@end

@implementation XCTMutableIssue
@dynamic type, compactDescription, detailedDescription, sourceCodeContext, associatedError, attachments, severity;
- (void)setType:(XCTIssueType)value { Stop(__func__); }
- (void)setCompactDescription:(NSString *)value { Stop(__func__); }
- (void)setDetailedDescription:(NSString *)value { Stop(__func__); }
- (void)setSourceCodeContext:(XCTSourceCodeContext *)value { Stop(__func__); }
- (void)setAssociatedError:(NSError *)value { Stop(__func__); }
- (void)setAttachments:(NSArray<XCTAttachment *> *)value { Stop(__func__); }
- (void)setSeverity:(XCTIssueSeverity)value { Stop(__func__); }
- (void)addAttachment:(XCTAttachment *)attachment { Stop(__func__); }
@end

@implementation XCTExpectedFailureOptions
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (id)copyWithZone:(NSZone *)zone { Stop(__func__); }
- (BOOL (^)(XCTIssue *))issueMatcher { Stop(__func__); }
- (void)setIssueMatcher:(BOOL (^)(XCTIssue *))value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isStrict { Stop(__func__); }
- (void)setStrict:(BOOL)value { Stop(__func__); }
+ (XCTExpectedFailureOptions *)nonStrictOptions { Stop(__func__); }
@end

@implementation XCTExpectedFailure
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder *)coder { Stop(__func__); }
- (instancetype)initWithCoder:(NSCoder *)coder { Stop(__func__); }
- (NSString *)failureReason { Stop(__func__); }
- (XCTIssue *)issue { Stop(__func__); }
@end

@implementation XCTContext
+ (void)runActivityNamed:(NSString *)name block:(NS_NOESCAPE void (^)(id<XCTActivity> activity))block { Stop(__func__); }
@end

@implementation XCTestCase
+ (instancetype)testCaseWithInvocation:(NSInvocation *)invocation { Stop(__func__); }
- (instancetype)initWithInvocation:(NSInvocation *)invocation { Stop(__func__); }
+ (instancetype)testCaseWithSelector:(SEL)selector { Stop(__func__); }
- (instancetype)initWithSelector:(SEL)selector { Stop(__func__); }
- (NSInvocation *)invocation { Stop(__func__); }
- (void)setInvocation:(NSInvocation *)value { Stop(__func__); }
- (void)invokeTest { Stop(__func__); }
- (BOOL)continueAfterFailure { Stop(__func__); }
- (void)setContinueAfterFailure:(BOOL)value { Stop(__func__); }
- (void)recordIssue:(XCTIssue *)issue { Stop(__func__); }
+ (NSArray<NSInvocation *> *)testInvocations { Stop(__func__); }
- (void)addTeardownBlock:(void (^)(void))block { Stop(__func__); }
- (void)addAsyncTeardownBlock:(void (^)(void (^completion)(NSError *error)))block { Stop(__func__); }
- (NSTimeInterval)executionTimeAllowance { Stop(__func__); }
- (void)setExecutionTimeAllowance:(NSTimeInterval)value { Stop(__func__); }
+ (void)setUp { Stop(__func__); }
+ (void)tearDown { Stop(__func__); }
- (void)addAttachment:(XCTAttachment *)attachment { Stop(__func__); }
- (XCTestExpectation *)expectationWithDescription:(NSString *)description { Stop(__func__); }
- (void)waitForExpectationsWithTimeout:(NSTimeInterval)timeout handler:(XCWaitCompletionHandler)handler { Stop(__func__); }
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations { Stop(__func__); }
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds { Stop(__func__); }
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations enforceOrder:(BOOL)enforceOrderOfFulfillment { Stop(__func__); }
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds enforceOrder:(BOOL)enforceOrderOfFulfillment { Stop(__func__); }
@end

@implementation XCTestExpectation
- (instancetype)initWithDescription:(NSString *)expectationDescription { Stop(__func__); }
- (NSString *)expectationDescription { Stop(__func__); }
- (void)setExpectationDescription:(NSString *)value { Stop(__func__); }
- (BOOL)isInverted { Stop(__func__); }
- (void)setInverted:(BOOL)value { Stop(__func__); }
- (NSUInteger)expectedFulfillmentCount { Stop(__func__); }
- (void)setExpectedFulfillmentCount:(NSUInteger)value { Stop(__func__); }
- (BOOL)assertForOverFulfill { Stop(__func__); }
- (void)setAssertForOverFulfill:(BOOL)value { Stop(__func__); }
- (void)fulfill { Stop(__func__); }
@end

@implementation XCTWaiter
- (instancetype)initWithDelegate:(id<XCTWaiterDelegate>)delegate { Stop(__func__); }
- (id<XCTWaiterDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<XCTWaiterDelegate>)value { Stop(__func__); }
- (NSArray<XCTestExpectation *> *)fulfilledExpectations { Stop(__func__); }
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations { Stop(__func__); }
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds { Stop(__func__); }
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations enforceOrder:(BOOL)enforceOrderOfFulfillment { Stop(__func__); }
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds enforceOrder:(BOOL)enforceOrderOfFulfillment { Stop(__func__); }
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations { Stop(__func__); }
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds { Stop(__func__); }
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations enforceOrder:(BOOL)enforceOrderOfFulfillment { Stop(__func__); }
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds enforceOrder:(BOOL)enforceOrderOfFulfillment { Stop(__func__); }
@end
