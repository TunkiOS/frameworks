#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpression : NSObject
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionNumber : AXMathExpression
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionIdentifier : AXMathExpression
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionOperator : AXMathExpression
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionText : AXMathExpression
- (nonnull instancetype)initWithContent:(nonnull NSString *)content;
@property (readonly, nonatomic) NSString * _Nonnull content;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionFenced : AXMathExpression
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions openString:(nonnull NSString *)openString closeString:(nonnull NSString *)closeString;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@property (readonly, nonatomic) NSString * _Nonnull openString;
@property (readonly, nonatomic) NSString * _Nonnull closeString;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionRow : AXMathExpression
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionTable : AXMathExpression
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionTableRow : AXMathExpression
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionTableCell : AXMathExpression
- (nonnull instancetype)initWithExpressions:(nonnull NSArray<AXMathExpression *> *)expressions;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull expressions;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionUnderOver : AXMathExpression
- (nonnull instancetype)initWithBaseExpression:(nonnull AXMathExpression *)baseExpression underExpression:(nonnull AXMathExpression *)underExpression overExpression:(nonnull AXMathExpression *)overExpression;
@property (readonly, nonatomic) AXMathExpression * _Nonnull baseExpression;
@property (readonly, nonatomic) AXMathExpression * _Nonnull underExpression;
@property (readonly, nonatomic) AXMathExpression * _Nonnull overExpression;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionSubSuperscript : AXMathExpression
- (nonnull instancetype)initWithBaseExpression:(nonnull NSArray<AXMathExpression *> *)baseExpression subscriptExpressions:(nonnull NSArray<AXMathExpression *> *)subscriptExpressions superscriptExpressions:(nonnull NSArray<AXMathExpression *> *)superscriptExpressions;
@property (readonly, nonatomic) AXMathExpression * _Nonnull baseExpression;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull subscriptExpressions;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull superscriptExpressions;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionFraction : AXMathExpression
- (nonnull instancetype)initWithNumeratorExpression:(nonnull AXMathExpression *)numeratorExpression denimonatorExpression:(nonnull AXMathExpression *)denimonatorExpression;
@property (readonly, nonatomic) AXMathExpression * _Nonnull numeratorExpression;
@property (readonly, nonatomic) AXMathExpression * _Nonnull denimonatorExpression;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionMultiscript : AXMathExpression
- (nonnull instancetype)initWithBaseExpression:(nonnull AXMathExpression *)baseExpression prescriptExpressions:(nonnull NSArray<AXMathExpressionSubSuperscript *> *)prescriptExpressions postscriptExpressions:(nonnull NSArray<AXMathExpressionSubSuperscript *> *)postscriptExpressions;
@property (readonly, nonatomic) AXMathExpression * _Nonnull baseExpression;
@property (readonly, nonatomic) NSArray<AXMathExpressionSubSuperscript *> * _Nonnull prescriptExpressions;
@property (readonly, nonatomic) NSArray<AXMathExpressionSubSuperscript *> * _Nonnull postscriptExpressions;
@end

API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2))
@interface AXMathExpressionRoot : AXMathExpression
- (nonnull instancetype)initWithRadicandExpressions:(nonnull NSArray<AXMathExpression *> *)radicandExpressions rootIndexExpression:(nonnull AXMathExpression *)rootIndexExpression;
@property (readonly, nonatomic) NSArray<AXMathExpression *> * _Nonnull radicandExpressions;
@property (readonly, nonatomic) AXMathExpression * _Nonnull rootIndexExpression;
@end

@protocol AXMathExpressionProvider <NSObject>
- (nullable AXMathExpression *)accessibilityMathExpression API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2));
@end

#ifdef __cplusplus
}
#endif
