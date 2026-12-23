import Foundation
import MessageUI

// Mail and messages, against a build of this framework. The strings and the draft were recorded from Apple's MessageUI on macOS 27.0.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

/// Apple's answers go by the accounts of the Mac, and its controllers need an app.
let isApples = Bundle(for: MFMailComposeViewController.self).bundlePath.hasPrefix("/System/")

func constants() {
    check(MFMailComposeError.errorDomain == "MFMailComposeErrorDomain" && MFMailComposeError.sendFailed.rawValue == 1, "errors")
    check(MFMessageComposeViewControllerAttachmentURL == "__kMFMessageComposeViewControllerAttachmentURL", "a key")
    check(NSNotification.Name.MFMessageComposeViewControllerTextMessageAvailabilityDidChange.rawValue
          == "__kMFMessageComposeViewControllerTextMessageAvailabilityDidChangeNotification", "a notification")
    check(MFMailComposeResult.failed.rawValue == 3 && MessageComposeResult.failed.rawValue == 2, "results")
}

func draft() {
    let draft = MFMailDraft(subject: "Subject", body: NSAttributedString(string: "Text"), from: "a@example.com", to: ["b@example.com"], cc: [])
    check(draft.subject == "Subject" && draft.body.string == "Text" && draft.from == "a@example.com", "a draft")
    check(draft.to == ["b@example.com"] && draft.cc.isEmpty, "who a draft is for")
}

func answers() {
    guard !isApples else { return }
    check(!MFMailComposeViewController.canSendMail(), "no mail")
    check(!MFMessageComposeViewController.canSendText() && !MFMessageComposeViewController.canSendSubject(), "no messages")
    check(!MFMessageComposeViewController.canSendAttachments() && !MFMessageComposeViewController.isSupportedAttachmentUTI("public.jpeg"), "no files")
}

for test in [constants, draft, answers] { test() }
print("MessageUI tests passed")
