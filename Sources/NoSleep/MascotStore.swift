import AppKit
import NoSleepCore
import Observation
import UniformTypeIdentifiers

/// Which mascot is picked, and the ones imported from files. An import is a
/// copy in Application Support, checked by `MascotFile`; nothing is uploaded.
@MainActor @Observable
final class MascotStore {
    private(set) var imported: [Mascot] = []
    private(set) var selected = Mascot.cat
    /// Why the last import or export didn't work, for Settings.
    private(set) var problem: String?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let directory: URL
    private static let key = "mascot"
    /// Set before an imported mascot's file name, so none can pass for a built-in one.
    private static let prefix = "imported:"

    init(
        defaults: UserDefaults = .standard,
        directory: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NoSleep/Mascots")
    ) {
        self.defaults = defaults
        self.directory = directory
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        imported = files.filter { $0.pathExtension == "json" }
            .compactMap { file in
                (try? Data(contentsOf: file)).flatMap { try? MascotFile.read($0, id: Self.prefix + file.lastPathComponent) }
            }
        sortImported()
        // One whose file is gone falls back to the cat.
        selected = find(defaults.string(forKey: Self.key)) ?? .cat
        #if DEBUG
        // `NOSLEEP_MASCOT=<id>` or a path to a mascot file, for the probes and snapshots.
        if let wanted = ProcessInfo.processInfo.environment["NOSLEEP_MASCOT"] {
            if let mascot = find(wanted) {
                selected = mascot
            } else {
                do {
                    selected = try MascotFile.read(Data(contentsOf: URL(fileURLWithPath: wanted)), id: wanted)
                } catch {
                    print("NOSLEEP_MASCOT: \(error.localizedDescription)")
                }
            }
        }
        #endif
    }

    func select(_ id: String) {
        problem = nil
        selected = find(id) ?? .cat
        defaults.set(selected.id, forKey: Self.key)
    }

    func chooseFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.prompt = "Import"
        panel.message = "Choose a mascot.json made with the starter kit."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        importFile(url)
    }

    /// Copies a mascot in and picks it. One of the same name is replaced, so
    /// a drawing can be corrected and imported again.
    func importFile(_ url: URL) {
        do {
            let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            // Checked before reading: the wrong file may be a very large one.
            let data = size > MascotFile.maxBytes ? Data(count: MascotFile.maxBytes + 1) : try Data(contentsOf: url)
            let name = Self.fileName(for: try MascotFile.read(data, id: "").name)
            let mascot = try MascotFile.read(data, id: Self.prefix + name)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: directory.appendingPathComponent(name), options: .atomic)
            imported.removeAll { $0.id == mascot.id }
            imported.append(mascot)
            sortImported()
            select(mascot.id)
        } catch {
            problem = error.localizedDescription
        }
    }

    /// Takes the picked mascot out, back to the cat. Its file goes to the Trash.
    func removeSelected() {
        guard selected.id.hasPrefix(Self.prefix) else { return }
        do {
            try FileManager.default.trashItem(
                at: directory.appendingPathComponent(String(selected.id.dropFirst(Self.prefix.count))), resultingItemURL: nil
            )
            imported.removeAll { $0.id == selected.id }
            select(Mascot.cat.id)
        } catch {
            problem = error.localizedDescription
        }
    }

    /// Writes the guide, the blank mascot and an example where the user says.
    func saveKit() {
        problem = nil
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "NoSleep Mascot Kit"
        panel.message = "A folder with a guide for your AI agent, a blank mascot and an example."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            guard let kit = Bundle.main.url(forResource: "MascotKit", withExtension: nil) else { throw CocoaError(.fileNoSuchFile) }
            // The save panel has already asked about replacing one that is there.
            if FileManager.default.fileExists(atPath: url.path) { try FileManager.default.trashItem(at: url, resultingItemURL: nil) }
            try FileManager.default.copyItem(at: kit, to: url)
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            problem = "Couldn't save the starter kit: \(error.localizedDescription)"
        }
    }

    private func find(_ id: String?) -> Mascot? {
        (Mascot.builtIn + imported).first { $0.id == id }
    }

    private func sortImported() {
        imported.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The name in lower case, less what would make it a path or a hidden file.
    private static func fileName(for name: String) -> String {
        var safe = name.lowercased()
        for character in ["/", ":", "\0"] { safe = safe.replacingOccurrences(of: character, with: "-") }
        return (safe.hasPrefix(".") ? "-" : "") + safe + ".json"
    }
}
