import Foundation
import CoreData

// MARK: - Errores de Casos de Uso
public enum UseCaseError: LocalizedError {
    case campoVacio(String)
    case precioInvalido
    case stockInvalido
    case stockInsuficiente(Int32)
    case dniInvalido
    case correoInvalido
    case usuarioYaExiste
    case usuarioNoExiste
    case contrasenaIncorrecta
    case errorPersistencia(String)
    
    public var errorDescription: String? {
        switch self {
        case .campoVacio(let campo):
            return "El campo '\(campo)' es obligatorio y no puede estar vacío."
        case .precioInvalido:
            return "El precio del producto debe ser mayor a 0."
        case .stockInvalido:
            return "El stock del producto debe ser mayor o igual a 0."
        case .stockInsuficiente(let actual):
            return "Stock insuficiente para realizar la venta. Stock disponible: \(actual)."
        case .dniInvalido:
            return "El DNI debe tener exactamente 8 caracteres numéricos."
        case .correoInvalido:
            return "El formato de correo electrónico no es válido."
        case .usuarioYaExiste:
            return "El nombre de usuario ingresado ya está registrado."
        case .usuarioNoExiste:
            return "El nombre de usuario no existe."
        case .contrasenaIncorrecta:
            return "La contraseña ingresada es incorrecta."
        case .errorPersistencia(let msg):
            return "Error en la base de datos: \(msg)"
        }
    }
}

// MARK: - Login Use Case
public final class LoginUseCase {
    private let usuarioRepo: UsuarioRepository
    
    public init(usuarioRepo: UsuarioRepository = UsuarioRepository()) {
        self.usuarioRepo = usuarioRepo
    }
    
    public func execute(nombreUsuario: String, contrasena: String) -> Result<Usuario, UseCaseError> {
        guard AppValidator.isNotEmpty(nombreUsuario) else {
            return .failure(.campoVacio("Usuario"))
        }
        guard AppValidator.isNotEmpty(contrasena) else {
            return .failure(.campoVacio("Contraseña"))
        }
        
        guard let usuario = usuarioRepo.buscar(nombreUsuario: nombreUsuario) else {
            return .failure(.usuarioNoExiste)
        }
        
        guard usuario.contrasena == contrasena else {
            return .failure(.contrasenaIncorrecta)
        }
        
        return .success(usuario)
    }
}

// MARK: - Registro Usuario Use Case
public final class RegistrarUsuarioUseCase {
    private let usuarioRepo: UsuarioRepository
    
    public init(usuarioRepo: UsuarioRepository = UsuarioRepository()) {
        self.usuarioRepo = usuarioRepo
    }
    
    public func execute(nombreUsuario: String, contrasena: String) -> Result<Void, UseCaseError> {
        guard AppValidator.isNotEmpty(nombreUsuario) else {
            return .failure(.campoVacio("Usuario"))
        }
        guard AppValidator.isNotEmpty(contrasena) else {
            return .failure(.campoVacio("Contraseña"))
        }
        
        if usuarioRepo.buscar(nombreUsuario: nombreUsuario) != nil {
            return .failure(.usuarioYaExiste)
        }
        
        let exito = usuarioRepo.registrar(nombreUsuario: nombreUsuario, contrasena: contrasena)
        if exito {
            return .success(())
        } else {
            return .failure(.errorPersistencia("No se pudo registrar el usuario."))
        }
    }
}

// MARK: - Registrar Producto Use Case
public final class RegistrarProductoUseCase {
    private let productoRepo: ProductoRepository
    
    public init(productoRepo: ProductoRepository = ProductoRepository()) {
        self.productoRepo = productoRepo
    }
    
    public func execute(codigo: String, nombre: String, categoria: String, precio: Double, stock: Int32, estado: Bool, imagen: String? = nil) -> Result<Producto, UseCaseError> {
        guard AppValidator.isNotEmpty(codigo) else { return .failure(.campoVacio("Código")) }
        guard AppValidator.isNotEmpty(nombre) else { return .failure(.campoVacio("Nombre")) }
        guard AppValidator.isNotEmpty(categoria) else { return .failure(.campoVacio("Categoría")) }
        guard AppValidator.isValidPrice(precio) else { return .failure(.precioInvalido) }
        guard AppValidator.isValidStock(stock) else { return .failure(.stockInvalido) }
        
        if let productoExistente = productoRepo.buscarPorCodigo(codigo: codigo) {
            return .failure(.errorPersistencia("Ya existe un producto registrado con el código: \(codigo)"))
        }
        
        if let producto = productoRepo.create(codigo: codigo, nombre: nombre, categoria: categoria, precio: precio, stock: stock, fechaRegistro: Date(), estado: estado, imagen: imagen) {
            return .success(producto)
        } else {
            return .failure(.errorPersistencia("No se pudo registrar el producto."))
        }
    }
}

// MARK: - Registrar Venta Use Case
public final class RegistrarVentaUseCase {
    private let ventaRepo: VentaRepository
    private let productoRepo: ProductoRepository
    
    public init(ventaRepo: VentaRepository = VentaRepository(), productoRepo: ProductoRepository = ProductoRepository()) {
        self.ventaRepo = ventaRepo
        self.productoRepo = productoRepo
    }
    
    public func execute(cliente: Cliente, producto: Producto, cantidad: Int32) -> Result<Venta, UseCaseError> {
        guard cantidad > 0 else {
            return .failure(.errorPersistencia("La cantidad a vender debe ser mayor a 0."))
        }
        
        guard producto.stock >= cantidad else {
            return .failure(.stockInsuficiente(producto.stock))
        }
        
        let precioUnitario = producto.precio
        let subtotal = Double(cantidad) * precioUnitario
        let igv = subtotal * 0.18 // 18% IGV estándar
        let total = subtotal + igv
        
        let idVenta = UUID().uuidString
        if let venta = ventaRepo.create(id: idVenta, fecha: Date(), cantidad: cantidad, precioUnitario: precioUnitario, subtotal: subtotal, igv: igv, total: total, cliente: cliente, producto: producto) {
            return .success(venta)
        } else {
            return .failure(.errorPersistencia("No se pudo procesar la venta en Core Data."))
        }
    }
}

// MARK: - Reporte Summary Struct
public struct ReporteSummary {
    public let totalVentas: Int
    public let montoVendido: Double
    public let cantidadClientes: Int
    public let productoMenorStock: Producto?
}

// MARK: - Get Reportes Use Case
public final class GetReportesUseCase {
    private let ventaRepo: VentaRepository
    private let clienteRepo: ClienteRepository
    private let productoRepo: ProductoRepository
    
    public init(ventaRepo: VentaRepository = VentaRepository(), clienteRepo: ClienteRepository = ClienteRepository(), productoRepo: ProductoRepository = ProductoRepository()) {
        self.ventaRepo = ventaRepo
        self.clienteRepo = clienteRepo
        self.productoRepo = productoRepo
    }
    
    public func execute() -> ReporteSummary {
        let ventas = ventaRepo.fetchAll()
        let clientes = clienteRepo.fetchAll()
        let productos = productoRepo.fetchAll()
        
        let totalVentas = ventas.count
        let montoVendido = ventas.reduce(0.0) { $0 + $1.total }
        let cantidadClientes = clientes.count
        
        // Obtenemos el producto activo con menor stock
        let productoMenorStock = productos.filter { $0.estado }.min(by: { $0.stock < $1.stock })
        
        return ReporteSummary(
            totalVentas: totalVentas,
            montoVendido: montoVendido,
            cantidadClientes: cantidadClientes,
            productoMenorStock: productoMenorStock
        )
    }
}
