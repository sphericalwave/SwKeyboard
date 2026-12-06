#if os(macOS)
import AppKit
import SwiftUI

public extension View {
    /// A multi-line text field that gets taller as you type. On the Mac a
    /// vertical `TextField` doesn't re-measure while it's being edited, so it
    /// stays at its first height and scrolls. Here a hidden copy of the text
    /// sets the height (at least `minLines`, at most `maxLines`) and the
    /// field fills it. Pass the live text (the draft being typed). The hidden
    /// copy uses the environment font, so set `.font` outside this modifier.
    func growsWithText(_ text: String, minLines: Int = 1, maxLines: Int? = nil) -> some View {
        ZStack(alignment: .topLeading) {
            // The trailing space keeps a final empty line (after Return) tall.
            Text(text + " ")
                .lineLimit(maxLines)
            Text(String(repeating: "\n", count: max(minLines - 1, 0)) + " ")
        }
        // Wrap a little before the field does, so a line is never cut off.
        .padding(.horizontal, 3)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
        .hidden()
        .accessibilityHidden(true)
        .overlay(alignment: .topLeading) {
            frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    /// Multi-line fields: Return starts a new line (as on iPhone) instead of
    /// ending the edit. The text saves when you click or Tab out.
    func returnAddsLine() -> some View {
        onKeyPress(keys: [.return]) { press in
            guard press.modifiers.isEmpty else { return .ignored }
            // Key presses arrive during a view update; act on the next turn.
            DispatchQueue.main.async {
                NSApp.sendAction(#selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)), to: nil, from: nil)
            }
            return .handled
        }
    }
}
#endif
