// Placeholder bodies for what Security declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <TargetConditionals.h>
#import <Security/Security.h>
#import <Security/AuthSession.h>
#import <Security/Authorization.h>
#import <Security/AuthorizationDB.h>
#import <Security/AuthorizationPlugin.h>
#import <Security/AuthorizationTags.h>
#import <Security/CMSDecoder.h>
#import <Security/CMSEncoder.h>
#import <Security/CSCommon.h>
#import <Security/CipherSuite.h>
#import <Security/CodeSigning.h>
#import <Security/SecACL.h>
#import <Security/SecAccess.h>
#import <Security/SecAccessControl.h>
#import <Security/SecAsn1Coder.h>
#import <Security/SecAsn1Templates.h>
#import <Security/SecAsn1Types.h>
#import <Security/SecBase.h>
#import <Security/SecCertificate.h>
#import <Security/SecCertificateOIDs.h>
#import <Security/SecCode.h>
#import <Security/SecCodeHost.h>
#import <Security/SecCustomTransform.h>
#import <Security/SecDecodeTransform.h>
#import <Security/SecDigestTransform.h>
#import <Security/SecEncodeTransform.h>
#import <Security/SecEncryptTransform.h>
#import <Security/SecIdentity.h>
#import <Security/SecIdentitySearch.h>
#import <Security/SecImportExport.h>
#import <Security/SecItem.h>
#import <Security/SecKey.h>
#import <Security/SecKeychain.h>
#import <Security/SecKeychainItem.h>
#import <Security/SecKeychainSearch.h>
#import <Security/SecPolicy.h>
#import <Security/SecPolicySearch.h>
#import <Security/SecProtocolMetadata.h>
#import <Security/SecProtocolObject.h>
#import <Security/SecProtocolOptions.h>
#import <Security/SecProtocolTypes.h>
#import <Security/SecQWACTLSBinding.h>
#import <Security/SecRandom.h>
#import <Security/SecReadTransform.h>
#import <Security/SecRequirement.h>
#import <Security/SecSharedCredential.h>
#import <Security/SecSignVerifyTransform.h>
#import <Security/SecStaticCode.h>
#import <Security/SecTask.h>
#import <Security/SecTransform.h>
#import <Security/SecTransformReadTransform.h>
#import <Security/SecTrust.h>
#import <Security/SecTrustSettings.h>
#import <Security/SecTrustedApplication.h>
#import <Security/SecureDownload.h>
#import <Security/SecureTransport.h>
#import <Security/certextensions.h>
#import <Security/cssm.h>
#import <Security/cssmaci.h>
#import <Security/cssmapi.h>
#import <Security/cssmapple.h>
#import <Security/cssmcli.h>
#import <Security/cssmconfig.h>
#import <Security/cssmcspi.h>
#import <Security/cssmdli.h>
#import <Security/cssmerr.h>
#import <Security/cssmkrapi.h>
#import <Security/cssmkrspi.h>
#import <Security/cssmspi.h>
#import <Security/cssmtpi.h>
#import <Security/cssmtype.h>
#import <Security/eisl.h>
#import <Security/emmspi.h>
#import <Security/emmtype.h>
#import <Security/mds.h>
#import <Security/mds_schema.h>
#import <Security/oids.h>
#import <Security/oidsalg.h>
#import <Security/oidsattr.h>
#import <Security/oidsbase.h>
#import <Security/oidscert.h>
#import <Security/oidscrl.h>
#import <Security/x509defs.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Security: %s is not implemented\n", name);
    abort();
}

OSStatus AuthorizationCopyPrivilegedReference(AuthorizationRef _Nullable * _Nonnull authorization, AuthorizationFlags flags) { Stop(__func__); }
void AuthorizationCopyRightsAsync(AuthorizationRef _Nonnull authorization, const AuthorizationRights * _Nonnull rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationAsyncCallback _Nonnull callbackBlock) { Stop(__func__); }
OSStatus AuthorizationExecuteWithPrivileges(AuthorizationRef _Nonnull authorization, const char * _Nonnull pathToTool, AuthorizationFlags options, char *const _Nonnull * _Nonnull arguments, FILE * _Nullable * _Nullable communicationsPipe) { Stop(__func__); }
OSStatus AuthorizationRightGet(const char * _Nonnull rightName, CFDictionaryRef _Nullable *rightDefinition) { Stop(__func__); }
OSStatus AuthorizationRightRemove(AuthorizationRef _Nonnull authRef, const char * _Nonnull rightName) { Stop(__func__); }
OSStatus AuthorizationRightSet(AuthorizationRef _Nonnull authRef, const char * _Nonnull rightName, CFTypeRef _Nonnull rightDefinition, CFStringRef _Nullable descriptionKey, CFBundleRef _Nullable bundle, CFStringRef _Nullable localeTableName) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus CMSDecoderCopySignerTimestamp(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) { Stop(__func__); }
OSStatus CMSDecoderCopySignerTimestampCertificates(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFArrayRef _Nullable *certificateRefs) { Stop(__func__); }
OSStatus CMSDecoderCopySignerTimestampWithPolicy(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nullable timeStampPolicy, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) { Stop(__func__); }
OSStatus CMSDecoderSetSearchKeychain(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nonnull keychainOrArray) { Stop(__func__); }
OSStatus CMSEncode(CFTypeRef _Nullable signers, CFTypeRef _Nullable recipients, const SecAsn1Oid * _Nullable eContentType, Boolean detachedContent, CMSSignedAttributes signedAttributes, const void * _Nonnull content, size_t contentLen, CFDataRef _Nullable *encodedContentOut) { Stop(__func__); }
OSStatus CMSEncodeContent(CFTypeRef _Nullable signers, CFTypeRef _Nullable recipients, CFTypeRef _Nullable eContentTypeOID, Boolean detachedContent, CMSSignedAttributes signedAttributes, const void * _Nonnull content, size_t contentLen, CFDataRef _Nullable *encodedContentOut) { Stop(__func__); }
OSStatus CMSEncoderAddRecipients(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull recipientOrArray) { Stop(__func__); }
OSStatus CMSEncoderAddSignedAttributes(CMSEncoderRef _Nonnull cmsEncoder, CMSSignedAttributes signedAttributes) { Stop(__func__); }
OSStatus CMSEncoderAddSigners(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull signerOrArray) { Stop(__func__); }
OSStatus CMSEncoderAddSupportingCerts(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull certOrArray) { Stop(__func__); }
OSStatus CMSEncoderCopyEncapsulatedContentType(CMSEncoderRef _Nonnull cmsEncoder, CFDataRef _Nullable *eContentTypeOut) { Stop(__func__); }
OSStatus CMSEncoderCopyEncodedContent(CMSEncoderRef _Nonnull cmsEncoder, CFDataRef _Nullable *encodedContentOut) { Stop(__func__); }
OSStatus CMSEncoderCopyRecipients(CMSEncoderRef _Nonnull cmsEncoder, CFArrayRef _Nullable *recipientsOut) { Stop(__func__); }
OSStatus CMSEncoderCopySignerTimestamp(CMSEncoderRef _Nonnull cmsEncoder, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) { Stop(__func__); }
OSStatus CMSEncoderCopySignerTimestampWithPolicy(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nullable timeStampPolicy, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) { Stop(__func__); }
OSStatus CMSEncoderCopySigners(CMSEncoderRef _Nonnull cmsEncoder, CFArrayRef _Nullable *signersOut) { Stop(__func__); }
OSStatus CMSEncoderCopySupportingCerts(CMSEncoderRef _Nonnull cmsEncoder, CFArrayRef _Nullable *certsOut) { Stop(__func__); }
OSStatus CMSEncoderCreate(CMSEncoderRef _Nullable *cmsEncoderOut) { Stop(__func__); }
OSStatus CMSEncoderGetCertificateChainMode(CMSEncoderRef _Nonnull cmsEncoder, CMSCertificateChainMode * _Nonnull chainModeOut) { Stop(__func__); }
OSStatus CMSEncoderGetHasDetachedContent(CMSEncoderRef _Nonnull cmsEncoder, Boolean * _Nonnull detachedContentOut) { Stop(__func__); }
#endif
CFTypeID CMSEncoderGetTypeID(void) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus CMSEncoderSetCertificateChainMode(CMSEncoderRef _Nonnull cmsEncoder, CMSCertificateChainMode chainMode) { Stop(__func__); }
OSStatus CMSEncoderSetEncapsulatedContentType(CMSEncoderRef _Nonnull cmsEncoder, const SecAsn1Oid * _Nonnull eContentType) { Stop(__func__); }
OSStatus CMSEncoderSetEncapsulatedContentTypeOID(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull eContentTypeOID) { Stop(__func__); }
OSStatus CMSEncoderSetHasDetachedContent(CMSEncoderRef _Nonnull cmsEncoder, Boolean detachedContent) { Stop(__func__); }
OSStatus CMSEncoderSetSignerAlgorithm(CMSEncoderRef _Nonnull cmsEncoder, CFStringRef _Nonnull digestAlgorithm) { Stop(__func__); }
OSStatus CMSEncoderUpdateContent(CMSEncoderRef _Nonnull cmsEncoder, const void * _Nonnull content, size_t contentLen) { Stop(__func__); }
CSSM_RETURN CSSM_AC_AuthCompute(CSSM_AC_HANDLE ACHandle, const CSSM_TUPLEGROUP *BaseAuthorizations, const CSSM_TUPLEGROUP *Credentials, uint32 NumberOfRequestors, const CSSM_LIST *Requestors, const CSSM_LIST *RequestedAuthorizationPeriod, const CSSM_LIST *RequestedAuthorization, CSSM_TUPLEGROUP_PTR AuthorizationResult) { Stop(__func__); }
CSSM_RETURN CSSM_AC_PassThrough(CSSM_AC_HANDLE ACHandle, CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const CSSM_DL_DB_LIST *DBList, uint32 PassThroughId, const void *InputParams, void **OutputParams) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertCreateTemplate(CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, const CSSM_FIELD *CertFields, CSSM_DATA_PTR CertTemplate) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertDescribeFormat(CSSM_CL_HANDLE CLHandle, uint32 *NumberOfFields, CSSM_OID_PTR *OidList) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetAllFields(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, uint32 *NumberOfFields, CSSM_FIELD_PTR *CertFields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetAllTemplateFields(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *CertTemplate, uint32 *NumberOfFields, CSSM_FIELD_PTR *CertFields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetFirstFieldValue(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, const SecAsn1Oid *CertField, CSSM_HANDLE_PTR ResultsHandle, uint32 *NumberOfMatchedFields, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetKeyInfo(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, CSSM_KEY_PTR *Key) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetNextCachedFieldValue(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE ResultsHandle, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetNextFieldValue(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE ResultsHandle, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGroupFromVerifiedBundle(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const CSSM_CERT_BUNDLE *CertBundle, const SecAsn1Item *SignerCert, CSSM_CERTGROUP_PTR *CertGroup) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGroupToSignedBundle(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const CSSM_CERTGROUP *CertGroupToBundle, const CSSM_CERT_BUNDLE_HEADER *BundleInfo, CSSM_DATA_PTR SignedBundle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertSign(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CertTemplate, const CSSM_FIELD *SignScope, uint32 ScopeSize, CSSM_DATA_PTR SignedCert) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertVerify(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CertToBeVerified, const SecAsn1Item *SignerCert, const CSSM_FIELD *VerifyScope, uint32 ScopeSize) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertVerifyWithKey(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CertToBeVerified) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlAbortCache(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE CrlHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlAbortQuery(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE ResultsHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlAddCert(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *Cert, uint32 NumberOfFields, const CSSM_FIELD *CrlEntryFields, const SecAsn1Item *OldCrl, CSSM_DATA_PTR NewCrl) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlCache(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Crl, CSSM_HANDLE_PTR CrlHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlCreateTemplate(CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, const CSSM_FIELD *CrlTemplate, CSSM_DATA_PTR NewCrl) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlDescribeFormat(CSSM_CL_HANDLE CLHandle, uint32 *NumberOfFields, CSSM_OID_PTR *OidList) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlGetAllCachedRecordFields(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE CrlHandle, const SecAsn1Item *CrlRecordIndex, uint32 *NumberOfFields, CSSM_FIELD_PTR *CrlFields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlGetAllFields(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Crl, uint32 *NumberOfCrlFields, CSSM_FIELD_PTR *CrlFields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlGetFirstCachedFieldValue(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE CrlHandle, const SecAsn1Item *CrlRecordIndex, const SecAsn1Oid *CrlField, CSSM_HANDLE_PTR ResultsHandle, uint32 *NumberOfMatchedFields, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlGetFirstFieldValue(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Crl, const SecAsn1Oid *CrlField, CSSM_HANDLE_PTR ResultsHandle, uint32 *NumberOfMatchedFields, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlGetNextCachedFieldValue(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE ResultsHandle, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlGetNextFieldValue(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE ResultsHandle, CSSM_DATA_PTR *Value) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlRemoveCert(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, const SecAsn1Item *OldCrl, CSSM_DATA_PTR NewCrl) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlSetFields(CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, const CSSM_FIELD *CrlTemplate, const SecAsn1Item *OldCrl, CSSM_DATA_PTR ModifiedCrl) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlSign(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *UnsignedCrl, const CSSM_FIELD *SignScope, uint32 ScopeSize, CSSM_DATA_PTR SignedCrl) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlVerify(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CrlToBeVerified, const SecAsn1Item *SignerCert, const CSSM_FIELD *VerifyScope, uint32 ScopeSize) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CrlVerifyWithKey(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CrlToBeVerified) { Stop(__func__); }
CSSM_RETURN CSSM_CL_FreeFields(CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, CSSM_FIELD_PTR *Fields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_IsCertInCachedCrl(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, CSSM_HANDLE CrlHandle, CSSM_BOOL *CertFound, CSSM_DATA_PTR CrlRecordIndex) { Stop(__func__); }
CSSM_RETURN CSSM_CL_IsCertInCrl(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, const SecAsn1Item *Crl, CSSM_BOOL *CertFound) { Stop(__func__); }
CSSM_RETURN CSSM_CL_PassThrough(CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, uint32 PassThroughId, const void *InputParams, void **OutputParams) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_ChangeLoginAcl(CSSM_CSP_HANDLE CSPHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_ACL_EDIT *AclEdit) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_ChangeLoginOwner(CSSM_CSP_HANDLE CSPHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_ACL_OWNER_PROTOTYPE *NewOwner) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateAsymmetricContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *Key, CSSM_PADDING Padding, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateDeriveKeyContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, CSSM_KEY_TYPE DeriveKeyType, uint32 DeriveKeyLengthInBits, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *BaseKey, uint32 IterationCount, const SecAsn1Item *Salt, const CSSM_CRYPTO_DATA *Seed, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateDigestContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateKeyGenContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, uint32 KeySizeInBits, const CSSM_CRYPTO_DATA *Seed, const SecAsn1Item *Salt, const CSSM_DATE *StartDate, const CSSM_DATE *EndDate, const SecAsn1Item *Params, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateMacContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, const CSSM_KEY *Key, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreatePassThroughContext(CSSM_CSP_HANDLE CSPHandle, const CSSM_KEY *Key, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateRandomGenContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, const CSSM_CRYPTO_DATA *Seed, CSSM_SIZE Length, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_CreateSymmetricContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, CSSM_ENCRYPT_MODE Mode, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *Key, const SecAsn1Item *InitVector, CSSM_PADDING Padding, void *Reserved, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_GetLoginAcl(CSSM_CSP_HANDLE CSPHandle, const CSSM_STRING *SelectionTag, uint32 *NumberOfAclInfos, CSSM_ACL_ENTRY_INFO_PTR *AclInfos) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_GetLoginOwner(CSSM_CSP_HANDLE CSPHandle, CSSM_ACL_OWNER_PROTOTYPE_PTR Owner) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_GetOperationalStatistics(CSSM_CSP_HANDLE CSPHandle, CSSM_CSP_OPERATIONAL_STATISTICS *Statistics) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_Login(CSSM_CSP_HANDLE CSPHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const SecAsn1Item *LoginName, const void *Reserved) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_Logout(CSSM_CSP_HANDLE CSPHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_ObtainPrivateKeyFromPublicKey(CSSM_CSP_HANDLE CSPHandle, const CSSM_KEY *PublicKey, CSSM_KEY_PTR PrivateKey) { Stop(__func__); }
CSSM_RETURN CSSM_CSP_PassThrough(CSSM_CC_HANDLE CCHandle, uint32 PassThroughId, const void *InData, void **OutData) { Stop(__func__); }
CSSM_RETURN CSSM_ChangeKeyAcl(CSSM_CSP_HANDLE CSPHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_ACL_EDIT *AclEdit, const CSSM_KEY *Key) { Stop(__func__); }
CSSM_RETURN CSSM_ChangeKeyOwner(CSSM_CSP_HANDLE CSPHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *Key, const CSSM_ACL_OWNER_PROTOTYPE *NewOwner) { Stop(__func__); }
CSSM_RETURN CSSM_DL_Authenticate(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_DB_ACCESS_TYPE AccessRequest, const CSSM_ACCESS_CREDENTIALS *AccessCred) { Stop(__func__); }
CSSM_RETURN CSSM_DL_ChangeDbAcl(CSSM_DL_DB_HANDLE DLDBHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_ACL_EDIT *AclEdit) { Stop(__func__); }
CSSM_RETURN CSSM_DL_ChangeDbOwner(CSSM_DL_DB_HANDLE DLDBHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_ACL_OWNER_PROTOTYPE *NewOwner) { Stop(__func__); }
CSSM_RETURN CSSM_DL_CreateRelation(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_DB_RECORDTYPE RelationID, const char *RelationName, uint32 NumberOfAttributes, const CSSM_DB_SCHEMA_ATTRIBUTE_INFO *pAttributeInfo, uint32 NumberOfIndexes, const CSSM_DB_SCHEMA_INDEX_INFO *pIndexInfo) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataAbortQuery(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_HANDLE ResultsHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataDelete(CSSM_DL_DB_HANDLE DLDBHandle, const CSSM_DB_UNIQUE_RECORD *UniqueRecordIdentifier) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataGetFirst(CSSM_DL_DB_HANDLE DLDBHandle, const CSSM_QUERY *Query, CSSM_HANDLE_PTR ResultsHandle, CSSM_DB_RECORD_ATTRIBUTE_DATA_PTR Attributes, CSSM_DATA_PTR Data, CSSM_DB_UNIQUE_RECORD_PTR *UniqueId) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataGetFromUniqueRecordId(CSSM_DL_DB_HANDLE DLDBHandle, const CSSM_DB_UNIQUE_RECORD *UniqueRecord, CSSM_DB_RECORD_ATTRIBUTE_DATA_PTR Attributes, CSSM_DATA_PTR Data) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataGetNext(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_HANDLE ResultsHandle, CSSM_DB_RECORD_ATTRIBUTE_DATA_PTR Attributes, CSSM_DATA_PTR Data, CSSM_DB_UNIQUE_RECORD_PTR *UniqueId) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataInsert(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_DB_RECORDTYPE RecordType, const CSSM_DB_RECORD_ATTRIBUTE_DATA *Attributes, const SecAsn1Item *Data, CSSM_DB_UNIQUE_RECORD_PTR *UniqueId) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DataModify(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_DB_RECORDTYPE RecordType, CSSM_DB_UNIQUE_RECORD_PTR UniqueRecordIdentifier, const CSSM_DB_RECORD_ATTRIBUTE_DATA *AttributesToBeModified, const SecAsn1Item *DataToBeModified, CSSM_DB_MODIFY_MODE ModifyMode) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DbClose(CSSM_DL_DB_HANDLE DLDBHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DbCreate(CSSM_DL_HANDLE DLHandle, const char *DbName, const CSSM_NET_ADDRESS *DbLocation, const CSSM_DBINFO *DBInfo, CSSM_DB_ACCESS_TYPE AccessRequest, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, const void *OpenParameters, CSSM_DB_HANDLE *DbHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DbDelete(CSSM_DL_HANDLE DLHandle, const char *DbName, const CSSM_NET_ADDRESS *DbLocation, const CSSM_ACCESS_CREDENTIALS *AccessCred) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DbOpen(CSSM_DL_HANDLE DLHandle, const char *DbName, const CSSM_NET_ADDRESS *DbLocation, CSSM_DB_ACCESS_TYPE AccessRequest, const CSSM_ACCESS_CREDENTIALS *AccessCred, const void *OpenParameters, CSSM_DB_HANDLE *DbHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DL_DestroyRelation(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_DB_RECORDTYPE RelationID) { Stop(__func__); }
CSSM_RETURN CSSM_DL_FreeNameList(CSSM_DL_HANDLE DLHandle, CSSM_NAME_LIST_PTR NameList) { Stop(__func__); }
CSSM_RETURN CSSM_DL_FreeUniqueRecord(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_DB_UNIQUE_RECORD_PTR UniqueRecord) { Stop(__func__); }
CSSM_RETURN CSSM_DL_GetDbAcl(CSSM_DL_DB_HANDLE DLDBHandle, const CSSM_STRING *SelectionTag, uint32 *NumberOfAclInfos, CSSM_ACL_ENTRY_INFO_PTR *AclInfos) { Stop(__func__); }
CSSM_RETURN CSSM_DL_GetDbNameFromHandle(CSSM_DL_DB_HANDLE DLDBHandle, char **DbName) { Stop(__func__); }
CSSM_RETURN CSSM_DL_GetDbNames(CSSM_DL_HANDLE DLHandle, CSSM_NAME_LIST_PTR *NameList) { Stop(__func__); }
CSSM_RETURN CSSM_DL_GetDbOwner(CSSM_DL_DB_HANDLE DLDBHandle, CSSM_ACL_OWNER_PROTOTYPE_PTR Owner) { Stop(__func__); }
CSSM_RETURN CSSM_DL_PassThrough(CSSM_DL_DB_HANDLE DLDBHandle, uint32 PassThroughId, const void *InputParams, void **OutputParams) { Stop(__func__); }
CSSM_RETURN CSSM_DecryptData(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CipherBufs, uint32 CipherBufCount, CSSM_DATA_PTR ClearBufs, uint32 ClearBufCount, CSSM_SIZE *bytesDecrypted, CSSM_DATA_PTR RemData) { Stop(__func__); }
CSSM_RETURN CSSM_DecryptDataFinal(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR RemData) { Stop(__func__); }
CSSM_RETURN CSSM_DecryptDataInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DecryptDataInitP(CSSM_CC_HANDLE CCHandle, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_DecryptDataP(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CipherBufs, uint32 CipherBufCount, CSSM_DATA_PTR ClearBufs, uint32 ClearBufCount, CSSM_SIZE *bytesDecrypted, CSSM_DATA_PTR RemData, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_DecryptDataUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CipherBufs, uint32 CipherBufCount, CSSM_DATA_PTR ClearBufs, uint32 ClearBufCount, CSSM_SIZE *bytesDecrypted) { Stop(__func__); }
CSSM_RETURN CSSM_DeleteContextAttributes(CSSM_CC_HANDLE CCHandle, uint32 NumberOfAttributes, const CSSM_CONTEXT_ATTRIBUTE *ContextAttributes) { Stop(__func__); }
CSSM_RETURN CSSM_DeriveKey(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR Param, uint32 KeyUsage, uint32 KeyAttr, const SecAsn1Item *KeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR DerivedKey) { Stop(__func__); }
CSSM_RETURN CSSM_DigestData(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount, CSSM_DATA_PTR Digest) { Stop(__func__); }
CSSM_RETURN CSSM_DigestDataClone(CSSM_CC_HANDLE CCHandle, CSSM_CC_HANDLE *ClonednewCCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DigestDataFinal(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR Digest) { Stop(__func__); }
CSSM_RETURN CSSM_DigestDataInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_DigestDataUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount) { Stop(__func__); }
CSSM_RETURN CSSM_EncryptData(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *ClearBufs, uint32 ClearBufCount, CSSM_DATA_PTR CipherBufs, uint32 CipherBufCount, CSSM_SIZE *bytesEncrypted, CSSM_DATA_PTR RemData) { Stop(__func__); }
CSSM_RETURN CSSM_EncryptDataFinal(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR RemData) { Stop(__func__); }
CSSM_RETURN CSSM_EncryptDataInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_EncryptDataInitP(CSSM_CC_HANDLE CCHandle, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_EncryptDataP(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *ClearBufs, uint32 ClearBufCount, CSSM_DATA_PTR CipherBufs, uint32 CipherBufCount, CSSM_SIZE *bytesEncrypted, CSSM_DATA_PTR RemData, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_EncryptDataUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *ClearBufs, uint32 ClearBufCount, CSSM_DATA_PTR CipherBufs, uint32 CipherBufCount, CSSM_SIZE *bytesEncrypted) { Stop(__func__); }
CSSM_RETURN CSSM_FreeContext(CSSM_CONTEXT_PTR Context) { Stop(__func__); }
CSSM_RETURN CSSM_FreeKey(CSSM_CSP_HANDLE CSPHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, CSSM_KEY_PTR KeyPtr, CSSM_BOOL Delete) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateAlgorithmParams(CSSM_CC_HANDLE CCHandle, uint32 ParamBits, CSSM_DATA_PTR Param) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateKey(CSSM_CC_HANDLE CCHandle, uint32 KeyUsage, uint32 KeyAttr, const SecAsn1Item *KeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR Key) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateKeyP(CSSM_CC_HANDLE CCHandle, uint32 KeyUsage, uint32 KeyAttr, const SecAsn1Item *KeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR Key, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateKeyPair(CSSM_CC_HANDLE CCHandle, uint32 PublicKeyUsage, uint32 PublicKeyAttr, const SecAsn1Item *PublicKeyLabel, CSSM_KEY_PTR PublicKey, uint32 PrivateKeyUsage, uint32 PrivateKeyAttr, const SecAsn1Item *PrivateKeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR PrivateKey) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateKeyPairP(CSSM_CC_HANDLE CCHandle, uint32 PublicKeyUsage, uint32 PublicKeyAttr, const SecAsn1Item *PublicKeyLabel, CSSM_KEY_PTR PublicKey, uint32 PrivateKeyUsage, uint32 PrivateKeyAttr, const SecAsn1Item *PrivateKeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR PrivateKey, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateMac(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount, CSSM_DATA_PTR Mac) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateMacFinal(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR Mac) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateMacInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateMacUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount) { Stop(__func__); }
CSSM_RETURN CSSM_GenerateRandom(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR RandomNumber) { Stop(__func__); }
CSSM_RETURN CSSM_GetAPIMemoryFunctions(CSSM_MODULE_HANDLE AddInHandle, CSSM_API_MEMORY_FUNCS_PTR AppMemoryFuncs) { Stop(__func__); }
CSSM_RETURN CSSM_GetContext(CSSM_CC_HANDLE CCHandle, CSSM_CONTEXT_PTR *Context) { Stop(__func__); }
CSSM_RETURN CSSM_GetContextAttribute(const CSSM_CONTEXT *Context, uint32 AttributeType, CSSM_CONTEXT_ATTRIBUTE_PTR *ContextAttribute) { Stop(__func__); }
CSSM_RETURN CSSM_GetKeyAcl(CSSM_CSP_HANDLE CSPHandle, const CSSM_KEY *Key, const CSSM_STRING *SelectionTag, uint32 *NumberOfAclInfos, CSSM_ACL_ENTRY_INFO_PTR *AclInfos) { Stop(__func__); }
CSSM_RETURN CSSM_GetKeyOwner(CSSM_CSP_HANDLE CSPHandle, const CSSM_KEY *Key, CSSM_ACL_OWNER_PROTOTYPE_PTR Owner) { Stop(__func__); }
CSSM_RETURN CSSM_GetModuleGUIDFromHandle(CSSM_MODULE_HANDLE ModuleHandle, CSSM_GUID_PTR ModuleGUID) { Stop(__func__); }
CSSM_RETURN CSSM_GetPrivilege(CSSM_PRIVILEGE *Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_GetSubserviceUIDFromHandle(CSSM_MODULE_HANDLE ModuleHandle, CSSM_SUBSERVICE_UID_PTR SubserviceUID) { Stop(__func__); }
CSSM_RETURN CSSM_GetTimeValue(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS TimeAlgorithm, SecAsn1Item *TimeData) { Stop(__func__); }
CSSM_RETURN CSSM_Init(const CSSM_VERSION *Version, CSSM_PRIVILEGE_SCOPE Scope, const CSSM_GUID *CallerGuid, CSSM_KEY_HIERARCHY KeyHierarchy, CSSM_PVC_MODE *PvcPolicy, const void *Reserved) { Stop(__func__); }
CSSM_RETURN CSSM_Introduce(const CSSM_GUID *ModuleID, CSSM_KEY_HIERARCHY KeyHierarchy) { Stop(__func__); }
CSSM_RETURN CSSM_ListAttachedModuleManagers(uint32 *NumberOfModuleManagers, CSSM_GUID_PTR ModuleManagerGuids) { Stop(__func__); }
CSSM_RETURN CSSM_ModuleAttach(const CSSM_GUID *ModuleGuid, const CSSM_VERSION *Version, const CSSM_API_MEMORY_FUNCS *MemoryFuncs, uint32 SubserviceID, CSSM_SERVICE_TYPE SubServiceType, CSSM_ATTACH_FLAGS AttachFlags, CSSM_KEY_HIERARCHY KeyHierarchy, CSSM_FUNC_NAME_ADDR *FunctionTable, uint32 NumFunctionTable, const void *Reserved, CSSM_MODULE_HANDLE_PTR NewModuleHandle) { Stop(__func__); }
CSSM_RETURN CSSM_ModuleDetach(CSSM_MODULE_HANDLE ModuleHandle) { Stop(__func__); }
CSSM_RETURN CSSM_ModuleLoad(const CSSM_GUID *ModuleGuid, CSSM_KEY_HIERARCHY KeyHierarchy, CSSM_API_ModuleEventHandler AppNotifyCallback, void *AppNotifyCallbackCtx) { Stop(__func__); }
CSSM_RETURN CSSM_ModuleUnload(const CSSM_GUID *ModuleGuid, CSSM_API_ModuleEventHandler AppNotifyCallback, void *AppNotifyCallbackCtx) { Stop(__func__); }
CSSM_RETURN CSSM_QueryKeySizeInBits(CSSM_CSP_HANDLE CSPHandle, CSSM_CC_HANDLE CCHandle, const CSSM_KEY *Key, CSSM_KEY_SIZE_PTR KeySize) { Stop(__func__); }
CSSM_RETURN CSSM_QuerySize(CSSM_CC_HANDLE CCHandle, CSSM_BOOL Encrypt, uint32 QuerySizeCount, CSSM_QUERY_SIZE_DATA_PTR DataBlockSizes) { Stop(__func__); }
CSSM_RETURN CSSM_RetrieveCounter(CSSM_CSP_HANDLE CSPHandle, CSSM_DATA_PTR Counter) { Stop(__func__); }
CSSM_RETURN CSSM_RetrieveUniqueId(CSSM_CSP_HANDLE CSPHandle, CSSM_DATA_PTR UniqueID) { Stop(__func__); }
CSSM_RETURN CSSM_SetContext(CSSM_CC_HANDLE CCHandle, const CSSM_CONTEXT *Context) { Stop(__func__); }
CSSM_RETURN CSSM_SetPrivilege(CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_SignDataFinal(CSSM_CC_HANDLE CCHandle, CSSM_DATA_PTR Signature) { Stop(__func__); }
CSSM_RETURN CSSM_SignDataInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_SignDataUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount) { Stop(__func__); }
CSSM_RETURN CSSM_TP_ApplyCrlToDb(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CSP_HANDLE CSPHandle, const CSSM_ENCODED_CRL *CrlToBeApplied, const CSSM_CERTGROUP *SignerCertGroup, const CSSM_TP_VERIFY_CONTEXT *ApplyCrlVerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR ApplyCrlVerifyResult) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertCreateTemplate(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, const CSSM_FIELD *CertFields, CSSM_DATA_PTR CertTemplate) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertGetAllTemplateFields(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, const SecAsn1Item *CertTemplate, uint32 *NumberOfFields, CSSM_FIELD_PTR *CertFields) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertGroupConstruct(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CSP_HANDLE CSPHandle, const CSSM_DL_DB_LIST *DBList, const void *ConstructParams, const CSSM_CERTGROUP *CertGroupFrag, CSSM_CERTGROUP_PTR *CertGroup) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertGroupPrune(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, const CSSM_DL_DB_LIST *DBList, const CSSM_CERTGROUP *OrderedCertGroup, CSSM_CERTGROUP_PTR *PrunedCertGroup) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertGroupToTupleGroup(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, const CSSM_CERTGROUP *CertGroup, CSSM_TUPLEGROUP_PTR *TupleGroup) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertGroupVerify(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CSP_HANDLE CSPHandle, const CSSM_CERTGROUP *CertGroupToBeVerified, const CSSM_TP_VERIFY_CONTEXT *VerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR VerifyContextResult) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertReclaimAbort(CSSM_TP_HANDLE TPHandle, CSSM_LONG_HANDLE KeyCacheHandle) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertReclaimKey(CSSM_TP_HANDLE TPHandle, const CSSM_CERTGROUP *CertGroup, uint32 CertIndex, CSSM_LONG_HANDLE KeyCacheHandle, CSSM_CSP_HANDLE CSPHandle, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertRemoveFromCrlTemplate(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CSP_HANDLE CSPHandle, const SecAsn1Item *OldCrlTemplate, const CSSM_CERTGROUP *CertGroupToBeRemoved, const CSSM_CERTGROUP *RevokerCertGroup, const CSSM_TP_VERIFY_CONTEXT *RevokerVerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR RevokerVerifyResult, CSSM_DATA_PTR NewCrlTemplate) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertRevoke(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CSP_HANDLE CSPHandle, const SecAsn1Item *OldCrlTemplate, const CSSM_CERTGROUP *CertGroupToBeRevoked, const CSSM_CERTGROUP *RevokerCertGroup, const CSSM_TP_VERIFY_CONTEXT *RevokerVerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR RevokerVerifyResult, CSSM_TP_CERTCHANGE_REASON Reason, CSSM_DATA_PTR NewCrlTemplate) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CertSign(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const SecAsn1Item *CertTemplateToBeSigned, const CSSM_CERTGROUP *SignerCertGroup, const CSSM_TP_VERIFY_CONTEXT *SignerVerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR SignerVerifyResult, CSSM_DATA_PTR SignedCert) { Stop(__func__); }
CSSM_RETURN CSSM_TP_ConfirmCredResult(CSSM_TP_HANDLE TPHandle, const SecAsn1Item *ReferenceIdentifier, const CSSM_TP_CALLERAUTH_CONTEXT *CallerAuthCredentials, const CSSM_TP_CONFIRM_RESPONSE *Responses, const CSSM_TP_AUTHORITY_ID *PreferredAuthority) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CrlCreateTemplate(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, const CSSM_FIELD *CrlFields, CSSM_DATA_PTR NewCrlTemplate) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CrlSign(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const CSSM_ENCODED_CRL *CrlToBeSigned, const CSSM_CERTGROUP *SignerCertGroup, const CSSM_TP_VERIFY_CONTEXT *SignerVerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR SignerVerifyResult, CSSM_DATA_PTR SignedCrl) { Stop(__func__); }
CSSM_RETURN CSSM_TP_CrlVerify(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CSP_HANDLE CSPHandle, const CSSM_ENCODED_CRL *CrlToBeVerified, const CSSM_CERTGROUP *SignerCertGroup, const CSSM_TP_VERIFY_CONTEXT *VerifyContext, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR RevokerVerifyResult) { Stop(__func__); }
CSSM_RETURN CSSM_TP_FormRequest(CSSM_TP_HANDLE TPHandle, const CSSM_TP_AUTHORITY_ID *PreferredAuthority, CSSM_TP_FORM_TYPE FormType, CSSM_DATA_PTR BlankForm) { Stop(__func__); }
CSSM_RETURN CSSM_TP_FormSubmit(CSSM_TP_HANDLE TPHandle, CSSM_TP_FORM_TYPE FormType, const SecAsn1Item *Form, const CSSM_TP_AUTHORITY_ID *ClearanceAuthority, const CSSM_TP_AUTHORITY_ID *RepresentedAuthority, CSSM_ACCESS_CREDENTIALS_PTR Credentials) { Stop(__func__); }
CSSM_RETURN CSSM_TP_PassThrough(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const CSSM_DL_DB_LIST *DBList, uint32 PassThroughId, const void *InputParams, void **OutputParams) { Stop(__func__); }
CSSM_RETURN CSSM_TP_ReceiveConfirmation(CSSM_TP_HANDLE TPHandle, const SecAsn1Item *ReferenceIdentifier, CSSM_TP_CONFIRM_RESPONSE_PTR *Responses, sint32 *ElapsedTime) { Stop(__func__); }
CSSM_RETURN CSSM_TP_RetrieveCredResult(CSSM_TP_HANDLE TPHandle, const SecAsn1Item *ReferenceIdentifier, const CSSM_TP_CALLERAUTH_CONTEXT *CallerAuthCredentials, sint32 *EstimatedTime, CSSM_BOOL *ConfirmationRequired, CSSM_TP_RESULT_SET_PTR *RetrieveOutput) { Stop(__func__); }
CSSM_RETURN CSSM_TP_SubmitCredRequest(CSSM_TP_HANDLE TPHandle, const CSSM_TP_AUTHORITY_ID *PreferredAuthority, CSSM_TP_AUTHORITY_REQUEST_TYPE RequestType, const CSSM_TP_REQUEST_SET *RequestInput, const CSSM_TP_CALLERAUTH_CONTEXT *CallerAuthContext, sint32 *EstimatedTime, CSSM_DATA_PTR ReferenceIdentifier) { Stop(__func__); }
CSSM_RETURN CSSM_TP_TupleGroupToCertGroup(CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, const CSSM_TUPLEGROUP *TupleGroup, CSSM_CERTGROUP_PTR *CertTemplates) { Stop(__func__); }
CSSM_RETURN CSSM_Terminate(void) { Stop(__func__); }
CSSM_RETURN CSSM_Unintroduce(const CSSM_GUID *ModuleID) { Stop(__func__); }
CSSM_RETURN CSSM_UnwrapKey(CSSM_CC_HANDLE CCHandle, const CSSM_KEY *PublicKey, const CSSM_WRAP_KEY *WrappedKey, uint32 KeyUsage, uint32 KeyAttr, const SecAsn1Item *KeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR UnwrappedKey, CSSM_DATA_PTR DescriptiveData) { Stop(__func__); }
CSSM_RETURN CSSM_UnwrapKeyP(CSSM_CC_HANDLE CCHandle, const CSSM_KEY *PublicKey, const CSSM_WRAP_KEY *WrappedKey, uint32 KeyUsage, uint32 KeyAttr, const SecAsn1Item *KeyLabel, const CSSM_RESOURCE_CONTROL_CONTEXT *CredAndAclEntry, CSSM_KEY_PTR UnwrappedKey, CSSM_DATA_PTR DescriptiveData, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyData(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount, CSSM_ALGORITHMS DigestAlgorithm, const SecAsn1Item *Signature) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyDataFinal(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *Signature) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyDataInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyDataUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyDevice(CSSM_CSP_HANDLE CSPHandle, const SecAsn1Item *DeviceCert) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyMac(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount, const SecAsn1Item *Mac) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyMacFinal(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *Mac) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyMacInit(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
CSSM_RETURN CSSM_VerifyMacUpdate(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount) { Stop(__func__); }
CSSM_RETURN CSSM_WrapKey(CSSM_CC_HANDLE CCHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *Key, const SecAsn1Item *DescriptiveData, CSSM_WRAP_KEY_PTR WrappedKey) { Stop(__func__); }
CSSM_RETURN CSSM_WrapKeyP(CSSM_CC_HANDLE CCHandle, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *Key, const SecAsn1Item *DescriptiveData, CSSM_WRAP_KEY_PTR WrappedKey, CSSM_PRIVILEGE Privilege) { Stop(__func__); }
CSSM_RETURN MDS_Initialize(const CSSM_GUID *pCallerGuid, const CSSM_MEMORY_FUNCS *pMemoryFunctions, MDS_FUNCS_PTR pDlFunctions, MDS_HANDLE *hMds) { Stop(__func__); }
CSSM_RETURN MDS_Install(MDS_HANDLE MdsHandle) { Stop(__func__); }
CSSM_RETURN MDS_Terminate(MDS_HANDLE MdsHandle) { Stop(__func__); }
CSSM_RETURN MDS_Uninstall(MDS_HANDLE MdsHandle) { Stop(__func__); }
#endif
OSStatus SSLAddDistinguishedName(SSLContextRef _Nonnull context, const void * _Nullable derDN, size_t derDNLen) { Stop(__func__); }
OSStatus SSLCopyCertificateAuthorities(SSLContextRef _Nonnull context, CFArrayRef _Nullable *certificates) { Stop(__func__); }
OSStatus SSLCopyDistinguishedNames(SSLContextRef _Nonnull context, CFArrayRef _Nullable *names) { Stop(__func__); }
OSStatus SSLCopyPeerCertificates(SSLContextRef _Nonnull context, CFArrayRef _Nullable *certs) { Stop(__func__); }
OSStatus SSLCopyRequestedPeerName(SSLContextRef _Nonnull context, char * _Nonnull peerName, size_t * _Nonnull peerNameLen) { Stop(__func__); }
OSStatus SSLCopyRequestedPeerNameLength(SSLContextRef _Nonnull ctx, size_t * _Nonnull peerNameLen) { Stop(__func__); }
OSStatus SSLCopyTrustedRoots(SSLContextRef _Nonnull context, CFArrayRef _Nullable *trustedRoots) { Stop(__func__); }
OSStatus SSLGetAllowsExpiredRoots(SSLContextRef _Nonnull context, Boolean * _Nonnull allowsExpired) { Stop(__func__); }
OSStatus SSLGetClientCertificateState(SSLContextRef _Nonnull context, SSLClientCertificateState * _Nonnull clientState) { Stop(__func__); }
OSStatus SSLGetDatagramWriteSize(SSLContextRef _Nonnull dtlsContext, size_t * _Nonnull bufSize) { Stop(__func__); }
OSStatus SSLGetDiffieHellmanParams(SSLContextRef _Nonnull context, const void * _Nullable * _Nonnull dhParams, size_t * _Nonnull dhParamsLen) { Stop(__func__); }
OSStatus SSLGetMaxDatagramRecordSize(SSLContextRef _Nonnull dtlsContext, size_t * _Nonnull maxSize) { Stop(__func__); }
OSStatus SSLGetPeerID(SSLContextRef _Nonnull context, const void * _Nullable * _Nonnull peerID, size_t * _Nonnull peerIDLen) { Stop(__func__); }
OSStatus SSLGetProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull protocol) { Stop(__func__); }
OSStatus SSLGetProtocolVersionEnabled(SSLContextRef _Nonnull context, SSLProtocol protocol, Boolean * _Nonnull enable) { Stop(__func__); }
OSStatus SSLGetRsaBlinding(SSLContextRef _Nonnull context, Boolean * _Nonnull blinding) { Stop(__func__); }
OSStatus SSLReHandshake(SSLContextRef _Nonnull context) { Stop(__func__); }
OSStatus SSLSetAllowsExpiredRoots(SSLContextRef _Nonnull context, Boolean allowsExpired) { Stop(__func__); }
OSStatus SSLSetCertificateAuthorities(SSLContextRef _Nonnull context, CFTypeRef _Nonnull certificateOrArray, Boolean replaceExisting) { Stop(__func__); }
OSStatus SSLSetClientSideAuthenticate(SSLContextRef _Nonnull context, SSLAuthenticate auth) { Stop(__func__); }
OSStatus SSLSetDatagramHelloCookie(SSLContextRef _Nonnull dtlsContext, const void * _Nullable cookie, size_t cookieLen) { Stop(__func__); }
OSStatus SSLSetDiffieHellmanParams(SSLContextRef _Nonnull context, const void * _Nullable dhParams, size_t dhParamsLen) { Stop(__func__); }
OSStatus SSLSetEncryptionCertificate(SSLContextRef _Nonnull context, CFArrayRef _Nonnull certRefs) { Stop(__func__); }
OSStatus SSLSetError(SSLContextRef _Nonnull context, OSStatus status) { Stop(__func__); }
OSStatus SSLSetMaxDatagramRecordSize(SSLContextRef _Nonnull dtlsContext, size_t maxSize) { Stop(__func__); }
OSStatus SSLSetOCSPResponse(SSLContextRef _Nonnull context, CFDataRef _Nonnull response) { Stop(__func__); }
OSStatus SSLSetProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol version) { Stop(__func__); }
OSStatus SSLSetProtocolVersionEnabled(SSLContextRef _Nonnull context, SSLProtocol protocol, Boolean enable) { Stop(__func__); }
OSStatus SSLSetRsaBlinding(SSLContextRef _Nonnull context, Boolean blinding) { Stop(__func__); }
OSStatus SSLSetSessionConfig(SSLContextRef _Nonnull context, CFStringRef _Nonnull config) { Stop(__func__); }
OSStatus SSLSetSessionTicketsEnabled(SSLContextRef _Nonnull context, Boolean enabled) { Stop(__func__); }
OSStatus SSLSetTrustedRoots(SSLContextRef _Nonnull context, CFArrayRef _Nonnull trustedRoots, Boolean replaceExisting) { Stop(__func__); }
#if TARGET_OS_OSX
CFArrayRef _Nonnull SecACLCopyAuthorizations(SecACLRef _Nonnull acl) { Stop(__func__); }
OSStatus SecACLCopyContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable *applicationList, CFStringRef _Nullable *description, SecKeychainPromptSelector * _Nonnull promptSelector) { Stop(__func__); }
OSStatus SecACLCopySimpleContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable *applicationList, CFStringRef _Nullable *description, CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector) { Stop(__func__); }
OSStatus SecACLCreateFromSimpleContents(SecAccessRef _Nonnull access, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, const CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector, SecACLRef _Nullable *newAcl) { Stop(__func__); }
OSStatus SecACLCreateWithSimpleContents(SecAccessRef _Nonnull access, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, SecKeychainPromptSelector promptSelector, SecACLRef _Nullable *newAcl) { Stop(__func__); }
OSStatus SecACLGetAuthorizations(SecACLRef _Nonnull acl, CSSM_ACL_AUTHORIZATION_TAG * _Nonnull tags, uint32 * _Nonnull tagCount) { Stop(__func__); }
#endif
CFTypeID SecACLGetTypeID(void) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecACLRemove(SecACLRef _Nonnull aclRef) { Stop(__func__); }
OSStatus SecACLSetAuthorizations(SecACLRef _Nonnull acl, CSSM_ACL_AUTHORIZATION_TAG * _Nonnull tags, uint32 tagCount) { Stop(__func__); }
OSStatus SecACLSetContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, SecKeychainPromptSelector promptSelector) { Stop(__func__); }
OSStatus SecACLSetSimpleContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, const CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector) { Stop(__func__); }
OSStatus SecACLUpdateAuthorizations(SecACLRef _Nonnull acl, CFArrayRef _Nonnull authorizations) { Stop(__func__); }
OSStatus SecAccessCopyACLList(SecAccessRef _Nonnull accessRef, CFArrayRef _Nullable *aclList) { Stop(__func__); }
CFArrayRef _Nullable SecAccessCopyMatchingACLList(SecAccessRef _Nonnull accessRef, CFTypeRef _Nonnull authorizationTag) { Stop(__func__); }
OSStatus SecAccessCopyOwnerAndACL(SecAccessRef _Nonnull accessRef, uid_t * _Nullable userId, gid_t * _Nullable groupId, SecAccessOwnerType * _Nullable ownerType, CFArrayRef _Nullable *aclList) { Stop(__func__); }
OSStatus SecAccessCopySelectedACLList(SecAccessRef _Nonnull accessRef, CSSM_ACL_AUTHORIZATION_TAG action, CFArrayRef _Nullable *aclList) { Stop(__func__); }
OSStatus SecAccessCreateFromOwnerAndACL(const CSSM_ACL_OWNER_PROTOTYPE * _Nonnull owner, uint32 aclCount, const CSSM_ACL_ENTRY_INFO * _Nonnull acls, SecAccessRef _Nullable *accessRef) { Stop(__func__); }
SecAccessRef _Nullable SecAccessCreateWithOwnerAndACL(uid_t userId, gid_t groupId, SecAccessOwnerType ownerType, CFArrayRef _Nullable acls, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecAccessGetOwnerAndACL(SecAccessRef _Nonnull accessRef, CSSM_ACL_OWNER_PROTOTYPE_PTR _Nullable * _Nonnull owner, uint32 * _Nonnull aclCount, CSSM_ACL_ENTRY_INFO_PTR _Nullable * _Nonnull acls) { Stop(__func__); }
#endif
void SecAddSharedWebCredential(CFStringRef _Nonnull fqdn, CFStringRef _Nonnull account, CFStringRef _Nullable password, void (^ _Nonnull completionHandler)(CFErrorRef _Nullable)) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecAsn1AllocCopy(SecAsn1CoderRef _Nonnull coder, const void * _Nonnull src, size_t len, SecAsn1Item * _Nonnull dest) { Stop(__func__); }
OSStatus SecAsn1AllocCopyItem(SecAsn1CoderRef _Nonnull coder, const SecAsn1Item * _Nonnull src, SecAsn1Item * _Nonnull dest) { Stop(__func__); }
OSStatus SecAsn1AllocItem(SecAsn1CoderRef _Nonnull coder, SecAsn1Item * _Nonnull item, size_t len) { Stop(__func__); }
OSStatus SecAsn1CoderCreate(SecAsn1CoderRef _Nullable * _Nonnull coder) { Stop(__func__); }
OSStatus SecAsn1CoderRelease(SecAsn1CoderRef _Nonnull coder) { Stop(__func__); }
OSStatus SecAsn1Decode(SecAsn1CoderRef _Nonnull coder, const void * _Nonnull src, size_t len, const SecAsn1Template * _Nonnull templates, void * _Nonnull dest) { Stop(__func__); }
OSStatus SecAsn1DecodeData(SecAsn1CoderRef _Nonnull coder, const SecAsn1Item * _Nonnull src, const SecAsn1Template * _Nonnull templ, void * _Nonnull dest) { Stop(__func__); }
OSStatus SecAsn1EncodeItem(SecAsn1CoderRef _Nonnull coder, const void * _Nonnull src, const SecAsn1Template * _Nonnull templates, SecAsn1Item * _Nonnull dest) { Stop(__func__); }
void * _Nonnull SecAsn1Malloc(SecAsn1CoderRef _Nonnull coder, size_t len) { Stop(__func__); }
bool SecAsn1OidCompare(const SecAsn1Oid * _Nonnull oid1, const SecAsn1Oid * _Nonnull oid2) { Stop(__func__); }
OSStatus SecCertificateAddToKeychain(SecCertificateRef _Nonnull certificate, SecKeychainRef _Nullable keychain) { Stop(__func__); }
OSStatus SecCertificateCopyPreference(CFStringRef _Nonnull name, uint32 keyUsage, SecCertificateRef _Nullable *certificate) { Stop(__func__); }
#endif
SecCertificateRef _Nullable SecCertificateCopyPreferred(CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecCertificateGetAlgorithmID(SecCertificateRef _Nonnull certificate, const SecAsn1AlgId * _Nullable * _Nonnull algid) { Stop(__func__); }
OSStatus SecCertificateGetIssuer(SecCertificateRef _Nonnull certificate, const CSSM_X509_NAME * _Nullable * _Nonnull issuer) { Stop(__func__); }
OSStatus SecCertificateGetType(SecCertificateRef _Nonnull certificate, CSSM_CERT_TYPE * _Nonnull certificateType) { Stop(__func__); }
OSStatus SecCertificateSetPreference(SecCertificateRef _Nonnull certificate, CFStringRef _Nonnull name, uint32 keyUsage, CFDateRef _Nullable date) { Stop(__func__); }
#endif
OSStatus SecCertificateSetPreferred(SecCertificateRef _Nullable certificate, CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) { Stop(__func__); }
OSStatus SecCodeCopyHost(SecCodeRef _Nonnull guest, SecCSFlags flags, SecCodeRef _Nullable *host) { Stop(__func__); }
OSStatus SecCodeCreateWithXPCMessage(xpc_object_t _Nonnull message, SecCSFlags flags, SecCodeRef _Nullable *target) { Stop(__func__); }
OSStatus SecCodeMapMemory(SecStaticCodeRef _Nonnull code, SecCSFlags flags) { Stop(__func__); }
OSStatus SecCodeValidateFileResource(SecStaticCodeRef _Nonnull code, CFStringRef _Nonnull relativePath, CFDataRef _Nonnull fileData, SecCSFlags flags) { Stop(__func__); }
CFStringRef _Nullable SecCreateSharedWebCredentialPassword(void) { Stop(__func__); }
#if TARGET_OS_OSX
SecTransformRef _Nullable SecDecodeTransformCreate(CFTypeRef _Nonnull DecodeType, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecTransformRef _Nonnull SecDecryptTransformCreate(SecKeyRef _Nonnull keyRef, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#endif
CFTypeID SecDecryptTransformGetTypeID(void) { Stop(__func__); }
#if TARGET_OS_OSX
SecTransformRef _Nonnull SecDigestTransformCreate(CFTypeRef _Nullable digestType, CFIndex digestLength, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#endif
CFTypeID SecDigestTransformGetTypeID(void) { Stop(__func__); }
#if TARGET_OS_OSX
SecTransformRef _Nullable SecEncodeTransformCreate(CFTypeRef _Nonnull encodeType, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecTransformRef _Nonnull SecEncryptTransformCreate(SecKeyRef _Nonnull keyRef, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#endif
CFTypeID SecEncryptTransformGetTypeID(void) { Stop(__func__); }
CFTypeID SecGroupTransformGetTypeID(void) { Stop(__func__); }
OSStatus SecHostCreateGuest(SecGuestRef host, uint32_t status, CFURLRef _Nonnull path, CFDictionaryRef _Nullable attributes, SecCSFlags flags, SecGuestRef * _Nonnull newGuest) { Stop(__func__); }
OSStatus SecHostRemoveGuest(SecGuestRef host, SecGuestRef guest, SecCSFlags flags) { Stop(__func__); }
OSStatus SecHostSelectGuest(SecGuestRef guestRef, SecCSFlags flags) { Stop(__func__); }
OSStatus SecHostSelectedGuest(SecCSFlags flags, SecGuestRef * _Nonnull guestRef) { Stop(__func__); }
OSStatus SecHostSetGuestStatus(SecGuestRef guestRef, uint32_t status, CFDictionaryRef _Nullable attributes, SecCSFlags flags) { Stop(__func__); }
OSStatus SecHostSetHostingPort(mach_port_t hostingPort, SecCSFlags flags) { Stop(__func__); }
OSStatus SecIdentityCopySystemIdentity(CFStringRef _Nonnull domain, SecIdentityRef _Nullable *idRef, CFStringRef _Nullable *actualDomain) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecIdentitySetPreference(SecIdentityRef _Nonnull identity, CFStringRef _Nonnull name, CSSM_KEYUSE keyUsage) { Stop(__func__); }
#endif
OSStatus SecIdentitySetPreferred(SecIdentityRef _Nullable identity, CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) { Stop(__func__); }
OSStatus SecIdentitySetSystemIdentity(CFStringRef _Nonnull domain, SecIdentityRef _Nullable idRef) { Stop(__func__); }
OSStatus SecItemExport(CFTypeRef _Nonnull secItemOrArray, SecExternalFormat outputFormat, SecItemImportExportFlags flags, const SecItemImportExportKeyParameters * _Nullable keyParams, CFDataRef _Nullable *exportedData) { Stop(__func__); }
OSStatus SecItemImport(CFDataRef _Nonnull importedData, CFStringRef _Nullable fileNameOrExtension, SecExternalFormat * _Nullable inputFormat, SecExternalItemType * _Nullable itemType, SecItemImportExportFlags flags, const SecItemImportExportKeyParameters * _Nullable keyParams, SecKeychainRef _Nullable importKeychain, CFArrayRef _Nullable *outItems) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecKeyCreatePair(SecKeychainRef _Nullable keychainRef, CSSM_ALGORITHMS algorithm, uint32 keySizeInBits, CSSM_CC_HANDLE contextHandle, CSSM_KEYUSE publicKeyUsage, uint32 publicKeyAttr, CSSM_KEYUSE privateKeyUsage, uint32 privateKeyAttr, SecAccessRef _Nullable initialAccess, SecKeyRef _Nullable *publicKey, SecKeyRef _Nullable *privateKey) { Stop(__func__); }
#endif
SecKeyRef SecKeyDeriveFromPassword(CFStringRef _Nonnull password, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecKeyGenerate(SecKeychainRef _Nullable keychainRef, CSSM_ALGORITHMS algorithm, uint32 keySizeInBits, CSSM_CC_HANDLE contextHandle, CSSM_KEYUSE keyUsage, uint32 keyAttr, SecAccessRef _Nullable initialAccess, SecKeyRef _Nullable *keyRef) { Stop(__func__); }
#endif
void SecKeyGeneratePairAsync(CFDictionaryRef _Nonnull parameters, dispatch_queue_t _Nonnull deliveryQueue, SecKeyGeneratePairBlock _Nonnull result) { Stop(__func__); }
SecKeyRef SecKeyGenerateSymmetric(CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecKeyRef _Nullable SecKeyUnwrapSymmetric(CFDataRef _Nullable * _Nonnull keyToUnwrap, SecKeyRef _Nonnull unwrappingKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecKeyWrapSymmetric(SecKeyRef _Nonnull keyToWrap, SecKeyRef _Nonnull wrappingKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecKeychainAttributeInfoForItemID(SecKeychainRef _Nullable keychain, UInt32 itemID, SecKeychainAttributeInfo * _Nullable * _Nonnull info) { Stop(__func__); }
OSStatus SecKeychainCopyAccess(SecKeychainRef _Nullable keychain, SecAccessRef _Nullable *access) { Stop(__func__); }
OSStatus SecKeychainCopyDomainDefault(SecPreferencesDomain domain, SecKeychainRef _Nullable *keychain) { Stop(__func__); }
OSStatus SecKeychainCopyDomainSearchList(SecPreferencesDomain domain, CFArrayRef _Nullable *searchList) { Stop(__func__); }
OSStatus SecKeychainCopySettings(SecKeychainRef _Nullable keychain, SecKeychainSettings * _Nonnull outSettings) { Stop(__func__); }
OSStatus SecKeychainCreate(const char * _Nonnull pathName, UInt32 passwordLength, const void * _Nullable password, Boolean promptUser, SecAccessRef _Nullable initialAccess, SecKeychainRef _Nullable *keychain) { Stop(__func__); }
OSStatus SecKeychainDelete(SecKeychainRef _Nullable keychainOrArray) { Stop(__func__); }
OSStatus SecKeychainFreeAttributeInfo(SecKeychainAttributeInfo * _Nonnull info) { Stop(__func__); }
OSStatus SecKeychainGetCSPHandle(SecKeychainRef _Nullable keychain, CSSM_CSP_HANDLE * _Nonnull cspHandle) { Stop(__func__); }
OSStatus SecKeychainGetDLDBHandle(SecKeychainRef _Nullable keychain, CSSM_DL_DB_HANDLE * _Nonnull dldbHandle) { Stop(__func__); }
OSStatus SecKeychainGetPreferenceDomain(SecPreferencesDomain * _Nonnull domain) { Stop(__func__); }
#endif
OSStatus SecKeychainGetVersion(UInt32 * _Nonnull returnVers) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecKeychainItemCopyAccess(SecKeychainItemRef _Nonnull itemRef, SecAccessRef _Nullable *access) { Stop(__func__); }
OSStatus SecKeychainItemCreateCopy(SecKeychainItemRef _Nonnull itemRef, SecKeychainRef _Nullable destKeychainRef, SecAccessRef _Nullable initialAccess, SecKeychainItemRef _Nullable *itemCopy) { Stop(__func__); }
OSStatus SecKeychainItemExport(CFTypeRef _Nonnull keychainItemOrArray, SecExternalFormat outputFormat, SecItemImportExportFlags flags, const SecKeyImportExportParameters * _Nullable keyParams, CFDataRef _Nullable *exportedData) { Stop(__func__); }
OSStatus SecKeychainItemGetDLDBHandle(SecKeychainItemRef _Nonnull keyItemRef, CSSM_DL_DB_HANDLE * _Nonnull dldbHandle) { Stop(__func__); }
OSStatus SecKeychainItemGetUniqueRecordID(SecKeychainItemRef _Nonnull itemRef, const CSSM_DB_UNIQUE_RECORD * _Nullable * _Nonnull uniqueRecordID) { Stop(__func__); }
OSStatus SecKeychainItemImport(CFDataRef _Nonnull importedData, CFStringRef _Nullable fileNameOrExtension, SecExternalFormat * _Nullable inputFormat, SecExternalItemType * _Nullable itemType, SecItemImportExportFlags flags, const SecKeyImportExportParameters * _Nullable keyParams, SecKeychainRef _Nullable importKeychain, CFArrayRef _Nullable *outItems) { Stop(__func__); }
OSStatus SecKeychainItemSetAccess(SecKeychainItemRef _Nonnull itemRef, SecAccessRef _Nonnull access) { Stop(__func__); }
OSStatus SecKeychainLock(SecKeychainRef _Nullable keychain) { Stop(__func__); }
#endif
OSStatus SecKeychainLockAll(void) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecKeychainSetAccess(SecKeychainRef _Nullable keychain, SecAccessRef _Nonnull access) { Stop(__func__); }
OSStatus SecKeychainSetDomainDefault(SecPreferencesDomain domain, SecKeychainRef _Nullable keychain) { Stop(__func__); }
OSStatus SecKeychainSetDomainSearchList(SecPreferencesDomain domain, CFArrayRef _Nonnull searchList) { Stop(__func__); }
OSStatus SecKeychainSetPreferenceDomain(SecPreferencesDomain domain) { Stop(__func__); }
#endif
OSStatus SecKeychainSetSearchList(CFArrayRef _Nonnull searchList) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecKeychainSetSettings(SecKeychainRef _Nullable keychain, const SecKeychainSettings * _Nonnull newSettings) { Stop(__func__); }
OSStatus SecKeychainUnlock(SecKeychainRef _Nullable keychain, UInt32 passwordLength, const void * _Nullable password, Boolean usePassword) { Stop(__func__); }
#endif
SecPolicyRef _Nullable SecPolicyCreateWithOID(CFTypeRef _Nonnull policyOID) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecPolicyGetOID(SecPolicyRef _Nonnull policyRef, SecAsn1Oid * _Nonnull oid) { Stop(__func__); }
OSStatus SecPolicyGetTPHandle(SecPolicyRef _Nonnull policyRef, CSSM_TP_HANDLE * _Nonnull tpHandle) { Stop(__func__); }
OSStatus SecPolicyGetValue(SecPolicyRef _Nonnull policyRef, SecAsn1Item * _Nonnull value) { Stop(__func__); }
#endif
OSStatus SecPolicySetProperties(SecPolicyRef _Nonnull policyRef, CFDictionaryRef _Nonnull properties) { Stop(__func__); }
void SecRequestSharedWebCredential(CFStringRef _Nullable fqdn, CFStringRef _Nullable account, void (^ _Nonnull completionHandler)(CFArrayRef _Nullable, CFErrorRef _Nullable)) { Stop(__func__); }
#if TARGET_OS_OSX
SecTransformRef _Nullable SecSignTransformCreate(SecKeyRef _Nonnull key, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#endif
OSStatus SecStaticCodeCreateWithPathAndAttributes(CFURLRef _Nonnull path, SecCSFlags flags, CFDictionaryRef _Nonnull attributes, SecStaticCodeRef _Nullable *staticCode) { Stop(__func__); }
SecTaskRef _Nullable SecTaskCreateWithAuditToken(CFAllocatorRef _Nullable allocator, audit_token_t token) { Stop(__func__); }
#if TARGET_OS_OSX
CFTypeRef _Nullable SecTranformCustomGetAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, SecTransformMetaAttributeType type) { Stop(__func__); }
SecGroupTransformRef _Nullable SecTransformConnectTransforms(SecTransformRef _Nonnull sourceTransformRef, CFStringRef _Nonnull sourceAttributeName, SecTransformRef _Nonnull destinationTransformRef, CFStringRef _Nonnull destinationAttributeName, SecGroupTransformRef _Nonnull group, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDictionaryRef _Nonnull SecTransformCopyExternalRepresentation(SecTransformRef _Nonnull transformRef) { Stop(__func__); }
SecTransformRef _Nullable SecTransformCreate(CFStringRef _Nonnull name, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecTransformRef _Nullable SecTransformCreateFromExternalRepresentation(CFDictionaryRef _Nonnull dictionary, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecGroupTransformRef _Nonnull SecTransformCreateGroupTransform(void) { Stop(__func__); }
SecTransformRef _Nonnull SecTransformCreateReadTransformWithReadStream(CFReadStreamRef _Nonnull inputStream) { Stop(__func__); }
CFTypeRef _Nullable SecTransformCustomSetAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, SecTransformMetaAttributeType type, CFTypeRef _Nullable value) { Stop(__func__); }
CFTypeRef _Nonnull SecTransformExecute(SecTransformRef _Nonnull transformRef, CFErrorRef _Nullable * _Nullable errorRef) { Stop(__func__); }
void SecTransformExecuteAsync(SecTransformRef _Nonnull transformRef, dispatch_queue_t _Nonnull deliveryQueue, SecMessageBlock _Nonnull deliveryBlock) { Stop(__func__); }
SecTransformRef _Nullable SecTransformFindByName(SecGroupTransformRef _Nonnull transform, CFStringRef _Nonnull name) { Stop(__func__); }
CFTypeRef _Nullable SecTransformGetAttribute(SecTransformRef _Nonnull transformRef, CFStringRef _Nonnull key) { Stop(__func__); }
#endif
CFTypeID SecTransformGetTypeID(void) { Stop(__func__); }
CFTypeRef _Nonnull SecTransformNoData(void) { Stop(__func__); }
#if TARGET_OS_OSX
CFTypeRef _Nullable SecTransformPushbackAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, CFTypeRef _Nonnull value) { Stop(__func__); }
Boolean SecTransformRegister(CFStringRef _Nonnull uniqueName, SecTransformCreateFP _Nonnull createTransformFunction, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
Boolean SecTransformSetAttribute(SecTransformRef _Nonnull transformRef, CFStringRef _Nonnull key, CFTypeRef _Nonnull value, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFErrorRef _Nullable SecTransformSetAttributeAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformStringOrAttributeRef _Nullable attribute, SecTransformAttributeActionBlock _Nonnull newAction) { Stop(__func__); }
CFErrorRef _Nullable SecTransformSetDataAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformDataBlock _Nonnull newAction) { Stop(__func__); }
CFErrorRef _Nullable SecTransformSetTransformAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformActionBlock _Nonnull newAction) { Stop(__func__); }
#endif
CFArrayRef _Nullable SecTrustCopyProperties(SecTrustRef _Nonnull trust) { Stop(__func__); }
SecTrustRef SecTrustCreateAndVerifyQWACTLSBinding(CFDataRef _Nonnull bindingData, SecTrustRef _Nonnull tlsTrust, CFErrorRef _Nullable *error) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecTrustGetCssmResult(SecTrustRef _Nonnull trust, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR _Nullable * _Nonnull result) { Stop(__func__); }
OSStatus SecTrustGetTPHandle(SecTrustRef _Nonnull trust, CSSM_TP_HANDLE * _Nonnull handle) { Stop(__func__); }
OSStatus SecTrustSettingsCopyModificationDate(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, CFDateRef _Nullable *modificationDate) { Stop(__func__); }
OSStatus SecTrustSettingsCreateExternalRepresentation(SecTrustSettingsDomain domain, CFDataRef _Nullable *trustSettings) { Stop(__func__); }
OSStatus SecTrustSettingsImportExternalRepresentation(SecTrustSettingsDomain domain, CFDataRef _Nonnull trustSettings) { Stop(__func__); }
OSStatus SecTrustSettingsRemoveTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain) { Stop(__func__); }
OSStatus SecTrustSettingsSetTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, CFTypeRef _Nullable trustSettingsDictOrArray) { Stop(__func__); }
SecTransformRef _Nullable SecVerifyTransformCreate(SecKeyRef _Nonnull key, CFDataRef _Nullable signature, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecureDownloadCopyCreationDate(SecureDownloadRef downloadRef, CFDateRef *date) { Stop(__func__); }
OSStatus SecureDownloadCopyName(SecureDownloadRef downloadRef, CFStringRef *name) { Stop(__func__); }
#endif
OSStatus SecureDownloadCopyTicketLocation(CFURLRef url, CFURLRef *ticketLocation) { Stop(__func__); }
#if TARGET_OS_OSX
OSStatus SecureDownloadCopyURLs(SecureDownloadRef downloadRef, CFArrayRef *urls) { Stop(__func__); }
OSStatus SecureDownloadCreateWithTicket(CFDataRef ticket, SecureDownloadTrustSetupCallback setup, void *setupContext, SecureDownloadTrustEvaluateCallback evaluate, void *evaluateContext, SecureDownloadRef *downloadRef) { Stop(__func__); }
OSStatus SecureDownloadFinished(SecureDownloadRef downloadRef) { Stop(__func__); }
OSStatus SecureDownloadGetDownloadSize(SecureDownloadRef downloadRef, SInt64 *downloadSize) { Stop(__func__); }
OSStatus SecureDownloadRelease(SecureDownloadRef downloadRef) { Stop(__func__); }
OSStatus SecureDownloadUpdateWithData(SecureDownloadRef downloadRef, CFDataRef data) { Stop(__func__); }
#endif
OSStatus SessionCreate(SessionCreationFlags flags, SessionAttributeBits attributes) { Stop(__func__); }
#if TARGET_OS_OSX
const SecAsn1Oid *cssmAlgToOid(CSSM_ALGORITHMS algId) { Stop(__func__); }
bool cssmOidToAlg(const SecAsn1Oid *oid, CSSM_ALGORITHMS *alg) { Stop(__func__); }
void cssmPerror(const char *how, CSSM_RETURN error) { Stop(__func__); }
#endif
