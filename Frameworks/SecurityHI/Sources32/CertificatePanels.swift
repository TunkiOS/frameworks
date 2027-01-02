// SecCertificateSupport.h in the 32-bit SecurityHI on Linux: the panels and
// sheets that let the user pick an identity, look at a certificate or edit a
// trust. There is no panel to show, so each ends as if the user cancelled
// it: userCanceledErr, with no identity chosen and the trust as it was. A
// sheet isn't begun, so no event comes to its target afterwards.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// userCanceledErr.
private let userCanceled: Int32 = -128

/// SecChooseIdentity: userCanceledErr, with no identity given back.
@c(SecChooseIdentity)
public func secChooseIdentity(_ displayInfo: UnsafeRawPointer?, _ identities: UnsafeRawPointer?,
                              _ identity: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    identity?.pointee = nil
    return userCanceled
}

/// SecChooseIdentityAsSheet: userCanceledErr; the target gets no event.
@c(SecChooseIdentityAsSheet)
public func secChooseIdentityAsSheet(_ parentWindow: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ displayInfo: UnsafeRawPointer?,
                                     _ identities: UnsafeRawPointer?) -> Int32 { userCanceled }

/// SecDisplayCertificate: userCanceledErr.
@c(SecDisplayCertificate)
public func secDisplayCertificate(_ certificate: UnsafeRawPointer?, _ keychainList: UnsafeRawPointer?) -> Int32 { userCanceled }

/// SecDisplayCertificateGroup: userCanceledErr.
@c(SecDisplayCertificateGroup)
public func secDisplayCertificateGroup(_ certificates: UnsafeRawPointer?, _ keychainList: UnsafeRawPointer?) -> Int32 { userCanceled }

/// SecEditTrust: userCanceledErr, with the trust as it was.
@c(SecEditTrust)
public func secEditTrust(_ displayInfo: UnsafeRawPointer?, _ trust: UnsafeRawPointer?) -> Int32 { userCanceled }

/// SecEditTrustAsSheet: userCanceledErr; the target gets no event.
@c(SecEditTrustAsSheet)
public func secEditTrustAsSheet(_ parentWindow: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ displayInfo: UnsafeRawPointer?,
                                _ trust: UnsafeRawPointer?) -> Int32 { userCanceled }
#endif
