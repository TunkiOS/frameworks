#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A formula, or a part of one.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpression : NSObject
@end

/// A number.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionNumber : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
/// The text.
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

/// The name of a variable or function.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionIdentifier : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
/// The text.
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

/// An operator.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionOperator : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
/// The text.
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

/// Words in a formula.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionText : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
/// The text.
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

/// Parts between two signs, such as parentheses.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionFenced : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions openString:(nonnull NSString *)openString closeString:(nonnull NSString *)closeString;
/// The parts, in order.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
/// What stands before the parts.
@property (readonly, nonatomic) NSString * _Nonnull openString;
/// What stands after the parts.
@property (readonly, nonatomic) NSString * _Nonnull closeString;
@end

/// Parts side by side.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionRow : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
/// The parts, in order.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

/// A table, of rows.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionTable : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
/// The parts, in order.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

/// One row of a table, of cells.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionTableRow : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
/// The parts, in order.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

/// One cell of a table.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionTableCell : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
/// The parts, in order.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

/// A part with others below and above it.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionUnderOver : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithBaseExpression:(nonnull AXMathExpression *)baseExpression underExpression:(nonnull AXMathExpression *)underExpression overExpression:(nonnull AXMathExpression *)overExpression;
/// What the others stand around.
@property (readonly, nonatomic) AXMathExpression * _Nonnull baseExpression;
/// What stands below.
@property (readonly, nonatomic) AXMathExpression * _Nonnull underExpression;
/// What stands above.
@property (readonly, nonatomic) AXMathExpression * _Nonnull overExpression;
@end

/// A part with others low and high beside it.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionSubSuperscript : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithBaseExpression:(nonnull NSArray<AXMathExpression *> *)baseExpression subscriptExpressions:(nonnull NSArray<AXMathExpression *> *)subscriptExpressions superscriptExpressions:(nonnull NSArray<AXMathExpression *> *)superscriptExpressions;
/// What the others stand around.
@property (readonly, nonatomic) AXMathExpression * _Nonnull baseExpression;
/// What stands low.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull subscriptExpressions;
/// What stands high.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull superscriptExpressions;
@end

/// One part over another.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionFraction : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithNumeratorExpression:(nonnull AXMathExpression *)numeratorExpression denimonatorExpression:(nonnull AXMathExpression *)denimonatorExpression;
/// What is above the line.
@property (readonly, nonatomic) AXMathExpression * _Nonnull numeratorExpression;
/// What is below the line.
@property (readonly, nonatomic) AXMathExpression * _Nonnull denimonatorExpression;
@end

/// A part with others low and high on both sides.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionMultiscript : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithBaseExpression:(nonnull AXMathExpression *)baseExpression prescriptExpressions:(nonnull NSArray<AXMathExpressionSubSuperscript *> *)prescriptExpressions postscriptExpressions:(nonnull NSArray<AXMathExpressionSubSuperscript *> *)postscriptExpressions;
/// What the others stand around.
@property (readonly, nonatomic) AXMathExpression * _Nonnull baseExpression;
/// What stands before the base.
@property (readonly, nonatomic) NSArray<AXMathExpressionSubSuperscript *> * _Nonnull prescriptExpressions;
/// What stands after the base.
@property (readonly, nonatomic) NSArray<AXMathExpressionSubSuperscript *> * _Nonnull postscriptExpressions;
@end

/// A root.
API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionRoot : AXMathExpression
/// An expression of the given parts.
- (nonnull instancetype)initWithRadicandExpressions:(nonnull NSArray<AXMathExpression *> *)radicandExpressions rootIndexExpression:(nonnull AXMathExpression *)rootIndexExpression;
/// What the root is of.
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull radicandExpressions;
/// Which root it is.
@property (readonly, nonatomic) AXMathExpression * _Nonnull rootIndexExpression;
@end

/// An element that shows a formula.
@protocol AXMathExpressionProvider <NSObject>
/// The formula.
- (nullable AXMathExpression *)accessibilityMathExpression API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2));
@end

#ifdef __cplusplus
}
#endif
