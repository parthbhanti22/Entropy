import SwiftUI

// MARK: - HUD COMPONENTS

struct TimelineHUD: View {
    @Binding var note: EntropyNote
    @State private var showBranchMenu = false
    
    var currentMetadata: String {
        note.currentTimeline?.name ?? "Unknown Reach"
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "arrow.triangle.branch").foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text("CURRENT REALITY").font(.caption2).foregroundStyle(.gray).tracking(1.0)
                Text(currentMetadata).font(.footnote).foregroundStyle(.white).fontWeight(.semibold)
            }
            Image(systemName: "chevron.up")
                .font(.caption).foregroundStyle(.gray)
                .rotationEffect(.degrees(showBranchMenu ? 180 : 0))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
        .onTapGesture { withAnimation(.spring()) { showBranchMenu.toggle() } }
        .popover(isPresented: $showBranchMenu) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Timelines").font(.headline).padding(.bottom, 5)
                ForEach(note.timelines) { timeline in
                    Button(action: { switchTimeline(to: timeline.id) }) {
                        HStack {
                            Text(timeline.name).foregroundColor(timeline.id == note.activeTimelineId ? .white : .gray)
                            Spacer()
                            if timeline.id == note.activeTimelineId { Image(systemName: "checkmark").foregroundColor(.cyan) }
                        }
                    }
                    .padding(.vertical, 4)
                }
                Divider().background(Color.gray)
                Button(action: { splitReality() }) {
                    Label("Split Reality", systemImage: "plus.circle.fill").foregroundStyle(.cyan)
                }
            }
            .padding()
            .frame(minWidth: 250)
            .background(Color.black)
            .colorScheme(.dark)
        }
    }
    
    func switchTimeline(to id: UUID) {
        withAnimation {
            note.activeTimelineId = id
            showBranchMenu = false
        }
    }
    
    func splitReality() {
        guard let current = note.currentTimeline else { return }
        let newVariantName = "Variant \(note.timelines.count)"
        let newTimeline = EntropyTimeline(name: newVariantName, pages: current.pages)
        note.timelines.append(newTimeline)
        switchTimeline(to: newTimeline.id)
    }
}
