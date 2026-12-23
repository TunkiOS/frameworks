// Formulas as trees: each expression keeps the parts it is made of.
#import <Accessibility/Accessibility.h>

@implementation AXMathExpression
@end

@implementation AXMathExpressionNumber
- (instancetype)initWithContent:(NSString *)content {
    self = [super init];
    _content = [content copy];
    return self;
}
@end

@implementation AXMathExpressionIdentifier
- (instancetype)initWithContent:(NSString *)content {
    self = [super init];
    _content = [content copy];
    return self;
}
@end

@implementation AXMathExpressionOperator
- (instancetype)initWithContent:(NSString *)content {
    self = [super init];
    _content = [content copy];
    return self;
}
@end

@implementation AXMathExpressionText
- (instancetype)initWithContent:(NSString *)content {
    self = [super init];
    _content = [content copy];
    return self;
}
@end

@implementation AXMathExpressionFenced
- (instancetype)initWithExpressions:(NSArray<AXMathExpression *> *)expressions openString:(NSString *)openString closeString:(NSString *)closeString {
    self = [super init];
    _expressions = [expressions copy];
    _openString = [openString copy];
    _closeString = [closeString copy];
    return self;
}
@end

@implementation AXMathExpressionRow
- (instancetype)initWithExpressions:(NSArray<AXMathExpression *> *)expressions {
    self = [super init];
    _expressions = [expressions copy];
    return self;
}
@end

@implementation AXMathExpressionTable
- (instancetype)initWithExpressions:(NSArray<AXMathExpression *> *)expressions {
    self = [super init];
    _expressions = [expressions copy];
    return self;
}
@end

@implementation AXMathExpressionTableRow
- (instancetype)initWithExpressions:(NSArray<AXMathExpression *> *)expressions {
    self = [super init];
    _expressions = [expressions copy];
    return self;
}
@end

@implementation AXMathExpressionTableCell
- (instancetype)initWithExpressions:(NSArray<AXMathExpression *> *)expressions {
    self = [super init];
    _expressions = [expressions copy];
    return self;
}
@end

@implementation AXMathExpressionUnderOver
- (instancetype)initWithBaseExpression:(AXMathExpression *)baseExpression underExpression:(AXMathExpression *)underExpression overExpression:(AXMathExpression *)overExpression {
    self = [super init];
    _baseExpression = baseExpression;
    _underExpression = underExpression;
    _overExpression = overExpression;
    return self;
}
@end

@implementation AXMathExpressionSubSuperscript
// QUIRK: The base comes as an array, and the property returns that array although it says one expression; Apple's does so on
// macOS 27.0 (Tests/main.swift, testMath).
- (instancetype)initWithBaseExpression:(NSArray<AXMathExpression *> *)baseExpression subscriptExpressions:(NSArray<AXMathExpression *> *)subscriptExpressions superscriptExpressions:(NSArray<AXMathExpression *> *)superscriptExpressions {
    self = [super init];
    _baseExpression = (id)[baseExpression copy];
    _subscriptExpressions = [subscriptExpressions copy];
    _superscriptExpressions = [superscriptExpressions copy];
    return self;
}
@end

@implementation AXMathExpressionFraction
- (instancetype)initWithNumeratorExpression:(AXMathExpression *)numeratorExpression denimonatorExpression:(AXMathExpression *)denimonatorExpression {
    self = [super init];
    _numeratorExpression = numeratorExpression;
    _denimonatorExpression = denimonatorExpression;
    return self;
}
@end

@implementation AXMathExpressionMultiscript
- (instancetype)initWithBaseExpression:(AXMathExpression *)baseExpression prescriptExpressions:(NSArray<AXMathExpressionSubSuperscript *> *)prescriptExpressions postscriptExpressions:(NSArray<AXMathExpressionSubSuperscript *> *)postscriptExpressions {
    self = [super init];
    _baseExpression = baseExpression;
    _prescriptExpressions = [prescriptExpressions copy];
    _postscriptExpressions = [postscriptExpressions copy];
    return self;
}
@end

@implementation AXMathExpressionRoot
- (instancetype)initWithRadicandExpressions:(NSArray<AXMathExpression *> *)radicandExpressions rootIndexExpression:(AXMathExpression *)rootIndexExpression {
    self = [super init];
    _radicandExpressions = [radicandExpressions copy];
    _rootIndexExpression = rootIndexExpression;
    return self;
}
@end
