import Foundation
import Combine
import UIKit

@MainActor
public final class ClienteFormViewModel: ObservableObject {
    @Published public var dni: String = ""
    @Published public var nombres: String = ""
    @Published public var apellidos: String = ""
    @Published public var telefono: String = ""
    @Published public var correo: String = ""
    @Published public var direccion: String = ""
    @Published public var estado: Bool = true
    @Published public var imagen: String = "avatar1"
    @Published public var errorMessage: String? = nil
    
    // Variables para la selección de fotos de la galería
    @Published public var selectedUIImage: UIImage? = nil
    @Published public var showingImagePicker: Bool = false
    
    public let imagenesDisponibles = [
        "avatar1", "avatar2", "avatar3", "avatar4", "avatar5", "avatar6", "avatar7", "avatar8"
    ]
    
    private let clienteRepo: ClienteRepository
    private let cliente: Cliente?
    
    public var isEditMode: Bool {
        return cliente != nil
    }
    
    public init(cliente: Cliente? = nil, clienteRepo: ClienteRepository = ClienteRepository()) {
        self.cliente = cliente
        self.clienteRepo = clienteRepo
        
        if let cliente = cliente {
            self.dni = cliente.dni ?? ""
            self.nombres = cliente.nombres ?? ""
            self.apellidos = cliente.apellidos ?? ""
            self.telefono = cliente.telefono ?? ""
            self.correo = cliente.correo ?? ""
            self.direccion = cliente.direccion ?? ""
            self.estado = cliente.estado
            
            // Si la imagen en la base de datos es un archivo local o clave personalizada
            let dbImagen = cliente.imagen ?? "avatar1"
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
        
        let cleanDni = dni.trimmingCharacters(in: .whitespacesAndNewlines)
        guard AppValidator.isNotEmpty(cleanDni) else {
            errorMessage = "El DNI es un campo obligatorio."
            return false
        }
        guard AppValidator.isValidDNI(cleanDni) else {
            errorMessage = "El DNI debe tener exactamente 8 caracteres numéricos."
            return false
        }
        
        guard AppValidator.isNotEmpty(nombres) else {
            errorMessage = "El nombre es obligatorio."
            return false
        }
        guard AppValidator.isNotEmpty(apellidos) else {
            errorMessage = "El apellido es obligatorio."
            return false
        }
        
        let cleanCorreo = correo.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanCorreo.isEmpty && !AppValidator.isValidEmail(cleanCorreo) {
            errorMessage = "El correo electrónico no tiene un formato válido."
            return false
        }
        
        let telVal = telefono.isEmpty ? nil : telefono
        let mailVal = cleanCorreo.isEmpty ? nil : cleanCorreo
        let dirVal = direccion.isEmpty ? nil : direccion
        
        // Si hay una foto seleccionada de la galería, guardarla localmente y usar su nombre
        var imagenAGuardar = imagen
        if let selected = selectedUIImage {
            if let savedFilename = saveImageToDocumentsDirectory(image: selected) {
                imagenAGuardar = savedFilename
            }
        }
        
        if let clienteExistente = cliente {
            // Editar cliente existente
            let exito = clienteRepo.update(cliente: clienteExistente, nombres: nombres, apellidos: apellidos, telefono: telVal, correo: mailVal, direccion: dirVal, estado: estado, imagen: imagenAGuardar)
            if !exito {
                errorMessage = "No se pudo actualizar el cliente en Core Data."
                return false
            }
        } else {
            // Validar que no se duplique DNI en creación
            if clienteRepo.buscarPorDNI(dni: cleanDni) != nil {
                errorMessage = "Ya existe un cliente registrado con el DNI: \(cleanDni)"
                return false
            }
            
            // Registrar nuevo cliente
            let result = clienteRepo.create(dni: cleanDni, nombres: nombres, apellidos: apellidos, telefono: telVal, correo: mailVal, direccion: dirVal, estado: estado, imagen: imagenAGuardar)
            if result == nil {
                errorMessage = "No se pudo registrar el cliente en Core Data."
                return false
            }
        }
        
        return true
    }
}
