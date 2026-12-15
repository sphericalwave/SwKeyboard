import SwiftUI

/// A web-link entry field that shows the whole link. Long links wrap onto more
/// lines (up to `maxLines`, then the field scrolls) instead of scrolling
/// sideways in a single line, and an Open button sits beside the text once it
/// parses as a link.
///
/// A link never contains a line break, so Return ends editing on both
/// platforms, and pasted text has its line breaks and surrounding spaces
/// removed. iPhone gets the URL keyboard with no auto-capitalisation or
/// correction; the Mac gets a hover tip on the Open button.
public struct LinkField: View {
    @Binding private var text: String
    private let prompt: String
    private let maxLines: Int?

    @FocusState private var isFocused: Bool

    /// - Parameters:
    ///   - prompt: Placeholder shown while the field is empty.
    ///   - maxLines: Taller than this and the field scrolls. nil = no cap.
    public init(text: Binding<String>, prompt: String = "Link (optional)", maxLines: Int? = 6) {
        _text = text
        self.prompt = prompt
        self.maxLines = maxLines
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 6) {
            // A Mac Form shows the title as a label beside the field, squeezing the
            // link past its border; hide it and show the prompt as placeholder.
            TextField(prompt, text: $text, prompt: Text(prompt), axis: .vertical)
                .labelsHidden()
                .multilineTextAlignment(.leading)
                .growsWithText(text, minLines: 1, maxLines: maxLines)
                .linkKeyboard()
                .focused($isFocused)
                .onChange(of: text) { _, new in
                    let cleaned = Self.clean(new)
                    guard cleaned != new else { return }
                    // Return typed at the end (iPhone): finish editing.
                    if new.hasSuffix("\n") { isFocused = false }
                    text = cleaned
                }
            if let url = Self.url(from: text) {
                Link(destination: url) {
                    Image(systemName: "arrow.up.right.square")
                        .frame(minWidth: 28, minHeight: 22)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("Open link")
                .accessibilityLabel("Open link")
            }
        }
        .multilineFieldBorder()
    }

    /// Text with line breaks removed and outer spaces trimmed; returned
    /// unchanged when there's nothing to fix, so typing isn't disturbed.
    static func clean(_ text: String) -> String {
        guard text.contains(where: \.isNewline) else { return text }
        return text.filter { !$0.isNewline }.trimmingCharacters(in: .whitespaces)
    }

    /// A link the system can open; prepends `https://` to a bare host like `apple.com`.
    static func url(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let u = URL(string: trimmed), u.scheme != nil { return u }
        return URL(string: "https://\(trimmed)")
    }
}

private extension View {
    /// Keyboard settings for typing a link: URL keyboard on iPhone, and no
    /// auto-correction anywhere.
    @ViewBuilder
    func linkKeyboard() -> some View {
        #if canImport(UIKit)
        self.keyboardType(.URL)
            .textContentType(.URL)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.done)
        #else
        self.autocorrectionDisabled()
        #endif
    }
}

#if DEBUG
#Preview("LinkField") {
    Form {
        LinkField(text: .constant("https://www.amazon.ca/DJI-Essential-Waterproof-Performance-Long-Lasting/dp/B0DS2B3P2B"))
        LinkField(text: .constant(""))
    }
}
#endif
