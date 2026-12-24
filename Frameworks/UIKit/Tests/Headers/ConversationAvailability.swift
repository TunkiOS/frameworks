import UIKit

// The conversation classes a reply's text input is given, and the suggestions it gets back, are declared for
// iOS 18.4 and not at all for Mac Catalyst, and their object properties are not optional. The SDK's UIKit and
// this repository's give the same diagnostics for each. Scripts/test-uikit-headers.sh reads the expectations
// marked catalyst on Mac Catalyst and those marked ios on iOS and its simulator.

#if targetEnvironment(macCatalyst)
func conversationsOnMacCatalyst() {
    _ = UIConversationContext.self // expected-catalyst-error {{'UIConversationContext' is unavailable in Mac Catalyst}}
    _ = UIConversationContext.Entry.self // expected-catalyst-error {{'UIConversationContext' is unavailable in Mac Catalyst}}
    _ = UIMailConversationContext.self // expected-catalyst-error {{'UIMailConversationContext' is unavailable in Mac Catalyst}}
    _ = UIMailConversationContext.MailEntry.Kind.personal // expected-catalyst-error {{'UIMailConversationContext' is unavailable in Mac Catalyst}}
    _ = UIMessageConversationContext.self // expected-catalyst-error {{'UIMessageConversationContext' is unavailable in Mac Catalyst}}
    _ = UIMessageConversationContext.MessageEntry.DataKind.text // expected-catalyst-error {{'UIMessageConversationContext' is unavailable in Mac Catalyst}}
    _ = UIInputSuggestion.self // expected-catalyst-error {{'UIInputSuggestion' is unavailable in Mac Catalyst}}
    _ = UISmartReplySuggestion.self // expected-catalyst-error {{'UISmartReplySuggestion' is unavailable in Mac Catalyst}}
}
#else
func conversationsBeforeTheirRelease() { // expected-ios-note 3 {{add '@available' attribute to enclosing global function}}
    _ = UIConversationContext.self // expected-ios-error {{'UIConversationContext' is only available in iOS 18.4 or newer}} expected-ios-note {{add 'if #available' version check}}
    _ = UIMailConversationContext.MailEntry.Kind.personal // expected-ios-error {{'UIMailConversationContext' is only available in iOS 18.4 or newer}} expected-ios-note {{add 'if #available' version check}}
    _ = UISmartReplySuggestion.self // expected-ios-error {{'UISmartReplySuggestion' is only available in iOS 18.4 or newer}} expected-ios-note {{add 'if #available' version check}}
}

@available(iOS 18.4, *)
func conversationValues(_ context: UIMailConversationContext, _ entry: UIMessageConversationContext.MessageEntry, _ reply: UISmartReplySuggestion) {
    _ = context.threadIdentifier?.count // expected-ios-error {{cannot use optional chaining on non-optional value of type 'String'}}
    _ = context.entries?.count // expected-ios-error {{cannot use optional chaining on non-optional value of type '[UIConversationContext.Entry]'}}
    _ = context.responseSubject?.count // expected-ios-error {{cannot use optional chaining on non-optional value of type 'String'}}
    _ = entry.text?.count // expected-ios-error {{cannot use optional chaining on non-optional value of type 'String'}}
    _ = entry.sentDate?.timeIntervalSince1970 // expected-ios-error {{cannot use optional chaining on non-optional value of type 'Date'}}
    _ = entry.replyThreadIdentifier?.count
    _ = reply.smartReply?.count // expected-ios-error {{cannot use optional chaining on non-optional value of type 'String'}}
}
#endif
