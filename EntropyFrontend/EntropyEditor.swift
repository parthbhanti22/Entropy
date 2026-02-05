import SwiftUI
import PencilKit
import PDFKit

// MARK: - EDITOR ENGINE v3.1 (Pinch to Zoom)

struct EntropyNoteEditor: View {
    @Binding var note: EntropyNote
    var shelfId: UUID
    var catalogId: UUID
    
    @EnvironmentObject var store: EntropyStore
    @State private var toolPicker = PKToolPicker()
    @State private var isFingerDrawing: Bool = false
    
    // Zoom State
    @State private var zoomScale: CGFloat = 1.0
    @State private var lastZoomScale: CGFloat = 1.0 // For gesture accumulation
    @State private var isZoomLocked: Bool = false
    
    // Calculator State
    @State private var showCalculator: Bool = false
    @State private var calculatorOffset: CGSize = .zero
    
    // Export State
    @State private var showingShareSheet = false
    @State private var exportURL: URL?
    
    // FIXED DIMENSIONS (A4 Ratio)
    let fixedPageWidth: CGFloat = 768
    let fixedPageHeight: CGFloat = 768 * 1.414
    
    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()
            
            // Scrollable Content
            ScrollViewReader { proxy in
                ScrollView([.vertical, .horizontal], showsIndicators: true) {
                    
                    // Zoom Container
                    VStack(spacing: 40) {
                        
                        // MARK: COVER PAGE
                        VStack {
                            Spacer()
                            Text(note.title)
                                .font(.system(size: 50, weight: .bold, design: .serif))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.black)
                                .padding()
                            
                            Text("Entropy Notes for iPad")
                                .font(.system(size: 18, weight: .regular))
                                .foregroundStyle(.gray)
                            
                            Text("By Parth Bhanti")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundStyle(.gray)
                                .padding(.bottom, 50)
                            Spacer()
                        }
                        .frame(width: fixedPageWidth, height: fixedPageHeight) 
                        .background(Color.white)
                        .cornerRadius(5)
                        .shadow(radius: 10)
                        
                        // MARK: PAGES
                        if let timeline = note.currentTimeline {
                            ForEach(0..<timeline.pages.count, id: \.self) { index in
                                VStack(spacing: 5) {
                                    // Page Number
                                    Text("\(index + 1)")
                                        .font(.caption)
                                        .foregroundStyle(.gray)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                        .padding(.horizontal, 40)
                                    
                                    ZStack {
                                        // Paper Color
                                        paperColor(note.paperColor)
                                            .frame(width: fixedPageWidth, height: fixedPageHeight)
                                            .overlay(Rectangle().stroke(Color.white.opacity(0.15), lineWidth: 1))
                                        
                                        EntropyCanvasRepresentable(
                                            pageData: $note.timelines[getTimelineIndex()].pages[index],
                                            toolPicker: toolPicker,
                                            isFingerDrawing: isFingerDrawing
                                        )
                                        .frame(width: fixedPageWidth, height: fixedPageHeight)
                                        .allowsHitTesting(true)
                                    }
                                    .cornerRadius(4)
                                    .shadow(color: .white.opacity(0.05), radius: 5)
                                }
                                .id(index)
                            }
                        }
                        
                        // Infinite Scroll Trigger
                        Button(action: { addNewPage() }) {
                            VStack {
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 30))
                                    .padding()
                                Text("Pull or Tap to Add Page")
                                    .font(.caption)
                            }
                            .foregroundStyle(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 50)
                        }
                        Spacer(minLength: 100)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .scaleEffect(zoomScale) // CAMERA ZOOM
                    .frame(width: fixedPageWidth * zoomScale, height: nil) // Expand Layout
                }
                // PINCH GESTURE ON SCROLLVIEW
                .simultaneousGesture(
                    MagnificationGesture()
                        .onChanged { value in
                            if !isZoomLocked {
                                let delta = value / lastZoomScale
                                lastZoomScale = value
                                let newScale = zoomScale * delta
                                zoomScale = min(max(newScale, 0.5), 4.0) // Clamp 0.5x to 4.0x
                            }
                        }
                        .onEnded { _ in
                            lastZoomScale = 1.0
                        }
                )
            }
            .background(Color.black)
            
            // HUD Overlay (Bottom)
            VStack {
                Spacer()
                HStack(alignment: .bottom) {
                    TimelineHUD(note: $note)
                    Text("v3.1").font(.caption2).foregroundStyle(.green).padding(.leading, 10)
                    Spacer()
                    Button(action: { isFingerDrawing.toggle() }) {
                        Image(systemName: isFingerDrawing ? "hand.draw.fill" : "pencil.tip")
                            .font(.title2)
                            .foregroundColor(isFingerDrawing ? .orange : .green)
                            .frame(width: 50, height: 50)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                    .padding(.trailing, 20)
                }
                .padding(.bottom, 20)
                .padding(.leading, 20)
            }
            
            // CALCULATOR OVERLAY
            if showCalculator {
                CalculatorView()
                    .offset(calculatorOffset)
                    .gesture(DragGesture().onChanged { value in calculatorOffset = value.translation })
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(100)
            }
            
            // RIGHT TOOLBAR (No Slider, just Toggles)
            VStack {
                HStack {
                    Spacer()
                    VStack(spacing: 15) {
                        Button(action: { showCalculator.toggle() }) {
                            Image(systemName: "function")
                                .font(.title3)
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color.gray.opacity(0.5))
                                .clipShape(Circle())
                        }
                        
                        Button(action: { isZoomLocked.toggle() }) {
                            Image(systemName: isZoomLocked ? "lock.fill" : "lock.open.fill")
                                .font(.title3)
                                .foregroundColor(isZoomLocked ? .red : .white)
                                .frame(width: 44, height: 44)
                                .background(Color.gray.opacity(0.5))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 100)
                    .padding(.trailing, 20)
                }
                Spacer()
            }
        }
        .navigationTitle(note.title)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: { syncNote() }) { Image(systemName: "arrow.triangle.2.circlepath") }
                Menu {
                    Button("Event Horizon (Dark)", action: { note.paperColor = "DarkGray" })
                    Button("Quantum White", action: { note.paperColor = "White" })
                    Button("Cosmic Yellow", action: { note.paperColor = "Yellow" })
                    Button("Void Black", action: { note.paperColor = "Black" })
                } label: { Image(systemName: "circle.lefthalf.filled") }
                Button(action: { exportPDF() }) { Image(systemName: "square.and.arrow.up") }
            }
        }
        .sheet(isPresented: $showingShareSheet, content: {
            if let starURL = exportURL { ShareSheet(activityItems: [starURL]) }
        })
    }
    
    // MARK: - LOGIC
    func getTimelineIndex() -> Int { note.timelines.firstIndex(where: { $0.id == note.activeTimelineId }) ?? 0 }
    
    func addNewPage() { withAnimation { store.addPage(to: note.id, in: shelfId, catalogId: catalogId) } }
    
    func paperColor(_ name: String) -> Color {
        switch name {
        case "White": return .white
        case "Yellow": return Color(red: 1.0, green: 0.98, blue: 0.8)
        case "Black": return .black
        default: return Color(uiColor: .darkGray)
        }
    }
    
    func syncNote() { print("Syncing...") }
    
    func exportPDF() {
        guard let timeline = note.currentTimeline else { return }
        let pdfWidth: CGFloat = 595
        let pdfHeight: CGFloat = 842
        
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight))
        let data = pdfRenderer.pdfData { context in
             // 1. Cover Page
             context.beginPage()
             UIColor.white.setFill(); context.fill(CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight))
             
             let titleAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 40, weight: .bold), .foregroundColor: UIColor.black]
             let attrTitle = NSAttributedString(string: note.title, attributes: titleAttr)
             let tSize = attrTitle.size()
             attrTitle.draw(at: CGPoint(x: (pdfWidth - tSize.width)/2, y: 350))
             
             let subAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 18), .foregroundColor: UIColor.darkGray]
             let sub1 = NSAttributedString(string: "Entropy Notes for iPad", attributes: subAttr)
             let s1Size = sub1.size()
             sub1.draw(at: CGPoint(x: (pdfWidth - s1Size.width)/2, y: 410))
             
             let sub2 = NSAttributedString(string: "By Parth Bhanti", attributes: subAttr)
             let s2Size = sub2.size()
             sub2.draw(at: CGPoint(x: (pdfWidth - s2Size.width)/2, y: 440))
             
             // 2. Pages
             for pageData in timeline.pages {
                 context.beginPage()
                 let uiColor = UIColor(paperColor(note.paperColor))
                 uiColor.setFill()
                 context.fill(CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight))
                 
                 do {
                     let drawing = try PKDrawing(data: pageData)
                     let sourceRect = CGRect(x: 0, y: 0, width: fixedPageWidth, height: fixedPageHeight)
                     let targetRect = CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight)
                     let fullImage = drawing.image(from: sourceRect, scale: 2.0)
                     fullImage.draw(in: targetRect)
                 } catch { }
             }
         }
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(note.title).pdf")
        try? data.write(to: tempURL)
        self.exportURL = tempURL
        self.showingShareSheet = true
    }
}

// MARK: - CALCULATOR VIEW
struct CalculatorView: View {
    @State private var display = "0"
    @State private var currentOp: String? = nil
    @State private var firstOperand: Double = 0
    
    let buttons = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 32))
                    .foregroundColor(.white)
                    .padding()
            }
            
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { btn in
                        Button(action: { tap(btn) }) {
                            Text(btn)
                                .font(.title2)
                                .fontWeight(.medium)
                                .frame(width: btn == "0" ? 140 : 64, height: 64)
                                .background(btnColor(btn))
                                .foregroundColor(.white)
                                .cornerRadius(32)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .frame(width: 320)
        .shadow(radius: 20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.2), lineWidth: 1))
    }
    
    func btnColor(_ x: String) -> Color {
        if x == "÷" || x == "×" || x == "-" || x == "+" || x == "=" {
            return .orange
        } else if x == "C" || x == "±" || x == "%" {
            return .gray
        }
        return Color(white: 0.2)
    }
    
    func tap(_ x: String) {
        switch x {
        case "0"..."9":
            if display == "0" { display = x } else { display += x }
        case ".":
            if !display.contains(".") { display += "." }
        case "C":
            display = "0"; firstOperand = 0; currentOp = nil
        case "+", "-", "×", "÷":
            firstOperand = Double(display) ?? 0; currentOp = x; display = "0"
        case "=":
            let second = Double(display) ?? 0
            var res: Double = 0
            if currentOp == "+" { res = firstOperand + second }
            else if currentOp == "-" { res = firstOperand - second }
            else if currentOp == "×" { res = firstOperand * second }
            else if currentOp == "÷" { res = firstOperand / second }
            display = String(format: "%g", res)
        default: break
        }
    }
}

// MARK: - SHARESHEET HELPER
struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
