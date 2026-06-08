import Foundation
import UIKit
import SwiftUI

// MARK: - Extensiones de Hex para Colores
extension UIColor {
    public convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexSanitized.hasPrefix("#") {
            hexSanitized.remove(at: hexSanitized.startIndex)
        }
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}

extension Color {
    public init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexSanitized.hasPrefix("#") {
            hexSanitized.remove(at: hexSanitized.startIndex)
        }
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - App Theme
public struct AppTheme {
    public static let primaryColorHex = "#1E2530"      // Azul oscuro del diseño
    public static let secondaryColorHex = "#FF7455"    // Naranja coral del diseño
    public static let accentColorHex = "#A4DBA3"       // Verde menta suave
    public static let backgroundColorHex = "#F4F6F9"   // Gris claro azulado de fondo
    public static let textColorHex = "#0E1725"         // Texto oscuro
    public static let errorColorHex = "#DC2626"        // Color de error estándar
    
    // UIColors para UIKit
    public static let primary = UIColor(hex: primaryColorHex)
    public static let secondary = UIColor(hex: secondaryColorHex)
    public static let accent = UIColor(hex: accentColorHex)
    public static let background = UIColor(hex: backgroundColorHex)
    public static let text = UIColor(hex: textColorHex)
    public static let error = UIColor(hex: errorColorHex)
    
    // Colors para SwiftUI
    public static let primaryColor = Color(hex: primaryColorHex)
    public static let secondaryColor = Color(hex: secondaryColorHex)
    public static let accentColor = Color(hex: accentColorHex)
    public static let backgroundColor = Color(hex: backgroundColorHex)
    public static let textColor = Color(hex: textColorHex)
    public static let errorColor = Color(hex: errorColorHex)
    
    // Mapeo de identificadores de assets a emojis representativos para fallback estético
    public static let fallbackEmojis: [String: String] = [
        "manzana": "🍎",
        "naranja": "🍊",
        "platano": "🍌",
        "sandia": "🍉",
        "fresa": "🍓",
        "uva": "🍇",
        "aguacate": "🥑",
        "pimiento": "🫑",
        "limon": "🍋",
        "caja": "📦",
        "laptop": "💻",
        "ropa": "👕",
        "zapatilla": "👟",
        "hogar": "🏠",
        "avatar1": "👤",
        "avatar2": "👨",
        "avatar3": "👩",
        "avatar4": "🧔",
        "avatar5": "👩‍🦰",
        "avatar6": "👨‍🦳",
        "avatar7": "👵",
        "avatar8": "👴"
    ]
}

// MARK: - UIImage Extension para Assets & Fallback en UIKit
extension UIImage {
    public static func makeAssetOrFallback(named name: String, size: CGSize = CGSize(width: 44, height: 44)) -> UIImage? {
        // 1. Intentar buscar en el directorio de Documentos de la app (Fotos personalizadas)
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        if let documentsDirectory = paths.first {
            let fileURL = documentsDirectory.appendingPathComponent(name)
            if FileManager.default.fileExists(atPath: fileURL.path),
               let customImage = UIImage(contentsOfFile: fileURL.path) {
                return customImage
            }
        }
        
        // 2. Intentar cargar desde el catálogo de Xcode Assets
        if let assetImage = UIImage(named: name) {
            return assetImage
        }
        
        // 3. Fallback: Dibujar un badge circular con gradiente y el emoji centrado
        let emoji = AppTheme.fallbackEmojis[name] ?? "📦"
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        let rect = CGRect(origin: .zero, size: size)
        
        // Colores del gradiente del tema
        let startColor = AppTheme.secondary.withAlphaComponent(0.15)
        let endColor = AppTheme.accent.withAlphaComponent(0.2)
        
        let colors = [startColor.cgColor, endColor.cgColor] as CFArray
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0])!
        
        // Recortar en forma de círculo
        context.saveGState()
        context.addEllipse(in: rect)
        context.clip()
        
        // Dibujar gradiente
        let startPoint = CGPoint(x: 0, y: 0)
        let endPoint = CGPoint(x: size.width, y: size.height)
        context.drawLinearGradient(gradient, start: startPoint, end: endPoint, options: [])
        context.restoreGState()
        
        // Dibujar borde sutil
        context.saveGState()
        context.setStrokeColor(AppTheme.secondary.withAlphaComponent(0.5).cgColor)
        context.setLineWidth(1.5)
        context.strokeEllipse(in: rect.insetBy(dx: 0.75, dy: 0.75))
        context.restoreGState()
        
        // Dibujar el emoji centrado
        let emojiFont = UIFont.systemFont(ofSize: size.height * 0.55)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: emojiFont,
            .paragraphStyle: {
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.alignment = .center
                return paragraphStyle
            }()
        ]
        
        let stringSize = emoji.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (size.width - stringSize.width) / 2.0,
            y: (size.height - stringSize.height) / 2.0,
            width: stringSize.width,
            height: stringSize.height
        )
        
        emoji.draw(in: textRect, withAttributes: attributes)
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}

// MARK: - AssetOrFallbackView para SwiftUI
public struct AssetOrFallbackView: View {
    let name: String
    let size: CGFloat
    
    public init(name: String, size: CGFloat = 80) {
        self.name = name
        self.size = size
    }
    
    // Buscar si existe en Documentos
    private var customImage: UIImage? {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        if let documentsDirectory = paths.first {
            let fileURL = documentsDirectory.appendingPathComponent(name)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                return UIImage(contentsOfFile: fileURL.path)
            }
        }
        return nil
    }
    
    public var body: some View {
        if let uiImage = customImage {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(Circle().stroke(AppTheme.secondaryColor, lineWidth: 1.5))
        } else if let uiImage = UIImage(named: name) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(Circle().stroke(AppTheme.secondaryColor, lineWidth: 1.5))
        } else {
            let emoji = AppTheme.fallbackEmojis[name] ?? "📦"
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.secondaryColor.opacity(0.15), AppTheme.accentColor.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
                    .overlay(
                        Circle()
                            .stroke(AppTheme.secondaryColor.opacity(0.5), lineWidth: 1.5)
                    )
                
                Text(emoji)
                    .font(.system(size: size * 0.55))
            }
        }
    }
}

// MARK: - Funciones de Guardado Local en Documentos
public func saveImageToDocumentsDirectory(image: UIImage) -> String? {
    guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
    let filename = UUID().uuidString + ".jpg"
    let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
    let documentsDirectory = paths[0]
    let fileURL = documentsDirectory.appendingPathComponent(filename)
    do {
        try data.write(to: fileURL)
        return filename
    } catch {
        print("Error al guardar la foto localmente: \(error)")
        return nil
    }
}

// MARK: - ImagePicker Bridge de SwiftUI para UIKit UIImagePickerController
public struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    public init(selectedImage: Binding<UIImage?>) {
        self._selectedImage = selectedImage
    }
    
    public func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    public func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    public class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }
        
        public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
