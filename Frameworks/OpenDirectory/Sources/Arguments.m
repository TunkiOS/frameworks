#import "Bridge.h"

// What the methods of nodes, records and queries have in common.

static NSString *Explanation(NSInteger code) {
    switch (code) {
    case kODErrorNodeUnknownName: return @"There is no directory node with that name.";
    case kODErrorRecordPermissionError: return @"The program is not allowed to change the directory.";
    case kODErrorRecordParameterError: return @"An argument is not valid.";
    case kODErrorRecordAttributeUnknownType: return @"The directory has no such type.";
    case kODErrorCredentialsInvalid: return @"The name or the password is wrong.";
    case kODErrorCredentialsMethodNotSupported: return @"The directory can't check credentials in that way.";
    default: return @"The directory node doesn't support the operation.";
    }
}

BOOL ODFail(NSError **error, NSInteger code) {
    if (error) {
        NSString *text = Explanation(code);
        *error = [NSError errorWithDomain:ODFrameworkErrorDomain
                                     code:code
                                 userInfo:@{NSLocalizedDescriptionKey : text, NSLocalizedFailureReasonErrorKey : text}];
    }
    return NO;
}

NSArray *ODStrings(id value) {
    if (!value || [value isKindOfClass:[NSArray class]]) return value;
    return @[ value ];
}

NSString *ODPasswordInItems(ODAuthenticationType type, NSArray *items, BOOL hasUser) {
    NSUInteger count = hasUser ? 2 : 1;
    if (![type isEqual:@"dsAuthMethodStandard:dsAuthClearText"] || items.count != count) return nil;
    id password = items.lastObject;
    if ([password isKindOfClass:[NSData class]]) password = [[NSString alloc] initWithData:password encoding:NSUTF8StringEncoding];
    return [password isKindOfClass:[NSString class]] ? password : nil;
}

NSDictionary *ODNoPolicies(void) { return @{}; }
