import AppIntents
import UIKit

final class NoteListViewController: UITableViewController, UITableViewAppIntentsDataSource {
    private var notes: [NoteRecord] = []
    var onSelect: ((NoteRecord) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "備忘錄"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "note")
        tableView.appIntentsDataSource = self
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    func reload() {
        Task {
            notes = await NoteStore.shared.allNotes()
            tableView.reloadData()
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        notes.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let note = notes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "note", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = note.isPinned ? "📌 \(note.title)" : note.title
        content.secondaryText = note.body
        content.secondaryTextProperties.numberOfLines = 2
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        // Per-row annotation: Siri can resolve "這則" / "第三則" for visible rows.
        cell.appEntityIdentifier = EntityIdentifier(for: NoteEntity.self, identifier: note.id)
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let note = notes[indexPath.row]
        if let onSelect {
            onSelect(note)
        } else {
            navigationController?.pushViewController(NoteDetailViewController(noteID: note.id), animated: true)
        }
    }

    /// Collection/table annotation API: the system can lazily ask for identifiers,
    /// including rows that have scrolled off screen.
    func tableView(_ tableView: UITableView, appEntityIdentifierForRowAt indexPath: IndexPath) -> EntityIdentifier? {
        guard notes.indices.contains(indexPath.row) else { return nil }
        return EntityIdentifier(for: NoteEntity.self, identifier: notes[indexPath.row].id)
    }
}
