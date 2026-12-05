import Foundation
import CoreGraphics

/// How big the panel may be on the screen it opens on. NSPopover takes whatever size it is given, and
/// moves a panel that is too tall up past the top of the screen, so the size has to be capped here.
enum PanelFit {
    /// Room for the popover's arrow and frame, plus a small gap to the Dock.
    static let margin: CGFloat = 34

    /// `visibleHeight`: the screen without menu bar and Dock (nil = unknown).
    /// `legacyScroller`: width of an always-visible scroll bar, 0 when scroll bars overlay the content.
    static func size(natural: CGSize, visibleHeight: CGFloat?, legacyScroller: CGFloat) -> CGSize {
        guard let v = visibleHeight, natural.height > v - margin else { return natural }
        return CGSize(width: natural.width + legacyScroller, height: max(200, v - margin))
    }
}
