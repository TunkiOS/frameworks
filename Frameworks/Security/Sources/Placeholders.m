// Placeholder bodies for what Security declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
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

OSStatus AuthorizationCopyInfo(AuthorizationRef _Nonnull authorization, AuthorizationString _Nullable tag, AuthorizationItemSet * _Nullable * _Nonnull info) { Stop(__func__); }
OSStatus AuthorizationCopyPrivilegedReference(AuthorizationRef _Nullable * _Nonnull authorization, AuthorizationFlags flags) { Stop(__func__); }
OSStatus AuthorizationCopyRights(AuthorizationRef _Nonnull authorization, const AuthorizationRights * _Nonnull rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationRights * _Nullable * _Nullable authorizedRights) { Stop(__func__); }
void AuthorizationCopyRightsAsync(AuthorizationRef _Nonnull authorization, const AuthorizationRights * _Nonnull rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationAsyncCallback _Nonnull callbackBlock) { Stop(__func__); }
OSStatus AuthorizationCreate(const AuthorizationRights * _Nullable rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationRef _Nullable * _Nullable authorization) { Stop(__func__); }
OSStatus AuthorizationCreateFromExternalForm(const AuthorizationExternalForm * _Nonnull extForm, AuthorizationRef _Nullable * _Nonnull authorization) { Stop(__func__); }
OSStatus AuthorizationExecuteWithPrivileges(AuthorizationRef _Nonnull authorization, const char * _Nonnull pathToTool, AuthorizationFlags options, char *const _Nonnull * _Nonnull arguments, FILE * _Nullable * _Nullable communicationsPipe) { Stop(__func__); }
OSStatus AuthorizationFree(AuthorizationRef _Nonnull authorization, AuthorizationFlags flags) { Stop(__func__); }
OSStatus AuthorizationFreeItemSet(AuthorizationItemSet * _Nonnull set) { Stop(__func__); }
OSStatus AuthorizationMakeExternalForm(AuthorizationRef _Nonnull authorization, AuthorizationExternalForm * _Nonnull extForm) { Stop(__func__); }
OSStatus AuthorizationRightGet(const char * _Nonnull rightName, CFDictionaryRef _Nullable *rightDefinition) { Stop(__func__); }
OSStatus AuthorizationRightRemove(AuthorizationRef _Nonnull authRef, const char * _Nonnull rightName) { Stop(__func__); }
OSStatus AuthorizationRightSet(AuthorizationRef _Nonnull authRef, const char * _Nonnull rightName, CFTypeRef _Nonnull rightDefinition, CFStringRef _Nullable descriptionKey, CFBundleRef _Nullable bundle, CFStringRef _Nullable localeTableName) { Stop(__func__); }
OSStatus CMSDecoderCopyAllCerts(CMSDecoderRef _Nonnull cmsDecoder, CFArrayRef _Nullable *certsOut) { Stop(__func__); }
OSStatus CMSDecoderCopyContent(CMSDecoderRef _Nonnull cmsDecoder, CFDataRef _Nullable *contentOut) { Stop(__func__); }
OSStatus CMSDecoderCopyDetachedContent(CMSDecoderRef _Nonnull cmsDecoder, CFDataRef _Nullable *detachedContentOut) { Stop(__func__); }
OSStatus CMSDecoderCopyEncapsulatedContentType(CMSDecoderRef _Nonnull cmsDecoder, CFDataRef _Nullable *eContentTypeOut) { Stop(__func__); }
OSStatus CMSDecoderCopySignerCert(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, SecCertificateRef _Nullable *signerCertOut) { Stop(__func__); }
OSStatus CMSDecoderCopySignerEmailAddress(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFStringRef _Nullable *signerEmailAddressOut) { Stop(__func__); }
OSStatus CMSDecoderCopySignerSigningTime(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull signingTime) { Stop(__func__); }
OSStatus CMSDecoderCopySignerStatus(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFTypeRef _Nonnull policyOrArray, Boolean evaluateSecTrust, CMSSignerStatus * _Nullable signerStatusOut, SecTrustRef _Nullable *secTrustOut, OSStatus * _Nullable certVerifyResultCodeOut) { Stop(__func__); }
OSStatus CMSDecoderCopySignerTimestamp(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) { Stop(__func__); }
OSStatus CMSDecoderCopySignerTimestampCertificates(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFArrayRef _Nullable *certificateRefs) { Stop(__func__); }
OSStatus CMSDecoderCopySignerTimestampWithPolicy(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nullable timeStampPolicy, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) { Stop(__func__); }
OSStatus CMSDecoderCreate(CMSDecoderRef _Nullable *cmsDecoderOut) { Stop(__func__); }
OSStatus CMSDecoderFinalizeMessage(CMSDecoderRef _Nonnull cmsDecoder) { Stop(__func__); }
OSStatus CMSDecoderGetNumSigners(CMSDecoderRef _Nonnull cmsDecoder, size_t * _Nonnull numSignersOut) { Stop(__func__); }
CFTypeID CMSDecoderGetTypeID(void) { Stop(__func__); }
OSStatus CMSDecoderIsContentEncrypted(CMSDecoderRef _Nonnull cmsDecoder, Boolean * _Nonnull isEncryptedOut) { Stop(__func__); }
OSStatus CMSDecoderSetDetachedContent(CMSDecoderRef _Nonnull cmsDecoder, CFDataRef _Nonnull detachedContent) { Stop(__func__); }
OSStatus CMSDecoderSetSearchKeychain(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nonnull keychainOrArray) { Stop(__func__); }
OSStatus CMSDecoderUpdateMessage(CMSDecoderRef _Nonnull cmsDecoder, const void * _Nonnull msgBytes, size_t msgBytesLen) { Stop(__func__); }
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
CFTypeID CMSEncoderGetTypeID(void) { Stop(__func__); }
OSStatus CMSEncoderSetCertificateChainMode(CMSEncoderRef _Nonnull cmsEncoder, CMSCertificateChainMode chainMode) { Stop(__func__); }
OSStatus CMSEncoderSetEncapsulatedContentType(CMSEncoderRef _Nonnull cmsEncoder, const SecAsn1Oid * _Nonnull eContentType) { Stop(__func__); }
OSStatus CMSEncoderSetEncapsulatedContentTypeOID(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull eContentTypeOID) { Stop(__func__); }
OSStatus CMSEncoderSetHasDetachedContent(CMSEncoderRef _Nonnull cmsEncoder, Boolean detachedContent) { Stop(__func__); }
OSStatus CMSEncoderSetSignerAlgorithm(CMSEncoderRef _Nonnull cmsEncoder, CFStringRef _Nonnull digestAlgorithm) { Stop(__func__); }
OSStatus CMSEncoderUpdateContent(CMSEncoderRef _Nonnull cmsEncoder, const void * _Nonnull content, size_t contentLen) { Stop(__func__); }
CSSM_RETURN CSSM_AC_AuthCompute(CSSM_AC_HANDLE ACHandle, const CSSM_TUPLEGROUP *BaseAuthorizations, const CSSM_TUPLEGROUP *Credentials, uint32 NumberOfRequestors, const CSSM_LIST *Requestors, const CSSM_LIST *RequestedAuthorizationPeriod, const CSSM_LIST *RequestedAuthorization, CSSM_TUPLEGROUP_PTR AuthorizationResult) { Stop(__func__); }
CSSM_RETURN CSSM_AC_PassThrough(CSSM_AC_HANDLE ACHandle, CSSM_TP_HANDLE TPHandle, CSSM_CL_HANDLE CLHandle, CSSM_CC_HANDLE CCHandle, const CSSM_DL_DB_LIST *DBList, uint32 PassThroughId, const void *InputParams, void **OutputParams) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertAbortCache(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE CertHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertAbortQuery(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE ResultsHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertCache(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, CSSM_HANDLE_PTR CertHandle) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertCreateTemplate(CSSM_CL_HANDLE CLHandle, uint32 NumberOfFields, const CSSM_FIELD *CertFields, CSSM_DATA_PTR CertTemplate) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertDescribeFormat(CSSM_CL_HANDLE CLHandle, uint32 *NumberOfFields, CSSM_OID_PTR *OidList) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetAllFields(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *Cert, uint32 *NumberOfFields, CSSM_FIELD_PTR *CertFields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetAllTemplateFields(CSSM_CL_HANDLE CLHandle, const SecAsn1Item *CertTemplate, uint32 *NumberOfFields, CSSM_FIELD_PTR *CertFields) { Stop(__func__); }
CSSM_RETURN CSSM_CL_CertGetFirstCachedFieldValue(CSSM_CL_HANDLE CLHandle, CSSM_HANDLE CertHandle, const SecAsn1Oid *CertField, CSSM_HANDLE_PTR ResultsHandle, uint32 *NumberOfMatchedFields, CSSM_DATA_PTR *Value) { Stop(__func__); }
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
CSSM_RETURN CSSM_CL_FreeFieldValue(CSSM_CL_HANDLE CLHandle, const SecAsn1Oid *CertOrCrlOid, CSSM_DATA_PTR Value) { Stop(__func__); }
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
CSSM_RETURN CSSM_CSP_CreateSignatureContext(CSSM_CSP_HANDLE CSPHandle, CSSM_ALGORITHMS AlgorithmID, const CSSM_ACCESS_CREDENTIALS *AccessCred, const CSSM_KEY *Key, CSSM_CC_HANDLE *NewContextHandle) { Stop(__func__); }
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
CSSM_RETURN CSSM_DeleteContext(CSSM_CC_HANDLE CCHandle) { Stop(__func__); }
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
CSSM_RETURN CSSM_SignData(CSSM_CC_HANDLE CCHandle, const SecAsn1Item *DataBufs, uint32 DataBufCount, CSSM_ALGORITHMS DigestAlgorithm, CSSM_DATA_PTR Signature) { Stop(__func__); }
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
CSSM_RETURN CSSM_UpdateContextAttributes(CSSM_CC_HANDLE CCHandle, uint32 NumberOfAttributes, const CSSM_CONTEXT_ATTRIBUTE *ContextAttributes) { Stop(__func__); }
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
OSStatus SSLAddDistinguishedName(SSLContextRef _Nonnull context, const void * _Nullable derDN, size_t derDNLen) { Stop(__func__); }
OSStatus SSLClose(SSLContextRef _Nonnull context) { Stop(__func__); }
CFTypeID SSLContextGetTypeID(void) { Stop(__func__); }
OSStatus SSLCopyALPNProtocols(SSLContextRef _Nonnull context, CFArrayRef _Nullable * _Nonnull protocols) { Stop(__func__); }
OSStatus SSLCopyCertificateAuthorities(SSLContextRef _Nonnull context, CFArrayRef _Nullable *certificates) { Stop(__func__); }
OSStatus SSLCopyDistinguishedNames(SSLContextRef _Nonnull context, CFArrayRef _Nullable *names) { Stop(__func__); }
OSStatus SSLCopyPeerCertificates(SSLContextRef _Nonnull context, CFArrayRef _Nullable *certs) { Stop(__func__); }
OSStatus SSLCopyPeerTrust(SSLContextRef _Nonnull context, SecTrustRef _Nullable *trust) { Stop(__func__); }
OSStatus SSLCopyRequestedPeerName(SSLContextRef _Nonnull context, char * _Nonnull peerName, size_t * _Nonnull peerNameLen) { Stop(__func__); }
OSStatus SSLCopyRequestedPeerNameLength(SSLContextRef _Nonnull ctx, size_t * _Nonnull peerNameLen) { Stop(__func__); }
OSStatus SSLCopyTrustedRoots(SSLContextRef _Nonnull context, CFArrayRef _Nullable *trustedRoots) { Stop(__func__); }
SSLContextRef _Nullable SSLCreateContext(CFAllocatorRef _Nullable alloc, SSLProtocolSide protocolSide, SSLConnectionType connectionType) { Stop(__func__); }
OSStatus SSLDisposeContext(SSLContextRef _Nonnull context) { Stop(__func__); }
OSStatus SSLGetAllowsAnyRoot(SSLContextRef _Nonnull context, Boolean * _Nonnull anyRoot) { Stop(__func__); }
OSStatus SSLGetAllowsExpiredCerts(SSLContextRef _Nonnull context, Boolean * _Nonnull allowsExpired) { Stop(__func__); }
OSStatus SSLGetAllowsExpiredRoots(SSLContextRef _Nonnull context, Boolean * _Nonnull allowsExpired) { Stop(__func__); }
OSStatus SSLGetBufferedReadSize(SSLContextRef _Nonnull context, size_t * _Nonnull bufferSize) { Stop(__func__); }
OSStatus SSLGetClientCertificateState(SSLContextRef _Nonnull context, SSLClientCertificateState * _Nonnull clientState) { Stop(__func__); }
OSStatus SSLGetConnection(SSLContextRef _Nonnull context, SSLConnectionRef _Nullable *connection) { Stop(__func__); }
OSStatus SSLGetDatagramWriteSize(SSLContextRef _Nonnull dtlsContext, size_t * _Nonnull bufSize) { Stop(__func__); }
OSStatus SSLGetDiffieHellmanParams(SSLContextRef _Nonnull context, const void * _Nullable * _Nonnull dhParams, size_t * _Nonnull dhParamsLen) { Stop(__func__); }
OSStatus SSLGetEnableCertVerify(SSLContextRef _Nonnull context, Boolean * _Nonnull enableVerify) { Stop(__func__); }
OSStatus SSLGetEnabledCiphers(SSLContextRef _Nonnull context, SSLCipherSuite * _Nonnull ciphers, size_t * _Nonnull numCiphers) { Stop(__func__); }
OSStatus SSLGetMaxDatagramRecordSize(SSLContextRef _Nonnull dtlsContext, size_t * _Nonnull maxSize) { Stop(__func__); }
OSStatus SSLGetNegotiatedCipher(SSLContextRef _Nonnull context, SSLCipherSuite * _Nonnull cipherSuite) { Stop(__func__); }
OSStatus SSLGetNegotiatedProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull protocol) { Stop(__func__); }
OSStatus SSLGetNumberEnabledCiphers(SSLContextRef _Nonnull context, size_t * _Nonnull numCiphers) { Stop(__func__); }
OSStatus SSLGetNumberSupportedCiphers(SSLContextRef _Nonnull context, size_t * _Nonnull numCiphers) { Stop(__func__); }
OSStatus SSLGetPeerDomainName(SSLContextRef _Nonnull context, char * _Nonnull peerName, size_t * _Nonnull peerNameLen) { Stop(__func__); }
OSStatus SSLGetPeerDomainNameLength(SSLContextRef _Nonnull context, size_t * _Nonnull peerNameLen) { Stop(__func__); }
OSStatus SSLGetPeerID(SSLContextRef _Nonnull context, const void * _Nullable * _Nonnull peerID, size_t * _Nonnull peerIDLen) { Stop(__func__); }
OSStatus SSLGetProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull protocol) { Stop(__func__); }
OSStatus SSLGetProtocolVersionEnabled(SSLContextRef _Nonnull context, SSLProtocol protocol, Boolean * _Nonnull enable) { Stop(__func__); }
OSStatus SSLGetProtocolVersionMax(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull maxVersion) { Stop(__func__); }
OSStatus SSLGetProtocolVersionMin(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull minVersion) { Stop(__func__); }
OSStatus SSLGetRsaBlinding(SSLContextRef _Nonnull context, Boolean * _Nonnull blinding) { Stop(__func__); }
OSStatus SSLGetSessionOption(SSLContextRef _Nonnull context, SSLSessionOption option, Boolean * _Nonnull value) { Stop(__func__); }
OSStatus SSLGetSessionState(SSLContextRef _Nonnull context, SSLSessionState * _Nonnull state) { Stop(__func__); }
OSStatus SSLGetSupportedCiphers(SSLContextRef _Nonnull context, SSLCipherSuite * _Nonnull ciphers, size_t * _Nonnull numCiphers) { Stop(__func__); }
OSStatus SSLHandshake(SSLContextRef _Nonnull context) { Stop(__func__); }
OSStatus SSLNewContext(Boolean isServer, SSLContextRef _Nullable *contextPtr) { Stop(__func__); }
OSStatus SSLReHandshake(SSLContextRef _Nonnull context) { Stop(__func__); }
OSStatus SSLRead(SSLContextRef _Nonnull context, void * _Nonnull data, size_t dataLength, size_t * _Nonnull processed) { Stop(__func__); }
OSStatus SSLSetALPNProtocols(SSLContextRef _Nonnull context, CFArrayRef _Nonnull protocols) { Stop(__func__); }
OSStatus SSLSetAllowsAnyRoot(SSLContextRef _Nonnull context, Boolean anyRoot) { Stop(__func__); }
OSStatus SSLSetAllowsExpiredCerts(SSLContextRef _Nonnull context, Boolean allowsExpired) { Stop(__func__); }
OSStatus SSLSetAllowsExpiredRoots(SSLContextRef _Nonnull context, Boolean allowsExpired) { Stop(__func__); }
OSStatus SSLSetCertificate(SSLContextRef _Nonnull context, CFArrayRef _Nullable certRefs) { Stop(__func__); }
OSStatus SSLSetCertificateAuthorities(SSLContextRef _Nonnull context, CFTypeRef _Nonnull certificateOrArray, Boolean replaceExisting) { Stop(__func__); }
OSStatus SSLSetClientSideAuthenticate(SSLContextRef _Nonnull context, SSLAuthenticate auth) { Stop(__func__); }
OSStatus SSLSetConnection(SSLContextRef _Nonnull context, SSLConnectionRef _Nullable connection) { Stop(__func__); }
OSStatus SSLSetDatagramHelloCookie(SSLContextRef _Nonnull dtlsContext, const void * _Nullable cookie, size_t cookieLen) { Stop(__func__); }
OSStatus SSLSetDiffieHellmanParams(SSLContextRef _Nonnull context, const void * _Nullable dhParams, size_t dhParamsLen) { Stop(__func__); }
OSStatus SSLSetEnableCertVerify(SSLContextRef _Nonnull context, Boolean enableVerify) { Stop(__func__); }
OSStatus SSLSetEnabledCiphers(SSLContextRef _Nonnull context, const SSLCipherSuite * _Nonnull ciphers, size_t numCiphers) { Stop(__func__); }
OSStatus SSLSetEncryptionCertificate(SSLContextRef _Nonnull context, CFArrayRef _Nonnull certRefs) { Stop(__func__); }
OSStatus SSLSetError(SSLContextRef _Nonnull context, OSStatus status) { Stop(__func__); }
OSStatus SSLSetIOFuncs(SSLContextRef _Nonnull context, SSLReadFunc _Nonnull readFunc, SSLWriteFunc _Nonnull writeFunc) { Stop(__func__); }
OSStatus SSLSetMaxDatagramRecordSize(SSLContextRef _Nonnull dtlsContext, size_t maxSize) { Stop(__func__); }
OSStatus SSLSetOCSPResponse(SSLContextRef _Nonnull context, CFDataRef _Nonnull response) { Stop(__func__); }
OSStatus SSLSetPeerDomainName(SSLContextRef _Nonnull context, const char * _Nullable peerName, size_t peerNameLen) { Stop(__func__); }
OSStatus SSLSetPeerID(SSLContextRef _Nonnull context, const void * _Nullable peerID, size_t peerIDLen) { Stop(__func__); }
OSStatus SSLSetProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol version) { Stop(__func__); }
OSStatus SSLSetProtocolVersionEnabled(SSLContextRef _Nonnull context, SSLProtocol protocol, Boolean enable) { Stop(__func__); }
OSStatus SSLSetProtocolVersionMax(SSLContextRef _Nonnull context, SSLProtocol maxVersion) { Stop(__func__); }
OSStatus SSLSetProtocolVersionMin(SSLContextRef _Nonnull context, SSLProtocol minVersion) { Stop(__func__); }
OSStatus SSLSetRsaBlinding(SSLContextRef _Nonnull context, Boolean blinding) { Stop(__func__); }
OSStatus SSLSetSessionConfig(SSLContextRef _Nonnull context, CFStringRef _Nonnull config) { Stop(__func__); }
OSStatus SSLSetSessionOption(SSLContextRef _Nonnull context, SSLSessionOption option, Boolean value) { Stop(__func__); }
OSStatus SSLSetSessionTicketsEnabled(SSLContextRef _Nonnull context, Boolean enabled) { Stop(__func__); }
OSStatus SSLSetTrustedRoots(SSLContextRef _Nonnull context, CFArrayRef _Nonnull trustedRoots, Boolean replaceExisting) { Stop(__func__); }
OSStatus SSLWrite(SSLContextRef _Nonnull context, const void * _Nullable data, size_t dataLength, size_t * _Nonnull processed) { Stop(__func__); }
CFArrayRef _Nonnull SecACLCopyAuthorizations(SecACLRef _Nonnull acl) { Stop(__func__); }
OSStatus SecACLCopyContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable *applicationList, CFStringRef _Nullable *description, SecKeychainPromptSelector * _Nonnull promptSelector) { Stop(__func__); }
OSStatus SecACLCopySimpleContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable *applicationList, CFStringRef _Nullable *description, CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector) { Stop(__func__); }
OSStatus SecACLCreateFromSimpleContents(SecAccessRef _Nonnull access, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, const CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector, SecACLRef _Nullable *newAcl) { Stop(__func__); }
OSStatus SecACLCreateWithSimpleContents(SecAccessRef _Nonnull access, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, SecKeychainPromptSelector promptSelector, SecACLRef _Nullable *newAcl) { Stop(__func__); }
OSStatus SecACLGetAuthorizations(SecACLRef _Nonnull acl, CSSM_ACL_AUTHORIZATION_TAG * _Nonnull tags, uint32 * _Nonnull tagCount) { Stop(__func__); }
CFTypeID SecACLGetTypeID(void) { Stop(__func__); }
OSStatus SecACLRemove(SecACLRef _Nonnull aclRef) { Stop(__func__); }
OSStatus SecACLSetAuthorizations(SecACLRef _Nonnull acl, CSSM_ACL_AUTHORIZATION_TAG * _Nonnull tags, uint32 tagCount) { Stop(__func__); }
OSStatus SecACLSetContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, SecKeychainPromptSelector promptSelector) { Stop(__func__); }
OSStatus SecACLSetSimpleContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, const CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector) { Stop(__func__); }
OSStatus SecACLUpdateAuthorizations(SecACLRef _Nonnull acl, CFArrayRef _Nonnull authorizations) { Stop(__func__); }
SecAccessControlRef _Nullable SecAccessControlCreateWithFlags(CFAllocatorRef _Nullable allocator, CFTypeRef _Nonnull protection, SecAccessControlCreateFlags flags, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFTypeID SecAccessControlGetTypeID(void) { Stop(__func__); }
OSStatus SecAccessCopyACLList(SecAccessRef _Nonnull accessRef, CFArrayRef _Nullable *aclList) { Stop(__func__); }
CFArrayRef _Nullable SecAccessCopyMatchingACLList(SecAccessRef _Nonnull accessRef, CFTypeRef _Nonnull authorizationTag) { Stop(__func__); }
OSStatus SecAccessCopyOwnerAndACL(SecAccessRef _Nonnull accessRef, uid_t * _Nullable userId, gid_t * _Nullable groupId, SecAccessOwnerType * _Nullable ownerType, CFArrayRef _Nullable *aclList) { Stop(__func__); }
OSStatus SecAccessCopySelectedACLList(SecAccessRef _Nonnull accessRef, CSSM_ACL_AUTHORIZATION_TAG action, CFArrayRef _Nullable *aclList) { Stop(__func__); }
OSStatus SecAccessCreate(CFStringRef _Nonnull descriptor, CFArrayRef _Nullable trustedlist, SecAccessRef _Nullable *accessRef) { Stop(__func__); }
OSStatus SecAccessCreateFromOwnerAndACL(const CSSM_ACL_OWNER_PROTOTYPE * _Nonnull owner, uint32 aclCount, const CSSM_ACL_ENTRY_INFO * _Nonnull acls, SecAccessRef _Nullable *accessRef) { Stop(__func__); }
SecAccessRef _Nullable SecAccessCreateWithOwnerAndACL(uid_t userId, gid_t groupId, SecAccessOwnerType ownerType, CFArrayRef _Nullable acls, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecAccessGetOwnerAndACL(SecAccessRef _Nonnull accessRef, CSSM_ACL_OWNER_PROTOTYPE_PTR _Nullable * _Nonnull owner, uint32 * _Nonnull aclCount, CSSM_ACL_ENTRY_INFO_PTR _Nullable * _Nonnull acls) { Stop(__func__); }
CFTypeID SecAccessGetTypeID(void) { Stop(__func__); }
void SecAddSharedWebCredential(CFStringRef _Nonnull fqdn, CFStringRef _Nonnull account, CFStringRef _Nullable password, void (^ _Nonnull completionHandler)(CFErrorRef _Nullable)) { Stop(__func__); }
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
OSStatus SecCertificateCopyCommonName(SecCertificateRef _Nonnull certificate, CFStringRef _Nullable *commonName) { Stop(__func__); }
CFDataRef _Nonnull SecCertificateCopyData(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
OSStatus SecCertificateCopyEmailAddresses(SecCertificateRef _Nonnull certificate, CFArrayRef _Nullable *emailAddresses) { Stop(__func__); }
SecKeyRef SecCertificateCopyKey(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
CFStringRef _Nullable SecCertificateCopyLongDescription(CFAllocatorRef _Nullable alloc, SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecCertificateCopyNormalizedIssuerContent(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecCertificateCopyNormalizedIssuerSequence(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
CFDataRef _Nullable SecCertificateCopyNormalizedSubjectContent(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecCertificateCopyNormalizedSubjectSequence(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
CFDateRef _Nullable SecCertificateCopyNotValidAfterDate(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
CFDateRef _Nullable SecCertificateCopyNotValidBeforeDate(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
OSStatus SecCertificateCopyPreference(CFStringRef _Nonnull name, uint32 keyUsage, SecCertificateRef _Nullable *certificate) { Stop(__func__); }
SecCertificateRef _Nullable SecCertificateCopyPreferred(CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) { Stop(__func__); }
#ifdef __x86_64__
OSStatus SecCertificateCopyPublicKey(SecCertificateRef _Nonnull certificate, SecKeyRef _Nullable *key) { Stop(__func__); }
#endif
#ifndef __x86_64__
OSStatus SecCertificateCopyPublicKey(SecCertificateRef _Nonnull certificate, SecKeyRef _Nullable *key) { Stop(__func__); }
#endif
#ifdef __x86_64__
CFDataRef _Nullable SecCertificateCopySerialNumber(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#endif
#ifndef __x86_64__
CFDataRef _Nullable SecCertificateCopySerialNumber(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
#endif
CFDataRef _Nullable SecCertificateCopySerialNumberData(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFStringRef _Nullable SecCertificateCopyShortDescription(CFAllocatorRef _Nullable alloc, SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFStringRef _Nullable SecCertificateCopySubjectSummary(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
CFDictionaryRef _Nullable SecCertificateCopyValues(SecCertificateRef _Nonnull certificate, CFArrayRef _Nullable keys, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecCertificateCreateFromData(const SecAsn1Item * _Nonnull data, CSSM_CERT_TYPE type, CSSM_CERT_ENCODING encoding, SecCertificateRef _Nullable *certificate) { Stop(__func__); }
SecCertificateRef _Nullable SecCertificateCreateWithData(CFAllocatorRef _Nullable allocator, CFDataRef _Nonnull data) { Stop(__func__); }
OSStatus SecCertificateGetAlgorithmID(SecCertificateRef _Nonnull certificate, const SecAsn1AlgId * _Nullable * _Nonnull algid) { Stop(__func__); }
OSStatus SecCertificateGetCLHandle(SecCertificateRef _Nonnull certificate, CSSM_CL_HANDLE * _Nonnull clHandle) { Stop(__func__); }
OSStatus SecCertificateGetData(SecCertificateRef _Nonnull certificate, CSSM_DATA_PTR _Nonnull data) { Stop(__func__); }
OSStatus SecCertificateGetIssuer(SecCertificateRef _Nonnull certificate, const CSSM_X509_NAME * _Nullable * _Nonnull issuer) { Stop(__func__); }
OSStatus SecCertificateGetSubject(SecCertificateRef _Nonnull certificate, const CSSM_X509_NAME * _Nullable * _Nonnull subject) { Stop(__func__); }
OSStatus SecCertificateGetType(SecCertificateRef _Nonnull certificate, CSSM_CERT_TYPE * _Nonnull certificateType) { Stop(__func__); }
CFTypeID SecCertificateGetTypeID(void) { Stop(__func__); }
OSStatus SecCertificateSetPreference(SecCertificateRef _Nonnull certificate, CFStringRef _Nonnull name, uint32 keyUsage, CFDateRef _Nullable date) { Stop(__func__); }
OSStatus SecCertificateSetPreferred(SecCertificateRef _Nullable certificate, CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) { Stop(__func__); }
OSStatus SecCodeCheckValidity(SecCodeRef _Nonnull code, SecCSFlags flags, SecRequirementRef _Nullable requirement) { Stop(__func__); }
OSStatus SecCodeCheckValidityWithErrors(SecCodeRef _Nonnull code, SecCSFlags flags, SecRequirementRef _Nullable requirement, CFErrorRef _Nullable * _Nullable errors) { Stop(__func__); }
OSStatus SecCodeCopyDesignatedRequirement(SecStaticCodeRef _Nonnull code, SecCSFlags flags, SecRequirementRef _Nullable *requirement) { Stop(__func__); }
OSStatus SecCodeCopyGuestWithAttributes(SecCodeRef _Nullable host, CFDictionaryRef _Nullable attributes, SecCSFlags flags, SecCodeRef _Nullable *guest) { Stop(__func__); }
OSStatus SecCodeCopyHost(SecCodeRef _Nonnull guest, SecCSFlags flags, SecCodeRef _Nullable *host) { Stop(__func__); }
OSStatus SecCodeCopyPath(SecStaticCodeRef _Nonnull staticCode, SecCSFlags flags, CFURLRef _Nullable *path) { Stop(__func__); }
OSStatus SecCodeCopySelf(SecCSFlags flags, SecCodeRef _Nullable *self) { Stop(__func__); }
OSStatus SecCodeCopySigningInformation(SecStaticCodeRef _Nonnull code, SecCSFlags flags, CFDictionaryRef _Nullable *information) { Stop(__func__); }
OSStatus SecCodeCopyStaticCode(SecCodeRef _Nonnull code, SecCSFlags flags, SecStaticCodeRef _Nullable *staticCode) { Stop(__func__); }
OSStatus SecCodeCreateWithXPCMessage(xpc_object_t _Nonnull message, SecCSFlags flags, SecCodeRef _Nullable *target) { Stop(__func__); }
CFTypeID SecCodeGetTypeID(void) { Stop(__func__); }
OSStatus SecCodeMapMemory(SecStaticCodeRef _Nonnull code, SecCSFlags flags) { Stop(__func__); }
OSStatus SecCodeValidateFileResource(SecStaticCodeRef _Nonnull code, CFStringRef _Nonnull relativePath, CFDataRef _Nonnull fileData, SecCSFlags flags) { Stop(__func__); }
CFStringRef _Nullable SecCopyErrorMessageString(OSStatus status, void * _Nullable reserved) { Stop(__func__); }
CFStringRef _Nullable SecCreateSharedWebCredentialPassword(void) { Stop(__func__); }
SecTransformRef _Nullable SecDecodeTransformCreate(CFTypeRef _Nonnull DecodeType, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecTransformRef _Nonnull SecDecryptTransformCreate(SecKeyRef _Nonnull keyRef, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFTypeID SecDecryptTransformGetTypeID(void) { Stop(__func__); }
SecTransformRef _Nonnull SecDigestTransformCreate(CFTypeRef _Nullable digestType, CFIndex digestLength, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFTypeID SecDigestTransformGetTypeID(void) { Stop(__func__); }
SecTransformRef _Nullable SecEncodeTransformCreate(CFTypeRef _Nonnull encodeType, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecTransformRef _Nonnull SecEncryptTransformCreate(SecKeyRef _Nonnull keyRef, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFTypeID SecEncryptTransformGetTypeID(void) { Stop(__func__); }
CFTypeID SecGroupTransformGetTypeID(void) { Stop(__func__); }
OSStatus SecHostCreateGuest(SecGuestRef host, uint32_t status, CFURLRef _Nonnull path, CFDictionaryRef _Nullable attributes, SecCSFlags flags, SecGuestRef * _Nonnull newGuest) { Stop(__func__); }
OSStatus SecHostRemoveGuest(SecGuestRef host, SecGuestRef guest, SecCSFlags flags) { Stop(__func__); }
OSStatus SecHostSelectGuest(SecGuestRef guestRef, SecCSFlags flags) { Stop(__func__); }
OSStatus SecHostSelectedGuest(SecCSFlags flags, SecGuestRef * _Nonnull guestRef) { Stop(__func__); }
OSStatus SecHostSetGuestStatus(SecGuestRef guestRef, uint32_t status, CFDictionaryRef _Nullable attributes, SecCSFlags flags) { Stop(__func__); }
OSStatus SecHostSetHostingPort(mach_port_t hostingPort, SecCSFlags flags) { Stop(__func__); }
OSStatus SecIdentityCopyCertificate(SecIdentityRef _Nonnull identityRef, SecCertificateRef _Nullable *certificateRef) { Stop(__func__); }
OSStatus SecIdentityCopyPreference(CFStringRef _Nonnull name, CSSM_KEYUSE keyUsage, CFArrayRef _Nullable validIssuers, SecIdentityRef _Nullable *identity) { Stop(__func__); }
SecIdentityRef _Nullable SecIdentityCopyPreferred(CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage, CFArrayRef _Nullable validIssuers) { Stop(__func__); }
OSStatus SecIdentityCopyPrivateKey(SecIdentityRef _Nonnull identityRef, SecKeyRef _Nullable *privateKeyRef) { Stop(__func__); }
OSStatus SecIdentityCopySystemIdentity(CFStringRef _Nonnull domain, SecIdentityRef _Nullable *idRef, CFStringRef _Nullable *actualDomain) { Stop(__func__); }
SecIdentityRef SecIdentityCreate(CFAllocatorRef _Nullable allocator, SecCertificateRef _Nonnull certificate, SecKeyRef _Nonnull privateKey) { Stop(__func__); }
OSStatus SecIdentityCreateWithCertificate(CFTypeRef _Nullable keychainOrArray, SecCertificateRef _Nonnull certificateRef, SecIdentityRef _Nullable *identityRef) { Stop(__func__); }
CFTypeID SecIdentityGetTypeID(void) { Stop(__func__); }
OSStatus SecIdentitySearchCopyNext(SecIdentitySearchRef _Nonnull searchRef, SecIdentityRef _Nullable *identity) { Stop(__func__); }
OSStatus SecIdentitySearchCreate(CFTypeRef _Nullable keychainOrArray, CSSM_KEYUSE keyUsage, SecIdentitySearchRef _Nullable *searchRef) { Stop(__func__); }
CFTypeID SecIdentitySearchGetTypeID(void) { Stop(__func__); }
OSStatus SecIdentitySetPreference(SecIdentityRef _Nonnull identity, CFStringRef _Nonnull name, CSSM_KEYUSE keyUsage) { Stop(__func__); }
OSStatus SecIdentitySetPreferred(SecIdentityRef _Nullable identity, CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) { Stop(__func__); }
OSStatus SecIdentitySetSystemIdentity(CFStringRef _Nonnull domain, SecIdentityRef _Nullable idRef) { Stop(__func__); }
OSStatus SecItemAdd(CFDictionaryRef _Nonnull attributes, CFTypeRef _Nullable *result) { Stop(__func__); }
OSStatus SecItemCopyMatching(CFDictionaryRef _Nonnull query, CFTypeRef _Nullable *result) { Stop(__func__); }
OSStatus SecItemDelete(CFDictionaryRef _Nonnull query) { Stop(__func__); }
OSStatus SecItemExport(CFTypeRef _Nonnull secItemOrArray, SecExternalFormat outputFormat, SecItemImportExportFlags flags, const SecItemImportExportKeyParameters * _Nullable keyParams, CFDataRef _Nullable *exportedData) { Stop(__func__); }
OSStatus SecItemImport(CFDataRef _Nonnull importedData, CFStringRef _Nullable fileNameOrExtension, SecExternalFormat * _Nullable inputFormat, SecExternalItemType * _Nullable itemType, SecItemImportExportFlags flags, const SecItemImportExportKeyParameters * _Nullable keyParams, SecKeychainRef _Nullable importKeychain, CFArrayRef _Nullable *outItems) { Stop(__func__); }
OSStatus SecItemUpdate(CFDictionaryRef _Nonnull query, CFDictionaryRef _Nonnull attributesToUpdate) { Stop(__func__); }
CFDictionaryRef _Nullable SecKeyCopyAttributes(SecKeyRef _Nonnull key) { Stop(__func__); }
CFDataRef _Nullable SecKeyCopyExternalRepresentation(SecKeyRef _Nonnull key, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecKeyCopyKeyExchangeResult(SecKeyRef _Nonnull privateKey, SecKeyAlgorithm _Nonnull algorithm, SecKeyRef _Nonnull publicKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecKeyRef _Nullable SecKeyCopyPublicKey(SecKeyRef _Nonnull key) { Stop(__func__); }
CFDataRef _Nullable SecKeyCreateDecryptedData(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull ciphertext, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecKeyCreateEncryptedData(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull plaintext, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecKeyRef _Nullable SecKeyCreateFromData(CFDictionaryRef _Nonnull parameters, CFDataRef _Nonnull keyData, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecKeyCreatePair(SecKeychainRef _Nullable keychainRef, CSSM_ALGORITHMS algorithm, uint32 keySizeInBits, CSSM_CC_HANDLE contextHandle, CSSM_KEYUSE publicKeyUsage, uint32 publicKeyAttr, CSSM_KEYUSE privateKeyUsage, uint32 privateKeyAttr, SecAccessRef _Nullable initialAccess, SecKeyRef _Nullable *publicKey, SecKeyRef _Nullable *privateKey) { Stop(__func__); }
SecKeyRef _Nullable SecKeyCreateRandomKey(CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecKeyCreateSignature(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull dataToSign, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecKeyRef _Nullable SecKeyCreateWithData(CFDataRef _Nonnull keyData, CFDictionaryRef _Nonnull attributes, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecKeyRef SecKeyDeriveFromPassword(CFStringRef _Nonnull password, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecKeyGenerate(SecKeychainRef _Nullable keychainRef, CSSM_ALGORITHMS algorithm, uint32 keySizeInBits, CSSM_CC_HANDLE contextHandle, CSSM_KEYUSE keyUsage, uint32 keyAttr, SecAccessRef _Nullable initialAccess, SecKeyRef _Nullable *keyRef) { Stop(__func__); }
OSStatus SecKeyGeneratePair(CFDictionaryRef _Nonnull parameters, SecKeyRef _Nullable *publicKey, SecKeyRef _Nullable *privateKey) { Stop(__func__); }
void SecKeyGeneratePairAsync(CFDictionaryRef _Nonnull parameters, dispatch_queue_t _Nonnull deliveryQueue, SecKeyGeneratePairBlock _Nonnull result) { Stop(__func__); }
SecKeyRef SecKeyGenerateSymmetric(CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
size_t SecKeyGetBlockSize(SecKeyRef _Nonnull key) { Stop(__func__); }
OSStatus SecKeyGetCSPHandle(SecKeyRef _Nonnull keyRef, CSSM_CSP_HANDLE * _Nonnull cspHandle) { Stop(__func__); }
OSStatus SecKeyGetCSSMKey(SecKeyRef _Nonnull key, const CSSM_KEY * _Nullable * _Nonnull cssmKey) { Stop(__func__); }
OSStatus SecKeyGetCredentials(SecKeyRef _Nonnull keyRef, CSSM_ACL_AUTHORIZATION_TAG operation, SecCredentialType credentialType, const CSSM_ACCESS_CREDENTIALS * _Nullable * _Nonnull outCredentials) { Stop(__func__); }
CFTypeID SecKeyGetTypeID(void) { Stop(__func__); }
Boolean SecKeyIsAlgorithmSupported(SecKeyRef _Nonnull key, SecKeyOperationType operation, SecKeyAlgorithm _Nonnull algorithm) { Stop(__func__); }
SecKeyRef _Nullable SecKeyUnwrapSymmetric(CFDataRef _Nullable * _Nonnull keyToUnwrap, SecKeyRef _Nonnull unwrappingKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
Boolean SecKeyVerifySignature(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull signedData, CFDataRef _Nonnull signature, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDataRef _Nullable SecKeyWrapSymmetric(SecKeyRef _Nonnull keyToWrap, SecKeyRef _Nonnull wrappingKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecKeychainAddCallback(SecKeychainCallback _Nonnull callbackFunction, SecKeychainEventMask eventMask, void * _Nullable userContext) { Stop(__func__); }
OSStatus SecKeychainAddGenericPassword(SecKeychainRef _Nullable keychain, UInt32 serviceNameLength, const char * _Nullable serviceName, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 passwordLength, const void * _Nonnull passwordData, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainAddInternetPassword(SecKeychainRef _Nullable keychain, UInt32 serverNameLength, const char * _Nullable serverName, UInt32 securityDomainLength, const char * _Nullable securityDomain, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 pathLength, const char * _Nullable path, UInt16 port, SecProtocolType protocol, SecAuthenticationType authenticationType, UInt32 passwordLength, const void * _Nonnull passwordData, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainAttributeInfoForItemID(SecKeychainRef _Nullable keychain, UInt32 itemID, SecKeychainAttributeInfo * _Nullable * _Nonnull info) { Stop(__func__); }
OSStatus SecKeychainCopyAccess(SecKeychainRef _Nullable keychain, SecAccessRef _Nullable *access) { Stop(__func__); }
OSStatus SecKeychainCopyDefault(SecKeychainRef _Nullable *keychain) { Stop(__func__); }
OSStatus SecKeychainCopyDomainDefault(SecPreferencesDomain domain, SecKeychainRef _Nullable *keychain) { Stop(__func__); }
OSStatus SecKeychainCopyDomainSearchList(SecPreferencesDomain domain, CFArrayRef _Nullable *searchList) { Stop(__func__); }
OSStatus SecKeychainCopySearchList(CFArrayRef _Nullable *searchList) { Stop(__func__); }
OSStatus SecKeychainCopySettings(SecKeychainRef _Nullable keychain, SecKeychainSettings * _Nonnull outSettings) { Stop(__func__); }
OSStatus SecKeychainCreate(const char * _Nonnull pathName, UInt32 passwordLength, const void * _Nullable password, Boolean promptUser, SecAccessRef _Nullable initialAccess, SecKeychainRef _Nullable *keychain) { Stop(__func__); }
OSStatus SecKeychainDelete(SecKeychainRef _Nullable keychainOrArray) { Stop(__func__); }
OSStatus SecKeychainFindGenericPassword(CFTypeRef _Nullable keychainOrArray, UInt32 serviceNameLength, const char * _Nullable serviceName, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 * _Nullable passwordLength, void * _Nullable * _Nullable passwordData, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainFindInternetPassword(CFTypeRef _Nullable keychainOrArray, UInt32 serverNameLength, const char * _Nullable serverName, UInt32 securityDomainLength, const char * _Nullable securityDomain, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 pathLength, const char * _Nullable path, UInt16 port, SecProtocolType protocol, SecAuthenticationType authenticationType, UInt32 * _Nullable passwordLength, void * _Nullable * _Nullable passwordData, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainFreeAttributeInfo(SecKeychainAttributeInfo * _Nonnull info) { Stop(__func__); }
OSStatus SecKeychainGetCSPHandle(SecKeychainRef _Nullable keychain, CSSM_CSP_HANDLE * _Nonnull cspHandle) { Stop(__func__); }
OSStatus SecKeychainGetDLDBHandle(SecKeychainRef _Nullable keychain, CSSM_DL_DB_HANDLE * _Nonnull dldbHandle) { Stop(__func__); }
OSStatus SecKeychainGetPath(SecKeychainRef _Nullable keychain, UInt32 * _Nonnull ioPathLength, char * _Nonnull pathName) { Stop(__func__); }
OSStatus SecKeychainGetPreferenceDomain(SecPreferencesDomain * _Nonnull domain) { Stop(__func__); }
OSStatus SecKeychainGetStatus(SecKeychainRef _Nullable keychain, SecKeychainStatus * _Nonnull keychainStatus) { Stop(__func__); }
CFTypeID SecKeychainGetTypeID(void) { Stop(__func__); }
OSStatus SecKeychainGetUserInteractionAllowed(Boolean * _Nonnull state) { Stop(__func__); }
OSStatus SecKeychainGetVersion(UInt32 * _Nonnull returnVers) { Stop(__func__); }
OSStatus SecKeychainItemCopyAccess(SecKeychainItemRef _Nonnull itemRef, SecAccessRef _Nullable *access) { Stop(__func__); }
OSStatus SecKeychainItemCopyAttributesAndData(SecKeychainItemRef _Nonnull itemRef, SecKeychainAttributeInfo * _Nullable info, SecItemClass * _Nullable itemClass, SecKeychainAttributeList * _Nullable * _Nullable attrList, UInt32 * _Nullable length, void * _Nullable * _Nullable outData) { Stop(__func__); }
OSStatus SecKeychainItemCopyContent(SecKeychainItemRef _Nonnull itemRef, SecItemClass * _Nullable itemClass, SecKeychainAttributeList * _Nullable attrList, UInt32 * _Nullable length, void * _Nullable * _Nullable outData) { Stop(__func__); }
OSStatus SecKeychainItemCopyFromPersistentReference(CFDataRef _Nonnull persistentItemRef, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainItemCopyKeychain(SecKeychainItemRef _Nonnull itemRef, SecKeychainRef _Nullable *keychainRef) { Stop(__func__); }
OSStatus SecKeychainItemCreateCopy(SecKeychainItemRef _Nonnull itemRef, SecKeychainRef _Nullable destKeychainRef, SecAccessRef _Nullable initialAccess, SecKeychainItemRef _Nullable *itemCopy) { Stop(__func__); }
OSStatus SecKeychainItemCreateFromContent(SecItemClass itemClass, SecKeychainAttributeList * _Nonnull attrList, UInt32 length, const void * _Nullable data, SecKeychainRef _Nullable keychainRef, SecAccessRef _Nullable initialAccess, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainItemCreatePersistentReference(SecKeychainItemRef _Nonnull itemRef, CFDataRef _Nullable *persistentItemRef) { Stop(__func__); }
OSStatus SecKeychainItemDelete(SecKeychainItemRef _Nonnull itemRef) { Stop(__func__); }
OSStatus SecKeychainItemExport(CFTypeRef _Nonnull keychainItemOrArray, SecExternalFormat outputFormat, SecItemImportExportFlags flags, const SecKeyImportExportParameters * _Nullable keyParams, CFDataRef _Nullable *exportedData) { Stop(__func__); }
OSStatus SecKeychainItemFreeAttributesAndData(SecKeychainAttributeList * _Nullable attrList, void * _Nullable data) { Stop(__func__); }
OSStatus SecKeychainItemFreeContent(SecKeychainAttributeList * _Nullable attrList, void * _Nullable data) { Stop(__func__); }
OSStatus SecKeychainItemGetDLDBHandle(SecKeychainItemRef _Nonnull keyItemRef, CSSM_DL_DB_HANDLE * _Nonnull dldbHandle) { Stop(__func__); }
CFTypeID SecKeychainItemGetTypeID(void) { Stop(__func__); }
OSStatus SecKeychainItemGetUniqueRecordID(SecKeychainItemRef _Nonnull itemRef, const CSSM_DB_UNIQUE_RECORD * _Nullable * _Nonnull uniqueRecordID) { Stop(__func__); }
OSStatus SecKeychainItemImport(CFDataRef _Nonnull importedData, CFStringRef _Nullable fileNameOrExtension, SecExternalFormat * _Nullable inputFormat, SecExternalItemType * _Nullable itemType, SecItemImportExportFlags flags, const SecKeyImportExportParameters * _Nullable keyParams, SecKeychainRef _Nullable importKeychain, CFArrayRef _Nullable *outItems) { Stop(__func__); }
OSStatus SecKeychainItemModifyAttributesAndData(SecKeychainItemRef _Nonnull itemRef, const SecKeychainAttributeList * _Nullable attrList, UInt32 length, const void * _Nullable data) { Stop(__func__); }
OSStatus SecKeychainItemModifyContent(SecKeychainItemRef _Nonnull itemRef, const SecKeychainAttributeList * _Nullable attrList, UInt32 length, const void * _Nullable data) { Stop(__func__); }
OSStatus SecKeychainItemSetAccess(SecKeychainItemRef _Nonnull itemRef, SecAccessRef _Nonnull access) { Stop(__func__); }
OSStatus SecKeychainLock(SecKeychainRef _Nullable keychain) { Stop(__func__); }
OSStatus SecKeychainLockAll(void) { Stop(__func__); }
OSStatus SecKeychainOpen(const char * _Nonnull pathName, SecKeychainRef _Nullable *keychain) { Stop(__func__); }
OSStatus SecKeychainRemoveCallback(SecKeychainCallback _Nonnull callbackFunction) { Stop(__func__); }
OSStatus SecKeychainSearchCopyNext(SecKeychainSearchRef _Nonnull searchRef, SecKeychainItemRef _Nullable *itemRef) { Stop(__func__); }
OSStatus SecKeychainSearchCreateFromAttributes(CFTypeRef _Nullable keychainOrArray, SecItemClass itemClass, const SecKeychainAttributeList * _Nullable attrList, SecKeychainSearchRef _Nullable *searchRef) { Stop(__func__); }
CFTypeID SecKeychainSearchGetTypeID(void) { Stop(__func__); }
OSStatus SecKeychainSetAccess(SecKeychainRef _Nullable keychain, SecAccessRef _Nonnull access) { Stop(__func__); }
OSStatus SecKeychainSetDefault(SecKeychainRef _Nullable keychain) { Stop(__func__); }
OSStatus SecKeychainSetDomainDefault(SecPreferencesDomain domain, SecKeychainRef _Nullable keychain) { Stop(__func__); }
OSStatus SecKeychainSetDomainSearchList(SecPreferencesDomain domain, CFArrayRef _Nonnull searchList) { Stop(__func__); }
OSStatus SecKeychainSetPreferenceDomain(SecPreferencesDomain domain) { Stop(__func__); }
OSStatus SecKeychainSetSearchList(CFArrayRef _Nonnull searchList) { Stop(__func__); }
OSStatus SecKeychainSetSettings(SecKeychainRef _Nullable keychain, const SecKeychainSettings * _Nonnull newSettings) { Stop(__func__); }
OSStatus SecKeychainSetUserInteractionAllowed(Boolean state) { Stop(__func__); }
OSStatus SecKeychainUnlock(SecKeychainRef _Nullable keychain, UInt32 passwordLength, const void * _Nullable password, Boolean usePassword) { Stop(__func__); }
OSStatus SecPKCS12Import(CFDataRef _Nonnull pkcs12_data, CFDictionaryRef _Nonnull options, CFArrayRef _Nullable *items) { Stop(__func__); }
CFDictionaryRef _Nullable SecPolicyCopyProperties(SecPolicyRef _Nonnull policyRef) { Stop(__func__); }
SecPolicyRef _Nonnull SecPolicyCreateBasicX509(void) { Stop(__func__); }
SecPolicyRef _Nullable SecPolicyCreateRevocation(CFOptionFlags revocationFlags) { Stop(__func__); }
SecPolicyRef _Nonnull SecPolicyCreateSSL(Boolean server, CFStringRef _Nullable hostname) { Stop(__func__); }
SecPolicyRef _Nullable SecPolicyCreateWithOID(CFTypeRef _Nonnull policyOID) { Stop(__func__); }
SecPolicyRef _Nullable SecPolicyCreateWithProperties(CFTypeRef _Nonnull policyIdentifier, CFDictionaryRef _Nullable properties) { Stop(__func__); }
OSStatus SecPolicyGetOID(SecPolicyRef _Nonnull policyRef, SecAsn1Oid * _Nonnull oid) { Stop(__func__); }
OSStatus SecPolicyGetTPHandle(SecPolicyRef _Nonnull policyRef, CSSM_TP_HANDLE * _Nonnull tpHandle) { Stop(__func__); }
CFTypeID SecPolicyGetTypeID(void) { Stop(__func__); }
OSStatus SecPolicyGetValue(SecPolicyRef _Nonnull policyRef, SecAsn1Item * _Nonnull value) { Stop(__func__); }
OSStatus SecPolicySearchCopyNext(SecPolicySearchRef _Nonnull searchRef, SecPolicyRef _Nullable *policyRef) { Stop(__func__); }
OSStatus SecPolicySearchCreate(CSSM_CERT_TYPE certType, const SecAsn1Oid * _Nonnull policyOID, const SecAsn1Item * _Nullable value, SecPolicySearchRef _Nullable *searchRef) { Stop(__func__); }
CFTypeID SecPolicySearchGetTypeID(void) { Stop(__func__); }
OSStatus SecPolicySetProperties(SecPolicyRef _Nonnull policyRef, CFDictionaryRef _Nonnull properties) { Stop(__func__); }
OSStatus SecPolicySetValue(SecPolicyRef _Nonnull policyRef, const SecAsn1Item * _Nonnull value) { Stop(__func__); }
int SecRandomCopyBytes(SecRandomRef _Nullable rnd, size_t count, void * _Nonnull bytes) { Stop(__func__); }
void SecRequestSharedWebCredential(CFStringRef _Nullable fqdn, CFStringRef _Nullable account, void (^ _Nonnull completionHandler)(CFArrayRef _Nullable, CFErrorRef _Nullable)) { Stop(__func__); }
OSStatus SecRequirementCopyData(SecRequirementRef _Nonnull requirement, SecCSFlags flags, CFDataRef _Nullable *data) { Stop(__func__); }
OSStatus SecRequirementCopyString(SecRequirementRef _Nonnull requirement, SecCSFlags flags, CFStringRef _Nullable *text) { Stop(__func__); }
OSStatus SecRequirementCreateWithData(CFDataRef _Nonnull data, SecCSFlags flags, SecRequirementRef _Nullable *requirement) { Stop(__func__); }
OSStatus SecRequirementCreateWithString(CFStringRef _Nonnull text, SecCSFlags flags, SecRequirementRef _Nullable *requirement) { Stop(__func__); }
OSStatus SecRequirementCreateWithStringAndErrors(CFStringRef _Nonnull text, SecCSFlags flags, CFErrorRef _Nullable * _Nullable errors, SecRequirementRef _Nullable *requirement) { Stop(__func__); }
CFTypeID SecRequirementGetTypeID(void) { Stop(__func__); }
SecTransformRef _Nullable SecSignTransformCreate(SecKeyRef _Nonnull key, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecStaticCodeCheckValidity(SecStaticCodeRef _Nonnull staticCode, SecCSFlags flags, SecRequirementRef _Nullable requirement) { Stop(__func__); }
OSStatus SecStaticCodeCheckValidityWithErrors(SecStaticCodeRef _Nonnull staticCode, SecCSFlags flags, SecRequirementRef _Nullable requirement, CFErrorRef _Nullable * _Nullable errors) { Stop(__func__); }
OSStatus SecStaticCodeCreateWithPath(CFURLRef _Nonnull path, SecCSFlags flags, SecStaticCodeRef _Nullable *staticCode) { Stop(__func__); }
OSStatus SecStaticCodeCreateWithPathAndAttributes(CFURLRef _Nonnull path, SecCSFlags flags, CFDictionaryRef _Nonnull attributes, SecStaticCodeRef _Nullable *staticCode) { Stop(__func__); }
CFTypeID SecStaticCodeGetTypeID(void) { Stop(__func__); }
CFStringRef _Nullable SecTaskCopySigningIdentifier(SecTaskRef _Nonnull task, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFTypeRef _Nullable SecTaskCopyValueForEntitlement(SecTaskRef _Nonnull task, CFStringRef _Nonnull entitlement, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFDictionaryRef _Nullable SecTaskCopyValuesForEntitlements(SecTaskRef _Nonnull task, CFArrayRef _Nonnull entitlements, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
SecTaskRef _Nullable SecTaskCreateFromSelf(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
SecTaskRef _Nullable SecTaskCreateWithAuditToken(CFAllocatorRef _Nullable allocator, audit_token_t token) { Stop(__func__); }
CFTypeID SecTaskGetTypeID(void) { Stop(__func__); }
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
CFTypeID SecTransformGetTypeID(void) { Stop(__func__); }
CFTypeRef _Nonnull SecTransformNoData(void) { Stop(__func__); }
CFTypeRef _Nullable SecTransformPushbackAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, CFTypeRef _Nonnull value) { Stop(__func__); }
Boolean SecTransformRegister(CFStringRef _Nonnull uniqueName, SecTransformCreateFP _Nonnull createTransformFunction, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
Boolean SecTransformSetAttribute(SecTransformRef _Nonnull transformRef, CFStringRef _Nonnull key, CFTypeRef _Nonnull value, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFErrorRef _Nullable SecTransformSetAttributeAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformStringOrAttributeRef _Nullable attribute, SecTransformAttributeActionBlock _Nonnull newAction) { Stop(__func__); }
CFErrorRef _Nullable SecTransformSetDataAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformDataBlock _Nonnull newAction) { Stop(__func__); }
CFErrorRef _Nullable SecTransformSetTransformAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformActionBlock _Nonnull newAction) { Stop(__func__); }
OSStatus SecTrustCopyAnchorCertificates(CFArrayRef _Nullable *anchors) { Stop(__func__); }
CFArrayRef SecTrustCopyCertificateChain(SecTrustRef _Nonnull trust) { Stop(__func__); }
OSStatus SecTrustCopyCustomAnchorCertificates(SecTrustRef _Nonnull trust, CFArrayRef _Nullable *anchors) { Stop(__func__); }
CFDataRef _Nullable SecTrustCopyExceptions(SecTrustRef _Nonnull trust) { Stop(__func__); }
SecKeyRef _Nullable SecTrustCopyKey(SecTrustRef _Nonnull trust) { Stop(__func__); }
OSStatus SecTrustCopyPolicies(SecTrustRef _Nonnull trust, CFArrayRef _Nullable *policies) { Stop(__func__); }
CFArrayRef _Nullable SecTrustCopyProperties(SecTrustRef _Nonnull trust) { Stop(__func__); }
SecKeyRef _Nullable SecTrustCopyPublicKey(SecTrustRef _Nonnull trust) { Stop(__func__); }
CFDictionaryRef _Nullable SecTrustCopyResult(SecTrustRef _Nonnull trust) { Stop(__func__); }
SecTrustRef SecTrustCreateAndVerifyQWACTLSBinding(CFDataRef _Nonnull bindingData, SecTrustRef _Nonnull tlsTrust, CFErrorRef _Nullable *error) { Stop(__func__); }
OSStatus SecTrustCreateWithCertificates(CFTypeRef _Nonnull certificates, CFTypeRef _Nullable policies, SecTrustRef _Nullable *trust) { Stop(__func__); }
OSStatus SecTrustEvaluate(SecTrustRef _Nonnull trust, SecTrustResultType * _Nonnull result) { Stop(__func__); }
OSStatus SecTrustEvaluateAsync(SecTrustRef _Nonnull trust, dispatch_queue_t _Nullable queue, SecTrustCallback _Nonnull result) { Stop(__func__); }
OSStatus SecTrustEvaluateAsyncWithError(SecTrustRef _Nonnull trust, dispatch_queue_t _Nonnull queue, SecTrustWithErrorCallback _Nonnull result) { Stop(__func__); }
bool SecTrustEvaluateWithError(SecTrustRef _Nonnull trust, CFErrorRef _Nullable *error) { Stop(__func__); }
SecCertificateRef _Nullable SecTrustGetCertificateAtIndex(SecTrustRef _Nonnull trust, CFIndex ix) { Stop(__func__); }
CFIndex SecTrustGetCertificateCount(SecTrustRef _Nonnull trust) { Stop(__func__); }
OSStatus SecTrustGetCssmResult(SecTrustRef _Nonnull trust, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR _Nullable * _Nonnull result) { Stop(__func__); }
OSStatus SecTrustGetCssmResultCode(SecTrustRef _Nonnull trust, OSStatus * _Nonnull resultCode) { Stop(__func__); }
OSStatus SecTrustGetNetworkFetchAllowed(SecTrustRef _Nonnull trust, Boolean * _Nonnull allowFetch) { Stop(__func__); }
OSStatus SecTrustGetResult(SecTrustRef _Nonnull trustRef, SecTrustResultType * _Nullable result, CFArrayRef _Nullable *certChain, CSSM_TP_APPLE_EVIDENCE_INFO * _Nullable * _Nullable statusChain) { Stop(__func__); }
OSStatus SecTrustGetTPHandle(SecTrustRef _Nonnull trust, CSSM_TP_HANDLE * _Nonnull handle) { Stop(__func__); }
OSStatus SecTrustGetTrustResult(SecTrustRef _Nonnull trust, SecTrustResultType * _Nonnull result) { Stop(__func__); }
CFTypeID SecTrustGetTypeID(void) { Stop(__func__); }
CFAbsoluteTime SecTrustGetVerifyTime(SecTrustRef _Nonnull trust) { Stop(__func__); }
OSStatus SecTrustSetAnchorCertificates(SecTrustRef _Nonnull trust, CFArrayRef _Nullable anchorCertificates) { Stop(__func__); }
OSStatus SecTrustSetAnchorCertificatesOnly(SecTrustRef _Nonnull trust, Boolean anchorCertificatesOnly) { Stop(__func__); }
bool SecTrustSetExceptions(SecTrustRef _Nonnull trust, CFDataRef _Nullable exceptions) { Stop(__func__); }
OSStatus SecTrustSetKeychains(SecTrustRef _Nonnull trust, CFTypeRef _Nullable keychainOrArray) { Stop(__func__); }
OSStatus SecTrustSetNetworkFetchAllowed(SecTrustRef _Nonnull trust, Boolean allowFetch) { Stop(__func__); }
OSStatus SecTrustSetOCSPResponse(SecTrustRef _Nonnull trust, CFTypeRef _Nullable responseData) { Stop(__func__); }
OSStatus SecTrustSetOptions(SecTrustRef _Nonnull trustRef, SecTrustOptionFlags options) { Stop(__func__); }
OSStatus SecTrustSetParameters(SecTrustRef _Nonnull trustRef, CSSM_TP_ACTION action, CFDataRef _Nonnull actionData) { Stop(__func__); }
OSStatus SecTrustSetPolicies(SecTrustRef _Nonnull trust, CFTypeRef _Nonnull policies) { Stop(__func__); }
OSStatus SecTrustSetSignedCertificateTimestamps(SecTrustRef _Nonnull trust, CFArrayRef _Nullable sctArray) { Stop(__func__); }
OSStatus SecTrustSetVerifyDate(SecTrustRef _Nonnull trust, CFDateRef _Nonnull verifyDate) { Stop(__func__); }
OSStatus SecTrustSettingsCopyCertificates(SecTrustSettingsDomain domain, CFArrayRef _Nullable *certArray) { Stop(__func__); }
OSStatus SecTrustSettingsCopyModificationDate(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, CFDateRef _Nullable *modificationDate) { Stop(__func__); }
OSStatus SecTrustSettingsCopyTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, CFArrayRef _Nullable *trustSettings) { Stop(__func__); }
OSStatus SecTrustSettingsCreateExternalRepresentation(SecTrustSettingsDomain domain, CFDataRef _Nullable *trustSettings) { Stop(__func__); }
OSStatus SecTrustSettingsImportExternalRepresentation(SecTrustSettingsDomain domain, CFDataRef _Nonnull trustSettings) { Stop(__func__); }
OSStatus SecTrustSettingsRemoveTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain) { Stop(__func__); }
OSStatus SecTrustSettingsSetTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, CFTypeRef _Nullable trustSettingsDictOrArray) { Stop(__func__); }
OSStatus SecTrustedApplicationCopyData(SecTrustedApplicationRef _Nonnull appRef, CFDataRef _Nullable *data) { Stop(__func__); }
OSStatus SecTrustedApplicationCreateFromPath(const char * _Nullable path, SecTrustedApplicationRef _Nullable *app) { Stop(__func__); }
CFTypeID SecTrustedApplicationGetTypeID(void) { Stop(__func__); }
OSStatus SecTrustedApplicationSetData(SecTrustedApplicationRef _Nonnull appRef, CFDataRef _Nonnull data) { Stop(__func__); }
SecTransformRef _Nullable SecVerifyTransformCreate(SecKeyRef _Nonnull key, CFDataRef _Nullable signature, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OSStatus SecureDownloadCopyCreationDate(SecureDownloadRef downloadRef, CFDateRef *date) { Stop(__func__); }
OSStatus SecureDownloadCopyName(SecureDownloadRef downloadRef, CFStringRef *name) { Stop(__func__); }
OSStatus SecureDownloadCopyTicketLocation(CFURLRef url, CFURLRef *ticketLocation) { Stop(__func__); }
OSStatus SecureDownloadCopyURLs(SecureDownloadRef downloadRef, CFArrayRef *urls) { Stop(__func__); }
OSStatus SecureDownloadCreateWithTicket(CFDataRef ticket, SecureDownloadTrustSetupCallback setup, void *setupContext, SecureDownloadTrustEvaluateCallback evaluate, void *evaluateContext, SecureDownloadRef *downloadRef) { Stop(__func__); }
OSStatus SecureDownloadFinished(SecureDownloadRef downloadRef) { Stop(__func__); }
OSStatus SecureDownloadGetDownloadSize(SecureDownloadRef downloadRef, SInt64 *downloadSize) { Stop(__func__); }
OSStatus SecureDownloadRelease(SecureDownloadRef downloadRef) { Stop(__func__); }
OSStatus SecureDownloadUpdateWithData(SecureDownloadRef downloadRef, CFDataRef data) { Stop(__func__); }
OSStatus SessionCreate(SessionCreationFlags flags, SessionAttributeBits attributes) { Stop(__func__); }
OSStatus SessionGetInfo(SecuritySessionId session, SecuritySessionId * _Nullable sessionId, SessionAttributeBits * _Nullable attributes) { Stop(__func__); }
const SecAsn1Oid *cssmAlgToOid(CSSM_ALGORITHMS algId) { Stop(__func__); }
bool cssmOidToAlg(const SecAsn1Oid *oid, CSSM_ALGORITHMS *alg) { Stop(__func__); }
void cssmPerror(const char *how, CSSM_RETURN error) { Stop(__func__); }
SecCertificateRef _Nonnull sec_certificate_copy_ref(sec_certificate_t _Nonnull certificate) { Stop(__func__); }
sec_certificate_t _Nullable sec_certificate_create(SecCertificateRef _Nonnull certificate) { Stop(__func__); }
bool sec_identity_access_certificates(sec_identity_t _Nonnull identity, void (^ _Nonnull handler)(sec_certificate_t _Nonnull)) { Stop(__func__); }
CFArrayRef _Nullable sec_identity_copy_certificates_ref(sec_identity_t _Nonnull identity) { Stop(__func__); }
SecIdentityRef _Nullable sec_identity_copy_ref(sec_identity_t _Nonnull identity) { Stop(__func__); }
sec_identity_t _Nullable sec_identity_create(SecIdentityRef _Nonnull identity) { Stop(__func__); }
sec_identity_t _Nullable sec_identity_create_with_certificates(SecIdentityRef _Nonnull identity, CFArrayRef _Nonnull certificates) { Stop(__func__); }
bool sec_protocol_metadata_access_distinguished_names(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull)) { Stop(__func__); }
bool sec_protocol_metadata_access_ocsp_response(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull)) { Stop(__func__); }
bool sec_protocol_metadata_access_peer_certificate_chain(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(sec_certificate_t _Nonnull)) { Stop(__func__); }
bool sec_protocol_metadata_access_pre_shared_keys(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull __strong, dispatch_data_t _Nonnull)) { Stop(__func__); }
bool sec_protocol_metadata_access_supported_signature_algorithms(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(uint16_t)) { Stop(__func__); }
bool sec_protocol_metadata_challenge_parameters_are_equal(sec_protocol_metadata_t _Nonnull metadataA, sec_protocol_metadata_t _Nonnull metadataB) { Stop(__func__); }
const char * _Nullable sec_protocol_metadata_copy_negotiated_protocol(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
dispatch_data_t _Nullable sec_protocol_metadata_copy_peer_public_key(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
const char * _Nullable sec_protocol_metadata_copy_server_name(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
dispatch_data_t _Nullable sec_protocol_metadata_create_secret(sec_protocol_metadata_t _Nonnull metadata, size_t label_len, const char * _Nonnull label, size_t exporter_length) { Stop(__func__); }
dispatch_data_t _Nullable sec_protocol_metadata_create_secret_with_context(sec_protocol_metadata_t _Nonnull metadata, size_t label_len, const char * _Nonnull label, size_t context_len, const uint8_t * _Nonnull context, size_t exporter_length) { Stop(__func__); }
bool sec_protocol_metadata_get_early_data_accepted(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
SSLCipherSuite sec_protocol_metadata_get_negotiated_ciphersuite(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
const char * _Nullable sec_protocol_metadata_get_negotiated_protocol(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
SSLProtocol sec_protocol_metadata_get_negotiated_protocol_version(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
tls_ciphersuite_t sec_protocol_metadata_get_negotiated_tls_ciphersuite(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
tls_protocol_version_t sec_protocol_metadata_get_negotiated_tls_protocol_version(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
const char * _Nullable sec_protocol_metadata_get_server_name(sec_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool sec_protocol_metadata_peers_are_equal(sec_protocol_metadata_t _Nonnull metadataA, sec_protocol_metadata_t _Nonnull metadataB) { Stop(__func__); }
void sec_protocol_options_add_pre_shared_key(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull psk, dispatch_data_t _Nonnull psk_identity) { Stop(__func__); }
void sec_protocol_options_add_tls_application_protocol(sec_protocol_options_t _Nonnull options, const char * _Nonnull application_protocol) { Stop(__func__); }
void sec_protocol_options_add_tls_ciphersuite(sec_protocol_options_t _Nonnull options, SSLCipherSuite ciphersuite) { Stop(__func__); }
void sec_protocol_options_add_tls_ciphersuite_group(sec_protocol_options_t _Nonnull options, SSLCiphersuiteGroup group) { Stop(__func__); }
void sec_protocol_options_append_tls_ciphersuite(sec_protocol_options_t _Nonnull options, tls_ciphersuite_t ciphersuite) { Stop(__func__); }
void sec_protocol_options_append_tls_ciphersuite_group(sec_protocol_options_t _Nonnull options, tls_ciphersuite_group_t group) { Stop(__func__); }
bool sec_protocol_options_are_equal(sec_protocol_options_t _Nonnull optionsA, sec_protocol_options_t _Nonnull optionsB) { Stop(__func__); }
tls_protocol_version_t sec_protocol_options_get_default_max_dtls_protocol_version(void) { Stop(__func__); }
tls_protocol_version_t sec_protocol_options_get_default_max_tls_protocol_version(void) { Stop(__func__); }
tls_protocol_version_t sec_protocol_options_get_default_min_dtls_protocol_version(void) { Stop(__func__); }
tls_protocol_version_t sec_protocol_options_get_default_min_tls_protocol_version(void) { Stop(__func__); }
void sec_protocol_options_set_challenge_block(sec_protocol_options_t _Nonnull options, sec_protocol_challenge_t _Nonnull challenge_block, dispatch_queue_t _Nonnull challenge_queue) { Stop(__func__); }
void sec_protocol_options_set_key_update_block(sec_protocol_options_t _Nonnull options, sec_protocol_key_update_t _Nonnull key_update_block, dispatch_queue_t _Nonnull key_update_queue) { Stop(__func__); }
void sec_protocol_options_set_local_identity(sec_protocol_options_t _Nonnull options, sec_identity_t _Nonnull identity) { Stop(__func__); }
void sec_protocol_options_set_max_tls_protocol_version(sec_protocol_options_t _Nonnull options, tls_protocol_version_t version) { Stop(__func__); }
void sec_protocol_options_set_min_tls_protocol_version(sec_protocol_options_t _Nonnull options, tls_protocol_version_t version) { Stop(__func__); }
void sec_protocol_options_set_peer_authentication_required(sec_protocol_options_t _Nonnull options, bool peer_authentication_required) { Stop(__func__); }
void sec_protocol_options_set_pre_shared_key_selection_block(sec_protocol_options_t _Nonnull options, sec_protocol_pre_shared_key_selection_t _Nonnull psk_selection_block, dispatch_queue_t _Nonnull psk_selection_queue) { Stop(__func__); }
void sec_protocol_options_set_tls_diffie_hellman_parameters(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull params) { Stop(__func__); }
void sec_protocol_options_set_tls_false_start_enabled(sec_protocol_options_t _Nonnull options, bool false_start_enabled) { Stop(__func__); }
void sec_protocol_options_set_tls_is_fallback_attempt(sec_protocol_options_t _Nonnull options, bool is_fallback_attempt) { Stop(__func__); }
void sec_protocol_options_set_tls_max_version(sec_protocol_options_t _Nonnull options, SSLProtocol version) { Stop(__func__); }
void sec_protocol_options_set_tls_min_version(sec_protocol_options_t _Nonnull options, SSLProtocol version) { Stop(__func__); }
void sec_protocol_options_set_tls_ocsp_enabled(sec_protocol_options_t _Nonnull options, bool ocsp_enabled) { Stop(__func__); }
void sec_protocol_options_set_tls_pre_shared_key_identity_hint(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull psk_identity_hint) { Stop(__func__); }
void sec_protocol_options_set_tls_renegotiation_enabled(sec_protocol_options_t _Nonnull options, bool renegotiation_enabled) { Stop(__func__); }
void sec_protocol_options_set_tls_resumption_enabled(sec_protocol_options_t _Nonnull options, bool resumption_enabled) { Stop(__func__); }
void sec_protocol_options_set_tls_sct_enabled(sec_protocol_options_t _Nonnull options, bool sct_enabled) { Stop(__func__); }
void sec_protocol_options_set_tls_server_name(sec_protocol_options_t _Nonnull options, const char * _Nonnull server_name) { Stop(__func__); }
void sec_protocol_options_set_tls_tickets_enabled(sec_protocol_options_t _Nonnull options, bool tickets_enabled) { Stop(__func__); }
void sec_protocol_options_set_verify_block(sec_protocol_options_t _Nonnull options, sec_protocol_verify_t _Nonnull verify_block, dispatch_queue_t _Nonnull verify_block_queue) { Stop(__func__); }
SecTrustRef _Nonnull sec_trust_copy_ref(sec_trust_t _Nonnull trust) { Stop(__func__); }
sec_trust_t _Nullable sec_trust_create(SecTrustRef _Nonnull trust) { Stop(__func__); }
