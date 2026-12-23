import Foundation

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIMainMenuSystem {
    /// The main menu system.
    ///
    /// QUIRK: the same object as `UIMenuSystem.main`; observed on Mac
    /// Catalyst 27.0, pinned by `testMainMenuSystem`.
    @objc(sharedSystem) class var shared: UIMainMenuSystem { UIMenuSystem.main as! UIMainMenuSystem }

    /// Keeps both and builds the menu bar again when next asked for it. The
    /// handler is not called here.
    ///
    /// QUIRK: the handler is not called before this returns; observed on
    /// Mac Catalyst 27.0, pinned by `testMainMenuSystem`.
    @objc(setBuildConfiguration:buildHandler:)
    func __setBuild(_ configuration: UIMainMenuSystem.Configuration, buildHandler: ((any UIMenuBuilder) -> Void)?) {
        systemRecord.configuration = configuration
        systemRecord.buildHandler = buildHandler
        setNeedsRebuild()
    }

    /// The configuration last set.
    @objc var _compatConfiguration: UIMainMenuSystem.Configuration? { systemRecord.configuration as? UIMainMenuSystem.Configuration }
}
