import AppKit

/// A piece of Liquid Glass where the system has it (macOS 26), the translucent popover material
/// on macOS 15. A view that holds the glass instead of being it: NSGlassEffectView cannot be the
/// superclass of anything in an app that also runs on macOS 15, and the SDK before Xcode 26
/// does not know it at all.
@MainActor
class GlassView: NSView {
    enum Style { case regular, clear }

    /// Whether this Mac (and the SDK the app was built with) has Liquid Glass.
    nonisolated static let isAvailable: Bool = {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) { return true }
        #endif
        return false
    }()

    /// The system's view that draws the material; it fills this one.
    let effect: NSView

    override init(frame: NSRect) {
        effect = Self.makeEffect()
        super.init(frame: frame)
        effect.frame = bounds
        effect.autoresizingMask = [.width, .height]
        addSubview(effect)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private static func makeEffect() -> NSView {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) { return NSGlassEffectView() }
        #endif
        let v = NSVisualEffectView()
        v.material = .popover
        v.state = .active
        v.wantsLayer = true
        v.layer?.masksToBounds = true
        return v
    }

    var cornerRadius: CGFloat = 0 {
        didSet {
            #if compiler(>=6.2)
            if #available(macOS 26.0, *), let glass = effect as? NSGlassEffectView {
                glass.cornerRadius = cornerRadius
                return
            }
            #endif
            effect.layer?.cornerRadius = cornerRadius
        }
    }

    /// Only Liquid Glass has the two; the material of macOS 15 looks the same in both.
    var style: Style = .regular {
        didSet {
            #if compiler(>=6.2)
            if #available(macOS 26.0, *), let glass = effect as? NSGlassEffectView {
                glass.style = style == .clear ? .clear : .regular
            }
            #endif
        }
    }

    /// What stands on the glass, filling it.
    var contentView: NSView? {
        didSet {
            #if compiler(>=6.2)
            if #available(macOS 26.0, *), let glass = effect as? NSGlassEffectView {
                glass.contentView = contentView
                return
            }
            #endif
            oldValue?.removeFromSuperview()
            guard let contentView else { return }
            contentView.frame = effect.bounds
            contentView.autoresizingMask = [.width, .height]
            effect.addSubview(contentView)
        }
    }
}
