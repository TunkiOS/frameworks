#import "Bridge.h"

// A user or a group. It keeps the attributes it was found with, and reads others when they are asked for.

@implementation ODRecord {
    id _entry;
    NSDictionary *_found;
}

+ (ODRecord *)recordWithEntry:(id)entry asked:(NSArray *)asked {
    ODRecord *record = [self new];
    record->_entry = entry;
    record->_found = ODEntryFound(entry, asked);
    return record;
}

- (NSString *)recordName { return _entry ? ODEntryName(_entry) : nil; }
- (NSString *)recordType { return _entry ? ODEntryType(_entry) : nil; }
- (BOOL)isUser { return [self.recordType isEqual:@"dsRecTypeStandard:Users"]; }

- (NSString *)description { return [NSString stringWithFormat:@"<ODRecord %p [attributes %@]>", self, ODEntryDescription(_found)]; }

- (NSDictionary *)recordDetailsForAttributes:(NSArray *)attributes error:(NSError **)error {
    return attributes && _entry ? ODEntryAttributes(_entry, ODStrings(attributes)) : _found;
}

// An attribute the record doesn't have is no error.
- (NSArray *)valuesForAttribute:(ODAttributeType)attribute error:(NSError **)error {
    return attribute && _entry ? ODEntryAttributes(_entry, @[ attribute ])[attribute] : nil;
}

#pragma mark Credentials

- (BOOL)setNodeCredentials:(NSString *)username password:(NSString *)password error:(NSError **)error {
    NSInteger failure = username && password ? ODDirectoryCheckPassword(username, password) : kODErrorCredentialsMethodNotSupported;
    return failure == 0 || ODFail(error, failure);
}

- (BOOL)setNodeCredentialsWithRecordType:(ODRecordType)type
                      authenticationType:(ODAuthenticationType)authenticationType
                     authenticationItems:(NSArray *)items
                           continueItems:(NSArray **)continueItems
                                 context:(id *)context
                                   error:(NSError **)error {
    NSString *password = ODPasswordInItems(authenticationType, items, YES);
    return [self setNodeCredentials:password ? items.firstObject : nil password:password error:error];
}

- (BOOL)setNodeCredentialsUsingKerberosCache:(NSString *)name error:(NSError **)error {
    return ODFail(error, kODErrorCredentialsMethodNotSupported);
}

- (BOOL)verifyPassword:(NSString *)password error:(NSError **)error {
    return [self setNodeCredentials:self.isUser ? self.recordName : nil password:password error:error];
}

- (BOOL)verifyExtendedWithAuthenticationType:(ODAuthenticationType)type
                         authenticationItems:(NSArray *)items
                               continueItems:(NSArray **)continueItems
                                     context:(id *)context
                                       error:(NSError **)error {
    return [self verifyPassword:ODPasswordInItems(type, items, NO) error:error];
}

- (BOOL)changePassword:(NSString *)oldPassword toPassword:(NSString *)newPassword error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)authenticationAllowedAndReturnError:(NSError **)error { return self.isUser; }
- (BOOL)passwordChangeAllowed:(NSString *)newPassword error:(NSError **)error { return YES; }

#pragma mark Changes, which are refused

// There is nothing to write or to read again.
- (BOOL)synchronizeAndReturnError:(NSError **)error { return YES; }

- (BOOL)setValue:(id)value forAttribute:(ODAttributeType)attribute error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}
- (BOOL)removeValuesForAttribute:(ODAttributeType)attribute error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }
- (BOOL)addValue:(id)value toAttribute:(ODAttributeType)attribute error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}
- (BOOL)removeValue:(id)value fromAttribute:(ODAttributeType)attribute error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}
- (BOOL)deleteRecordAndReturnError:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }

#pragma mark Policies

- (NSDictionary *)policiesAndReturnError:(NSError **)error { return ODNoPolicies(); }
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError **)error { return ODNoPolicies(); }
- (NSDictionary *)accountPoliciesAndReturnError:(NSError **)error { return nil; }
- (NSDictionary *)effectivePoliciesAndReturnError:(NSError **)error { return @{@"isDisabled" : @0, @"newPasswordRequired" : @0}; }
- (NSDictionary *)passwordPolicyAndReturnError:(NSError **)error { return [self effectivePoliciesAndReturnError:error]; }

- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError **)error {
    return policies.count == 0 || ODFail(error, kODErrorRecordPermissionError);
}
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }

// Nothing expires, which is a time of -1.
- (BOOL)willPasswordExpire:(uint64_t)seconds { return NO; }
- (BOOL)willAuthenticationsExpire:(uint64_t)seconds { return NO; }
- (int64_t)secondsUntilPasswordExpires { return -1; }
- (int64_t)secondsUntilAuthenticationsExpire { return -1; }

#pragma mark Members

- (BOOL)isMemberRecord:(ODRecord *)record error:(NSError **)error {
    return record && _entry && record->_entry && ODEntryHasMember(_entry, record->_entry);
}
/// Not in the headers. Nothing is remembered between calls, so there is nothing to refresh.
- (BOOL)isMemberRecordRefresh:(ODRecord *)record error:(NSError **)error { return [self isMemberRecord:record error:error]; }
- (BOOL)addMemberRecord:(ODRecord *)record error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }
- (BOOL)removeMemberRecord:(ODRecord *)record error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }

@end
