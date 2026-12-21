import AppIntents
import SwiftUI

// MARK: - Siri card snippet (the ONLY SwiftUI in this app)
//
// The rest of HeySiri is 100% UIKit. Apple's `CardSnippet` API requires a SwiftUI
// `View` because the system archives that view and shows it inside Siri / the
// conversation transcript, even when the app is not running.
//
// Official 27.3 adoption:
// ```
// extension NoteEntity: SnippetRepresentableEntity {
//     static var snippet: some EntitySnippetContent<NoteEntity> {
//         CardSnippet(supportedFamilies: [.standard, .compact]) { note, context in
//             NoteSnippetCard(note: note, family: context.family)
//         }
//     }
// }
// ```
//
// This file is isolated under Capabilities/05 so a UIKit codebase can copy the
// pattern without converting any app screens to SwiftUI.

#if HEYSIRI_SIRI_AI_SDK
extension NoteEntity: SnippetRepresentableEntity {
    static var snippet: some EntitySnippetContent<NoteEntity> {
        CardSnippet(supportedFamilies: [.standard, .compact]) { note, _ in
            NoteSnippetCard(note: note)
        }
    }
}

struct NoteSnippetCard: View {
    let note: NoteEntity

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(String(note.name.characters))
                    .font(.headline)
                Spacer()
                if note.isPinned {
                    Text("釘選")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.yellow.opacity(0.25), in: Capsule())
                }
            }
            Text(note.content.map { String($0.characters) } ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(4)
            if let folder = note.folder {
                Text(folder.name)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
    }
}
#else
/// Placeholder so the 27.2 SDK build still contains the documented 27.3 snippet
/// source above. Compile with Xcode 27.3+ to emit the real `CardSnippet`.
enum NoteSnippetCardUnavailableOnThisSDK {
    static let reason = "CardSnippet / SnippetRepresentableEntity require iOS 27.3 SDK."
}
#endif
