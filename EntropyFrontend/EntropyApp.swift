import SwiftUI
import UIKit

// MARK: - APP ENTRY (Renamed to Force Re-Compile)

@main
struct EntropyNotesApp: App {
    @StateObject private var store = EntropyStore()
    @AppStorage("isDarkMode") private var isDarkMode: Bool = true
    @State private var showSplash = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView(isActive: $showSplash)
                } else {
                    NavigationStack(path: $store.path) {
                        ShelfGridView()
                            .environmentObject(store)
                            .navigationDestination(for: UUID.self) { _ in Text("Unknown") }
                            .navigationDestination(for: ShelfContext.self) { context in
                                CatalogGridView(shelfId: context.shelfId)
                                    .environmentObject(store)
                            }
                            .navigationDestination(for: CatalogContext.self) { context in
                                NoteGridView(shelfId: context.shelfId, catalogId: context.catalogId)
                                    .environmentObject(store)
                            }
                            .navigationDestination(for: NoteContext.self) { context in
                                if let noteBinding = store.binding(for: context.shelfId, catalogId: context.catalogId, noteId: context.noteId) {
                                    EntropyNoteEditor(note: noteBinding, shelfId: context.shelfId, catalogId: context.catalogId)
                                        .environmentObject(store)
                                        .navigationBarTitleDisplayMode(.inline)
                                        .toolbar(.hidden, for: .tabBar)
                                } else {
                                    Text("Error loading note")
                                }
                            }
                    }
                    .transition(.opacity.animation(.easeInOut(duration: 0.5)))
                }
            }
            .colorScheme(isDarkMode ? .dark : .light)
        }
    }
}

// MARK: - SPLASH VIEW
struct SplashView: View {
    @Binding var isActive: Bool
    @State private var opacity = 0.0
    @State private var scale = 0.8
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 20) {
                if UIImage(named: "startpage") != nil {
                     Image("startpage")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 400, maxHeight: 400)
                } else {
                    // Fallback
                    Image(systemName: "atom")
                        .font(.system(size: 100))
                        .foregroundStyle(.white)
                    Text("ENTROPY")
                        .font(.system(size: 40, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                }
            }
            .opacity(opacity)
            .scaleEffect(scale)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2)) {
                opacity = 1.0
                scale = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation {
                    isActive = false
                }
            }
        }
    }
}

// MARK: - NATIVE TEXTFIELD (FORCE FOCUS)
struct NativeTextField: UIViewRepresentable {
    var placeholder: String
    @Binding var text: String
    var onCommit: () -> Void

    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.borderStyle = .roundedRect
        textField.font = .systemFont(ofSize: 20)
        textField.delegate = context.coordinator
        textField.returnKeyType = .done
        
        // AUTO-FOCUS LADDER
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            textField.becomeFirstResponder()
        }
        
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: NativeTextField

        init(_ parent: NativeTextField) {
            self.parent = parent
        }

        func textFieldDidChangeSelection(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
        
        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            parent.onCommit()
            return true
        }
        
        func textFieldDidEndEditing(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
    }
}


// Helper structs
struct ShelfContext: Hashable { let shelfId: UUID }
struct CatalogContext: Hashable { let shelfId: UUID; let catalogId: UUID }
struct NoteContext: Hashable { let shelfId: UUID; let catalogId: UUID; let noteId: UUID }

// MARK: - VIEW 1: SHELVES (Semesters)

struct ShelfGridView: View {
    @EnvironmentObject var store: EntropyStore
    @State private var showAddSheet = false
    @State private var newName = ""
    
    let columns = [GridItem(.adaptive(minimum: 160), spacing: 20)]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 30) {
                ForEach(store.shelves) { shelf in
                    NavigationLink(value: ShelfContext(shelfId: shelf.id)) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(shelfColor(shelf.coverColor))
                                    .frame(height: 220)
                                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "books.vertical.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50)
                                    .opacity(0.3)
                                    .foregroundColor(.white)
                            }
                            Text(shelf.title).font(.headline).foregroundStyle(.primary)
                        }
                        .contextMenu {
                            Button(role: .destructive) { store.deleteShelf(shelf) } label: {
                                Label("Delete Shelf", systemImage: "trash")
                            }
                        }
                    }
                }
                
                // Add Button
                Button(action: { showAddSheet = true }) {
                    VStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(style: StrokeStyle(lineWidth: 2, dash: [10]))
                                .fill(Color.gray.opacity(0.5))
                                .frame(height: 220)
                            Image(systemName: "plus").font(.largeTitle).foregroundColor(.gray)
                        }
                        Text("New Shelf").font(.headline).foregroundStyle(.gray)
                    }
                }
            }
            .padding(30)
        }
        .navigationTitle("Shelves")
        .background(Color.black)
        .sheet(isPresented: $showAddSheet) {
            VStack(spacing: 20) {
                HStack {
                    Button("Cancel") { showAddSheet = false }
                    Spacer()
                    Text("New Shelf").font(.headline)
                    Spacer()
                    Button("Create") { createShelf() }.bold()
                }
                .padding()
                
                NativeTextField(placeholder: "Spring 2027", text: $newName, onCommit: createShelf)
                    .frame(height: 50)
                    .padding()
                
                Spacer()
            }
            .presentationDetents([.height(200)])
            .onAppear { newName = "" }
        }
    }
    
    func createShelf() {
        if !newName.isEmpty { store.addShelf(title: newName); showAddSheet = false }
    }
    
    func shelfColor(_ name: String) -> Color {
        switch name {
        case "DeepPurple": return Color(red: 0.2, green: 0.1, blue: 0.4)
        case "MidnightBlue": return Color(red: 0.1, green: 0.1, blue: 0.3)
        case "CosmicRed": return Color(red: 0.4, green: 0.1, blue: 0.1)
        case "NebulaGreen": return Color(red: 0.1, green: 0.3, blue: 0.2)
        default: return .gray
        }
    }
}

// MARK: - VIEW 2: CATALOGS (Subjects)

struct CatalogGridView: View {
    @EnvironmentObject var store: EntropyStore
    let shelfId: UUID
    
    @State private var showAddSheet = false
    @State private var newName = ""
    
    var shelf: EntropyShelf? { store.shelves.first(where: { $0.id == shelfId }) }
    let columns = [GridItem(.adaptive(minimum: 150), spacing: 20)]
    
    var body: some View {
        Group {
            if let shelf = shelf {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 30) {
                        ForEach(shelf.catalogs) { catalog in
                            NavigationLink(value: CatalogContext(shelfId: shelf.id, catalogId: catalog.id)) {
                                VStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(uiColor: .systemGray6))
                                            .frame(height: 180)
                                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                                        
                                        Image(systemName: "folder.fill").font(.system(size: 60)).foregroundStyle(.blue.gradient)
                                    }
                                    Text(catalog.title).font(.headline).foregroundStyle(.white)
                                }
                                .contextMenu {
                                    Button(role: .destructive) { store.deleteCatalog(catalog, in: shelfId) } label: {
                                        Label("Delete Subject", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        
                        Button(action: { showAddSheet = true }) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [10]))
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 180)
                                    Image(systemName: "plus").font(.title).foregroundStyle(.gray)
                                }
                                Text("New Subject").foregroundStyle(.gray)
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle(shelf.title)
                .background(Color.black)
                .sheet(isPresented: $showAddSheet) {
                    VStack(spacing: 20) {
                        HStack {
                            Button("Cancel") { showAddSheet = false }
                            Spacer()
                            Text("New Subject").font(.headline)
                            Spacer()
                            Button("Create") { createCatalog() }.bold()
                        }
                        .padding()
                        
                        NativeTextField(placeholder: "Calculus", text: $newName, onCommit: createCatalog)
                            .frame(height: 50)
                            .padding()

                        Spacer()
                    }
                    .presentationDetents([.height(200)])
                    .onAppear { newName = "" }
                }
            } else { Text("Shelf not found") }
        }
    }
    
    func createCatalog() {
        if !newName.isEmpty { store.addCatalog(to: shelfId, title: newName); showAddSheet = false }
    }
}

// MARK: - VIEW 3: NOTES (Files)

struct NoteGridView: View {
    @EnvironmentObject var store: EntropyStore
    let shelfId: UUID
    let catalogId: UUID
    
    @State private var showAddSheet = false
    @State private var newName = ""
    
    var catalog: EntropyCatalog? {
        guard let shelf = store.shelves.first(where: { $0.id == shelfId }) else { return nil }
        return shelf.catalogs.first(where: { $0.id == catalogId })
    }
    
    let columns = [GridItem(.adaptive(minimum: 140), spacing: 20)]
    
    var body: some View {
        Group {
            if let catalog = catalog {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 30) {
                        ForEach(catalog.notes) { note in
                            NavigationLink(value: NoteContext(shelfId: shelfId, catalogId: catalog.id, noteId: note.id)) {
                                VStack {
                                    ZStack {
                                        Rectangle()
                                            .fill(Color(uiColor: .darkGray))
                                            .frame(height: 200)
                                            .cornerRadius(4)
                                            .shadow(radius: 5)
                                            .overlay(Rectangle().fill(Color.black.opacity(0.2)).frame(width: 15).padding(.leading, 10), alignment: .leading)
                                        
                                        VStack {
                                            Text(note.title).font(.headline).multilineTextAlignment(.center).foregroundStyle(.white).padding()
                                            Spacer()
                                        }
                                    }
                                    Text(note.title).font(.caption).foregroundStyle(.gray)
                                }
                                .contextMenu {
                                    Button(role: .destructive) { store.deleteNote(note, in: shelfId, catalogId: catalogId) } label: {
                                        Label("Delete Note", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        
                        Button(action: { showAddSheet = true }) {
                            VStack {
                                ZStack {
                                    Rectangle()
                                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [10]))
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 200)
                                    Image(systemName: "plus").font(.title).foregroundStyle(.gray)
                                }
                                Text("New Note").foregroundStyle(.gray)
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle(catalog.title)
                .background(Color.black)
                .sheet(isPresented: $showAddSheet) {
                    VStack(spacing: 20) {
                        HStack {
                            Button("Cancel") { showAddSheet = false }
                            Spacer()
                            Text("New Note").font(.headline)
                            Spacer()
                            Button("Create") { createNote() }.bold()
                        }
                        .padding()
                        
                        NativeTextField(placeholder: "Lecture 1", text: $newName, onCommit: createNote)
                            .frame(height: 50)
                            .padding()
                            
                        Spacer()
                    }
                    .presentationDetents([.height(200)])
                    .onAppear { newName = "" }
                }
            } else { Text("Catalog not found") }
        }
    }
    
    func createNote() {
        if !newName.isEmpty { store.addNote(to: shelfId, catalogId: catalogId, title: newName); showAddSheet = false }
    }
}
