#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class XCTAttachment;
@class XCTSourceCodeContext;

/// What kind of problem an issue is.
typedef NS_ENUM(NSInteger, XCTIssueType) {
    /// An assertion that did not hold.
    XCTIssueTypeAssertionFailure = 0,
    /// An error that a test threw.
    XCTIssueTypeThrownError = 1,
    /// An exception that nothing caught.
    XCTIssueTypeUncaughtException = 2,
    /// A measurement worse than its baseline.
    XCTIssueTypePerformanceRegression = 3,
    /// A problem of the testing system itself.
    XCTIssueTypeSystem = 4,
    /// A failure that was expected and did not happen.
    XCTIssueTypeUnmatchedExpectedFailure = 5,
};

/// How serious an issue is.
typedef NS_ENUM(NSInteger, XCTIssueSeverity) {
    /// Noted, without failing the test.
    XCTIssueSeverityWarning = 4,
    /// Fails the test.
    XCTIssueSeverityError = 8,
} NS_SWIFT_NAME(XCTIssue.Severity);

/// A problem found while a test ran. Swift sees this class as XCTIssueReference, and
/// the overlay's XCTIssue value in its place.
@interface XCTIssue : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/// Makes an issue of the severity that fails a test.
- (instancetype)initWithType:(XCTIssueType)type
          compactDescription:(NSString *)compactDescription
         detailedDescription:(nullable NSString *)detailedDescription
           sourceCodeContext:(XCTSourceCodeContext *)sourceCodeContext
             associatedError:(nullable NSError *)associatedError
                 attachments:(NSArray<XCTAttachment *> *)attachments NS_DESIGNATED_INITIALIZER;
/// Makes an issue of a given severity.
- (instancetype)initWithType:(XCTIssueType)type
          compactDescription:(NSString *)compactDescription
         detailedDescription:(nullable NSString *)detailedDescription
           sourceCodeContext:(XCTSourceCodeContext *)sourceCodeContext
             associatedError:(nullable NSError *)associatedError
                 attachments:(NSArray<XCTAttachment *> *)attachments
                    severity:(XCTIssueSeverity)severity NS_DESIGNATED_INITIALIZER;
/// Makes an issue from a kind, a summary and a severity.
- (instancetype)initWithType:(XCTIssueType)type
          compactDescription:(NSString *)compactDescription
                    severity:(XCTIssueSeverity)severity;
/// Makes an issue from a kind and a summary.
- (instancetype)initWithType:(XCTIssueType)type compactDescription:(NSString *)compactDescription;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The kind of problem.
@property (readonly) XCTIssueType type;
/// A summary in one line.
@property (readonly, copy) NSString *compactDescription;
/// A longer account, if there is one.
@property (readonly, copy, nullable) NSString *detailedDescription;
/// Where in the code the issue arose.
@property (readonly, strong) XCTSourceCodeContext *sourceCodeContext;
/// The error behind the issue, if any.
@property (readonly, strong, nullable) NSError *associatedError;
/// What is attached to the issue.
@property (readonly, copy) NSArray<XCTAttachment *> *attachments;
/// How serious the issue is.
@property (readonly) XCTIssueSeverity severity;
/// Whether the issue fails its test.
@property (readonly) BOOL isFailure;

@end

/// An issue whose fields can be changed.
@interface XCTMutableIssue : XCTIssue

@property (readwrite) XCTIssueType type;
@property (readwrite, copy) NSString *compactDescription;
@property (readwrite, copy, nullable) NSString *detailedDescription;
@property (readwrite, strong) XCTSourceCodeContext *sourceCodeContext;
@property (readwrite, strong, nullable) NSError *associatedError;
@property (readwrite, copy) NSArray<XCTAttachment *> *attachments;
@property (readwrite) XCTIssueSeverity severity;

/// Attaches one more thing to the issue.
- (void)addAttachment:(XCTAttachment *)attachment;

@end

NS_ASSUME_NONNULL_END
