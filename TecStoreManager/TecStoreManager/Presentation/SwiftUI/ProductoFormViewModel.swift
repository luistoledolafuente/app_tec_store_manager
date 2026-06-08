import Foundation
import Combine
import UIKit

@MainActor
public final class ProductoFormViewModel: ObservableObject {
    @Published public var codigo: String = ""
    @Published public var nombre: String = ""
    @Published public var categoria: String = "Tecnología"
    @Published public var precio: String = ""
    @Published public var stock: String = ""
    @Published public var estado: Bool = true
    @Published public var imagen: String = "manzana"
    @Published public var errorMessage: String? = nil
    
    // Variables para la selección de fotos de la galería
    @Published public var selectedUIImage: UIImage? = nil
    @Published public var showingImagePicker: Bool = false
    
    public let categorias = ["Tecnología", "Hogar", "Moda", "Alimentos", "Otros"]
    public let imagenesDisponibles = [
        "manzana", "naranja", "platano", "sandia", "fresa", "uva", "aguacate", "pimiento", "limon", 
        "caja", "laptop", "ropa", "zapatilla", "hogar"
    ]
    
    private let productoRepo: ProductoRepository
    private let registrarUseCase: RegistrarProductoUseCase
    private let producto: Producto?
    
    public var isEditMode: Bool {
        return producto != nil
    }
    
    public init(producto: Producto? = nil, productoRepo: ProductoRepository = ProductoRepository()) {
        self.producto = producto
        self.productoRepo = productoRepo
        self.registrarUseCase = RegistrarProductoUseCase(productoRepo: productoRepo)
        
        if let producto = producto {
            self.codigo = producto.codigo ?? ""
            self.nombre = producto.nombre ?? ""
            self.categoria = producto.categoria ?? "Tecnología"
            self.precio = String(format: "%.2f", producto.precio)
            self.stock = String(producto.stock)
            self.estado = producto.estado
            
            // Si la imagen en la base de datos es un archivo local o clave personalizada
            let dbImagen = producto.imagen ?? "manzana"
            self.imagen = dbImagen
            
            // Intentar cargar la imagen local si es un archivo personalizado para mostrarla de inmediato
            if dbImagen.hasSuffix(".jpg"),
               let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                let fileURL = paths.appendingPathComponent(dbImagen)
                if FileManager.default.fileExists(atPath: fileURL.path) {
                    self.selectedUIImage = UIImage(contentsOfFile: fileURL.path)
                }
            }
        }
    }
    
    public func save() -> Bool {
        errorMessage = nil
        
        guard AppValidator.isNotEmpty(codigo) else {
            errorMessage = "El código es obligatorio."
            return false
        }
        guard AppValidator.isNotEmpty(nombre) else {
            errorMessage = "El nombre es obligatorio."
            return false
        }
        guard AppValidator.isNotEmpty(categoria) else {
            errorMessage = "La categoría es obligatoria."
            return false
        }
        
        // Limpiar formateos o espacios
        let cleanPrecio = precio.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
        guard let precioValue = Double(cleanPrecio), AppValidator.isValidPrice(precioValue) else {
            errorMessage = "El precio debe ser un número decimal mayor a 0."
            return false
        }
        
        let cleanStock = stock.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let stockValue = Int32(cleanStock), AppValidator.isValidStock(stockValue) else {
            errorMessage = "El stock debe ser un número entero mayor o igual a 0."
            return false
        }
        
        // Si hay una foto seleccionada de la galería, guardarla localmente y usar su nombre
        var imagenAGuardar = imagen
        if let selected = selectedUIImage {
            if let savedFilename = saveImageToDocumentsDirectory(image: selected) {
                imagenAGuardar = savedFilename
            }
        }
        
        if let productoExistente = producto {
            // Editar producto existente
            let exito = productoRepo.update(producto: productoExistente, nombre: nombre, categoria: categoria, precio: precioValue, stock: stockValue, estado: estado, imagen: imagenAGuardar)
            if !exito {
                errorMessage = "No se pudo actualizar el producto en Core Data."
                return false
            }
        } else {
            // Registrar nuevo producto
            let result = registrarUseCase.execute(codigo: codigo, nombre: nombre, categoria: categoria, precio: precioValue, stock: stockValue, estado: estado, imagen: imagenAGuardar)
            switch result {
            case .success:
                break
            case .failure(let error):
                errorMessage = error.localizedDescription
                return false
            }
        }
        
        return true
    }
}
