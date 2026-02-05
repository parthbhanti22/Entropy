import SwiftUI
import PencilKit
import UIKit

// MARK: - CANVAS REPRESENTABLE

struct EntropyCanvasRepresentable: UIViewRepresentable {
    @Binding var pageData: Data
    var toolPicker: PKToolPicker
    var isFingerDrawing: Bool
    
    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        // Initialize tool picker immediately
        toolPicker.setVisible(true, forFirstResponder: canvas)
        toolPicker.addObserver(canvas)
        
        canvas.drawingPolicy = isFingerDrawing ? .anyInput : .pencilOnly
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.delegate = context.coordinator
        
        // CRITICAL: Disable internal scrolling to avoid layout loops with outer ScrollView
        canvas.isScrollEnabled = false 
        canvas.alwaysBounceVertical = false
        canvas.alwaysBounceHorizontal = false
        
        canvas.becomeFirstResponder()
        
        return canvas
    }
    
    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        // 1. Update Policy
        if canvas.drawingPolicy != (isFingerDrawing ? .anyInput : .pencilOnly) {
            canvas.drawingPolicy = isFingerDrawing ? .anyInput : .pencilOnly
        }
        
        // 2. Hot-Swap Data
        if context.coordinator.lastLoadedData != pageData {
            do {
                if #available(iOS 14.0, *) {
                   let drawing = try PKDrawing(data: pageData)
                   canvas.drawing = drawing
                }
                context.coordinator.lastLoadedData = pageData
            } catch {
                print("Error loading drawing: \(error)")
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: EntropyCanvasRepresentable
        var lastLoadedData: Data?
        var isUpdating = false
        
        init(_ parent: EntropyCanvasRepresentable) {
            self.parent = parent
        }
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            guard !isUpdating else { return }
            
            let newData = canvasView.drawing.dataRepresentation()
            
            // Debounce/Check if actual change occurred
            if lastLoadedData != newData {
                lastLoadedData = newData
                DispatchQueue.main.async {
                    self.parent.pageData = newData
                }
            }
        }
    }
}
