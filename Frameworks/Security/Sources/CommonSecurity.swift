#if os(macOS)
import Foundation

// The Common Data Security Architecture under the older functions. There is none here: no handle is ever given out, so that every handle
// a program has isn't valid, and it gets the errors for that.

private let invalidContext: Int32 = -2_147_418_048, invalidProvider: Int32 = -2_147_416_000, invalidLibrary: Int32 = -2_147_417_855

@_cdecl("SecKeyGetCSPHandle") public func keyProvider(_ key: AnyObject?, _ handle: UnsafeMutableRawPointer?) -> OSStatus { errSecUnimplemented }
@_cdecl("SecKeyGetCSSMKey") public func oldKey(_ key: AnyObject?, _ result: UnsafeMutableRawPointer?) -> OSStatus { errSecUnimplemented }
@_cdecl("SecKeyGetCredentials")
public func keyCredentials(_ key: AnyObject?, _ operation: Int32, _ type: UInt32, _ result: UnsafeMutableRawPointer?) -> OSStatus { errSecUnimplemented }
@_cdecl("SecCertificateGetCLHandle") public func certificateLibrary(_ certificate: AnyObject?, _ handle: UnsafeMutableRawPointer?) -> OSStatus { errSecUnimplemented }
@_cdecl("SecCertificateGetSubject") public func oldSubject(_ certificate: AnyObject?, _ result: UnsafeMutableRawPointer?) -> OSStatus { errSecUnimplemented }

@_cdecl("CSSM_CSP_CreateSignatureContext")
public func createSignatureContext(_ provider: Int, _ algorithm: UInt32, _ credentials: UnsafeRawPointer?, _ key: UnsafeRawPointer?,
                                   _ result: UnsafeMutableRawPointer?) -> Int32 { invalidProvider }
@_cdecl("CSSM_UpdateContextAttributes") public func updateContext(_ context: Int, _ count: UInt32, _ attributes: UnsafeRawPointer?) -> Int32 { invalidContext }
@_cdecl("CSSM_DeleteContext") public func deleteContext(_ context: Int) -> Int32 { invalidContext }
@_cdecl("CSSM_SignData")
public func sign(_ context: Int, _ data: UnsafeRawPointer?, _ count: UInt32, _ digest: UInt32, _ signature: UnsafeMutableRawPointer?) -> Int32 { invalidContext }
@_cdecl("CSSM_CL_CertCache") public func cacheCertificate(_ library: Int, _ certificate: UnsafeRawPointer?, _ result: UnsafeMutableRawPointer?) -> Int32 { invalidLibrary }
@_cdecl("CSSM_CL_CertGetFirstCachedFieldValue")
public func firstField(_ library: Int, _ certificate: Int, _ field: UnsafeRawPointer?, _ results: UnsafeMutableRawPointer?, _ count: UnsafeMutableRawPointer?,
                       _ value: UnsafeMutableRawPointer?) -> Int32 { invalidLibrary }
@_cdecl("CSSM_CL_CertAbortQuery") public func abortQuery(_ library: Int, _ results: Int) -> Int32 { invalidLibrary }
@_cdecl("CSSM_CL_CertAbortCache") public func abortCache(_ library: Int, _ certificate: Int) -> Int32 { invalidLibrary }
@_cdecl("CSSM_CL_FreeFieldValue") public func freeField(_ library: Int, _ field: UnsafeRawPointer?, _ value: UnsafeMutableRawPointer?) -> Int32 { invalidLibrary }
#endif
