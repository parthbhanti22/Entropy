import SwiftUI
import PencilKit

// MARK: - STORE

class EntropyStore: ObservableObject {
    @Published var shelves: [EntropyShelf] = []
    
    // Navigation Path State
    @Published var path = NavigationPath()
    
    init() {
        // Create Initial Mock Data
        let samplePage = PKDrawing().dataRepresentation()
        let primeTimeline = EntropyTimeline(name: "Prime Timeline", pages: [samplePage])
        let note = EntropyNote(title: "Quantum Mechanics I", timelines: [primeTimeline], activeTimelineId: primeTimeline.id)
        let catalog = EntropyCatalog(title: "Physics 101", notes: [note])
        let shelf = EntropyShelf(title: "Fall 2026", catalogs: [catalog], coverColor: "DeepPurple")
        
        self.shelves = [shelf]
    }
    
    // MARK: - CRUD OPERATIONS
    
    func addShelf(title: String) {
        let colors = ["DeepPurple", "MidnightBlue", "CosmicRed", "NebulaGreen"]
        let shelf = EntropyShelf(title: title, catalogs: [], coverColor: colors.randomElement() ?? "DeepPurple")
        shelves.append(shelf)
    }
    
    func addCatalog(to shelfId: UUID, title: String) {
        guard let index = shelves.firstIndex(where: { $0.id == shelfId }) else { return }
        let newCatalog = EntropyCatalog(title: title, notes: [])
        shelves[index].catalogs.append(newCatalog)
    }
    
    func addNote(to shelfId: UUID, catalogId: UUID, title: String) {
        guard let shelfIndex = shelves.firstIndex(where: { $0.id == shelfId }),
              let catalogIndex = shelves[shelfIndex].catalogs.firstIndex(where: { $0.id == catalogId }) else { return }
        
        let samplePage = PKDrawing().dataRepresentation()
        let primeTimeline = EntropyTimeline(name: "Prime Timeline", pages: [samplePage])
        let newNote = EntropyNote(title: title, timelines: [primeTimeline], activeTimelineId: primeTimeline.id)
        
        shelves[shelfIndex].catalogs[catalogIndex].notes.append(newNote)
    }
    
    func addPage(to noteId: UUID, in shelfId: UUID, catalogId: UUID) {
        guard let shelfIndex = shelves.firstIndex(where: { $0.id == shelfId }),
              let catalogIndex = shelves[shelfIndex].catalogs.firstIndex(where: { $0.id == catalogId }),
              let noteIndex = shelves[shelfIndex].catalogs[catalogIndex].notes.firstIndex(where: { $0.id == noteId }),
              let timelineIndex = shelves[shelfIndex].catalogs[catalogIndex].notes[noteIndex].timelines.firstIndex(where: { $0.id == shelves[shelfIndex].catalogs[catalogIndex].notes[noteIndex].activeTimelineId }) 
        else { return }
        
        let newPage = PKDrawing().dataRepresentation()
        shelves[shelfIndex].catalogs[catalogIndex].notes[noteIndex].timelines[timelineIndex].pages.append(newPage)
        print("Page added! Total pages: \(shelves[shelfIndex].catalogs[catalogIndex].notes[noteIndex].timelines[timelineIndex].pages.count)")
    }
    
    // MARK: - DELETION OPERATIONS
    
    func deleteShelf(_ shelf: EntropyShelf) {
        if let index = shelves.firstIndex(where: { $0.id == shelf.id }) {
            shelves.remove(at: index)
        }
    }
    
    func deleteCatalog(_ catalog: EntropyCatalog, in shelfId: UUID) {
        if let shelfIndex = shelves.firstIndex(where: { $0.id == shelfId }),
           let catalogIndex = shelves[shelfIndex].catalogs.firstIndex(where: { $0.id == catalog.id }) {
            shelves[shelfIndex].catalogs.remove(at: catalogIndex)
        }
    }
    
    func deleteNote(_ note: EntropyNote, in shelfId: UUID, catalogId: UUID) {
        if let shelfIndex = shelves.firstIndex(where: { $0.id == shelfId }),
           let catalogIndex = shelves[shelfIndex].catalogs.firstIndex(where: { $0.id == catalogId }),
           let noteIndex = shelves[shelfIndex].catalogs[catalogIndex].notes.firstIndex(where: { $0.id == note.id }) {
            shelves[shelfIndex].catalogs[catalogIndex].notes.remove(at: noteIndex)
        }
    }
    
    // Helper to get binding for the active note in the editor
    func binding(for shelfId: UUID, catalogId: UUID, noteId: UUID) -> Binding<EntropyNote>? {
        guard let shelfIndex = shelves.firstIndex(where: { $0.id == shelfId }),
              let catalogIndex = shelves[shelfIndex].catalogs.firstIndex(where: { $0.id == catalogId }),
              let noteIndex = shelves[shelfIndex].catalogs[catalogIndex].notes.firstIndex(where: { $0.id == noteId }) else {
            return nil
        }
        
        return Binding(
            get: { self.shelves[shelfIndex].catalogs[catalogIndex].notes[noteIndex] },
            set: { self.shelves[shelfIndex].catalogs[catalogIndex].notes[noteIndex] = $0 }
        )
    }
}
