#if !os(macOS)
import SwiftUI

public extension View {
    /// A multi-line text field (`TextField(axis: .vertical)`) that gets taller
    /// as you type, from `minLines` up to `maxLines` (no cap when nil). iOS
    /// vertical text fields re-measure while editing, so a line limit is
    /// enough; `fixedSize` stops a Form row proposing a fixed height and
    /// cutting long text off. `text` is only read on the Mac.
    @ViewBuilder
    func growsWithText(_ text: String, minLines: Int = 1, maxLines: Int? = nil) -> some View {
        if let maxLines {
            lineLimit(minLines...max(minLines, maxLines))
                .fixedSize(horizontal: false, vertical: true)
        } else {
            lineLimit(minLines...)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Multi-line fields: Return starts a new line. iOS already does that for
    /// vertical text fields, so this is a no-op (the Mac version isn't).
    func returnAddsLine() -> some View { self }
}
#endif
