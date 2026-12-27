import Foundation

@objc @implementation
extension UIPreviewAction {
    @nonobjc final var titleValue = ""
    @nonobjc final var styleValue: UIPreviewAction.Style = .default
    @nonobjc final var block: (any UIPreviewActionItem, UIViewController) -> Void = { _, _ in }

    /// Gives the action its title, style and block.
    @objc(_compatConfigureWithTitle:style:handler:)
    func _compatConfigure(withTitle title: String, style: UIPreviewAction.Style, handler: @escaping (UIPreviewAction, UIViewController) -> Void) {
        titleValue = title
        styleValue = style
        block = { action, controller in handler(action as! UIPreviewAction, controller) }
    }

    /// The text shown.
    @objc var title: String { titleValue }

    /// The block run when the action is chosen.
    @objc var handler: (any UIPreviewActionItem, UIViewController) -> Void { block }

    /// A new action with the same title, style and block.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIPreviewAction
        copy.titleValue = titleValue
        copy.styleValue = styleValue
        copy.block = block
        return copy
    }
}

@objc @implementation
extension UIPreviewActionGroup {
    @nonobjc final var titleValue = ""
    @nonobjc final var styleValue: UIPreviewAction.Style = .default
    @nonobjc final var actionList: [UIPreviewAction] = []

    /// Gives the group its title, style and actions.
    @objc(_compatConfigureWithTitle:style:actions:)
    func _compatConfigure(withTitle title: String, style: UIPreviewAction.Style, actions: [UIPreviewAction]) {
        titleValue = title
        styleValue = style
        actionList = actions
    }

    /// The text shown.
    @objc var title: String { titleValue }

    /// The group's actions.
    @objc var _compatActions: [UIPreviewAction] { actionList }

    /// The group's style.
    @objc var _compatStyle: UIPreviewAction.Style { styleValue }

    /// A new group with the same title, style and actions.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIPreviewActionGroup
        copy.titleValue = titleValue
        copy.styleValue = styleValue
        copy.actionList = actionList
        return copy
    }
}

@objc @implementation
extension UIPreviewInteraction {
    @nonobjc final weak var viewValue: UIView?

    /// An interaction over a view's touches. Previews are made from the force
    /// of a touch; a screen without force touch never starts one, so the
    /// delegate is only told of cancelling.
    @objc(initWithView:) init(view: UIView) {
        viewValue = view
        super.init()
    }

    /// An interaction over no view.
    @objc override init() {
        super.init()
    }

    /// The view whose touches are read.
    @objc weak var view: UIView? { viewValue }

    /// The object told of the press.
    @objc weak var delegate: (any UIPreviewInteractionDelegate)?

    /// Where the press began; with no press under way, the view's origin in
    /// the coordinate space.
    @objc(locationInCoordinateSpace:) func location(in coordinateSpace: (any UICoordinateSpace)?) -> CGPoint {
        guard let view, let coordinateSpace else { return .zero }
        return view.convert(CGPoint.zero, to: coordinateSpace)
    }

    /// Ends the press, telling the delegate it was cancelled.
    @objc(cancelInteraction) func cancel() {
        delegate?.previewInteractionDidCancel(self)
    }
}

@objc(UIPreviewActions) @implementation
extension UIViewController {
    /// No actions unless a subclass gives some.
    @objc var previewActionItems: [any UIPreviewActionItem] { [] }
}
