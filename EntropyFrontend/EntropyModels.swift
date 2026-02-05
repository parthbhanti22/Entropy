import SwiftUI
import PencilKit

// MARK: - DATA MODELS

struct EntropyShelf: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var catalogs: [EntropyCatalog]
    var coverColor: String = "DeepPurple"
}

struct EntropyCatalog: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var notes: [EntropyNote]
}

struct EntropyNote: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var timelines: [EntropyTimeline]
    var activeTimelineId: UUID
    var paperColor: String = "DarkGray" // Default to Event Horizon
    
    var currentTimeline: EntropyTimeline? {
        timelines.first(where: { $0.id == activeTimelineId })
    }
}

struct EntropyTimeline: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var pages: [Data] // PKDrawing data
    var createdAt: Date = Date()
}
