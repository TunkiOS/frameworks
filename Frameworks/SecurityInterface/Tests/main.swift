import Cocoa
import SecurityInterface

// The certificate panels, against a build of this framework. The defaults were recorded from Apple's on macOS 27.0.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

/// Apple's panels would be shown.
let isApples = Bundle(for: SFCertificatePanel.self).bundlePath.hasPrefix("/System/")
_ = NSApplication.shared
NSApp.setActivationPolicy(.prohibited)

final class SheetDelegate: NSObject {
    var answers: [Int] = []
    var context: UnsafeMutableRawPointer?
    @objc func panel(_ panel: NSPanel, ended answer: Int, context: UnsafeMutableRawPointer?) {
        check(Thread.isMainThread, "the main thread")
        answers.append(answer)
        self.context = context
    }
}

func values() {
    let panel: SFCertificatePanel = SFCertificatePanel.shared(), trust: SFCertificateTrustPanel = SFCertificateTrustPanel.shared()
    check(panel === (SFCertificatePanel.shared() as SFCertificatePanel) && trust === (SFCertificateTrustPanel.shared() as SFCertificateTrustPanel) && panel !== trust, "one of each")
    for panel in [panel, trust] {
        check(panel.policies().count == 1 && panel.showsHelp() && panel.helpAnchor() == nil && panel.certificateView() == nil, "defaults")
        let policy = SecPolicyCreateBasicX509()
        panel.setPolicies(policy)
        check(panel.policies().count == 1, "one policy")
        panel.setPolicies([policy, policy])
        check(panel.policies().count == 2, "policies")
        panel.setShowsHelp(false)
        panel.setHelpAnchor("anchor")
        check(!panel.showsHelp() && panel.helpAnchor() == "anchor", "help")
    }
    let choose: SFChooseIdentityPanel = SFChooseIdentityPanel.shared()
    check(choose.identity() == nil && !choose.showsHelp() && choose.helpAnchor() == nil && choose.domain() == nil, "the identity panel")
    choose.setDomain("example.com")
    check(choose.domain() == "example.com", "a domain")
}

func view() {
    let view = SFCertificateView(frame: NSRect(x: 0, y: 0, width: 300, height: 200))
    check(view.certificate() == nil && view.policies().count == 1, "a view")
    check(!view.isEditable() && !view.isTrustDisplayed() && view.detailsDisplayed() && !view.detailsDisclosed() && !view.policiesDisclosed(), "off")
    view.setEditableTrust(true)
    view.setDisplayTrust(true)
    view.setDetailsDisclosed(true)
    view.setPoliciesDisclosed(true)
    check(view.isEditable() && view.isTrustDisplayed() && view.detailsDisclosed() && view.policiesDisclosed(), "on")
}

func panels() {
    guard !isApples else { return }
    let delegate = SheetDelegate(), selector = #selector(SheetDelegate.panel(_:ended:context:))
    let panel: SFCertificatePanel = SFCertificatePanel.shared(), trust: SFCertificateTrustPanel = SFCertificateTrustPanel.shared(), choose: SFChooseIdentityPanel = SFChooseIdentityPanel.shared()
    check(panel.runModal(forCertificates: [], showGroup: false) == NSApplication.ModalResponse.OK.rawValue, "closed")
    check(trust.runModal(for: nil, message: "?") == NSApplication.ModalResponse.cancel.rawValue, "not trusted")
    check(choose.runModal(forIdentities: [], message: "?") == NSApplication.ModalResponse.cancel.rawValue && choose.identity() == nil, "not chosen")
    let context = UnsafeMutableRawPointer(bitPattern: 8)
    panel.beginSheet(for: nil, modalDelegate: delegate, didEnd: selector, contextInfo: context, certificates: [], showGroup: false)
    trust.beginSheet(for: nil, modalDelegate: delegate, didEnd: selector, contextInfo: context, trust: nil, message: "?")
    choose.beginSheet(for: nil, modalDelegate: delegate, didEnd: selector, contextInfo: context, identities: [], message: "?")
    check(delegate.answers.isEmpty, "not at once")
    let end = Date(timeIntervalSinceNow: 60)
    while delegate.answers.count < 3 && Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(delegate.answers == [1, 0, 0] && delegate.context == context, "sheets end")
}

for test in [values, view, panels] { test() }
print("SecurityInterface tests passed")
