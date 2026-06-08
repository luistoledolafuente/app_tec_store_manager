import Foundation
import CoreData

// MARK: - Usuario Repository
public final class UsuarioRepository {
    private let context: NSManagedObjectContext
    
    public init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    public func registrar(nombreUsuario: String, contrasena: String) -> Bool {
        let usuario = Usuario(context: context)
        usuario.nombreUsuario = nombreUsuario
        usuario.contrasena = contrasena
        do {
            try context.save()
            return true
        } catch {
            NSLog("Error al registrar usuario: %@", error.localizedDescription)
            return false
        }
    }
    
    public func buscar(nombreUsuario: String) -> Usuario? {
        let request: NSFetchRequest<Usuario> = NSFetchRequest<Usuario>(entityName: "Usuario")
        request.predicate = NSPredicate(format: "nombreUsuario ==[c] %@", nombreUsuario)
        do {
            let result = try context.fetch(request)
            return result.first
        } catch {
            NSLog("Error al buscar usuario: %@", error.localizedDescription)
            return nil
        }
    }
    
    public func validarCredenciales(nombreUsuario: String, contrasena: String) -> Bool {
        guard let usuario = buscar(nombreUsuario: nombreUsuario) else { return false }
        return usuario.contrasena == contrasena
    }
}

// MARK: - Producto Repository
public final class ProductoRepository {
    private let context: NSManagedObjectContext
    
    public init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    public func fetchAll() -> [Producto] {
        let request: NSFetchRequest<Producto> = NSFetchRequest<Producto>(entityName: "Producto")
        request.sortDescriptors = [NSSortDescriptor(key: "fechaRegistro", ascending: false)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al obtener productos: %@", error.localizedDescription)
            return []
        }
    }
    
    public func create(codigo: String, nombre: String, categoria: String, precio: Double, stock: Int32, fechaRegistro: Date, estado: Bool, imagen: String? = nil) -> Producto? {
        let producto = Producto(context: context)
        producto.codigo = codigo
        producto.nombre = nombre
        producto.categoria = categoria
        producto.precio = precio
        producto.stock = stock
        producto.fechaRegistro = fechaRegistro
        producto.estado = estado
        producto.imagen = imagen
        
        do {
            try context.save()
            return producto
        } catch {
            NSLog("Error al crear producto: %@", error.localizedDescription)
            return nil
        }
    }
    
    public func update(producto: Producto, nombre: String, categoria: String, precio: Double, stock: Int32, estado: Bool, imagen: String? = nil) -> Bool {
        producto.nombre = nombre
        producto.categoria = categoria
        producto.precio = precio
        producto.stock = stock
        producto.estado = estado
        producto.imagen = imagen
        
        do {
            try context.save()
            return true
        } catch {
            NSLog("Error al actualizar producto: %@", error.localizedDescription)
            return false
        }
    }
    
    public func delete(producto: Producto) -> Bool {
        context.delete(producto)
        do {
            try context.save()
            return true
        } catch {
            NSLog("Error al eliminar producto: %@", error.localizedDescription)
            return false
        }
    }
    
    public func buscarPorCodigo(codigo: String) -> Producto? {
        let request: NSFetchRequest<Producto> = NSFetchRequest<Producto>(entityName: "Producto")
        request.predicate = NSPredicate(format: "codigo == %@", codigo)
        do {
            let result = try context.fetch(request)
            return result.first
        } catch {
            NSLog("Error al buscar por código: %@", error.localizedDescription)
            return nil
        }
    }
    
    public func filtrar(nombre: String?, categoria: String?, stockMinimo: Int32?) -> [Producto] {
        let request: NSFetchRequest<Producto> = NSFetchRequest<Producto>(entityName: "Producto")
        var predicates: [NSPredicate] = []
        
        if let nombre = nombre, !nombre.isEmpty {
            predicates.append(NSPredicate(format: "nombre CONTAINS[cd] %@", nombre))
        }
        
        if let categoria = categoria, !categoria.isEmpty, categoria != "Todos" {
            predicates.append(NSPredicate(format: "categoria == %@", categoria))
        }
        
        if let stockMinimo = stockMinimo {
            predicates.append(NSPredicate(format: "stock <= %d", stockMinimo))
        }
        
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        
        request.sortDescriptors = [NSSortDescriptor(key: "nombre", ascending: true)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al filtrar productos: %@", error.localizedDescription)
            return []
        }
    }
}

// MARK: - Cliente Repository
public final class ClienteRepository {
    private let context: NSManagedObjectContext
    
    public init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    public func fetchAll() -> [Cliente] {
        let request: NSFetchRequest<Cliente> = NSFetchRequest<Cliente>(entityName: "Cliente")
        request.sortDescriptors = [NSSortDescriptor(key: "apellidos", ascending: true)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al obtener clientes: %@", error.localizedDescription)
            return []
        }
    }
    
    public func create(dni: String, nombres: String, apellidos: String, telefono: String?, correo: String?, direccion: String?, estado: Bool, imagen: String? = nil) -> Cliente? {
        let cliente = Cliente(context: context)
        cliente.dni = dni
        cliente.nombres = nombres
        cliente.apellidos = apellidos
        cliente.telefono = telefono
        cliente.correo = correo
        cliente.direccion = direccion
        cliente.estado = estado
        cliente.imagen = imagen
        
        do {
            try context.save()
            return cliente
        } catch {
            NSLog("Error al crear cliente: %@", error.localizedDescription)
            return nil
        }
    }
    
    public func update(cliente: Cliente, nombres: String, apellidos: String, telefono: String?, correo: String?, direccion: String?, estado: Bool, imagen: String? = nil) -> Bool {
        cliente.nombres = nombres
        cliente.apellidos = apellidos
        cliente.telefono = telefono
        cliente.correo = correo
        cliente.direccion = direccion
        cliente.estado = estado
        cliente.imagen = imagen
        
        do {
            try context.save()
            return true
        } catch {
            NSLog("Error al actualizar cliente: %@", error.localizedDescription)
            return false
        }
    }
    
    public func delete(cliente: Cliente) -> Bool {
        context.delete(cliente)
        do {
            try context.save()
            return true
        } catch {
            NSLog("Error al eliminar cliente: %@", error.localizedDescription)
            return false
        }
    }
    
    public func buscarPorDNI(dni: String) -> Cliente? {
        let request: NSFetchRequest<Cliente> = NSFetchRequest<Cliente>(entityName: "Cliente")
        request.predicate = NSPredicate(format: "dni == %@", dni)
        do {
            let result = try context.fetch(request)
            return result.first
        } catch {
            NSLog("Error al buscar cliente por DNI: %@", error.localizedDescription)
            return nil
        }
    }
    
    public func filtrar(busqueda: String?, soloActivos: Bool) -> [Cliente] {
        let request: NSFetchRequest<Cliente> = NSFetchRequest<Cliente>(entityName: "Cliente")
        var predicates: [NSPredicate] = []
        
        if let busqueda = busqueda, !busqueda.isEmpty {
            let dniPredicate = NSPredicate(format: "dni CONTAINS[cd] %@", busqueda)
            let nombrePredicate = NSPredicate(format: "nombres CONTAINS[cd] %@ OR apellidos CONTAINS[cd] %@", busqueda, busqueda)
            predicates.append(NSCompoundPredicate(orPredicateWithSubpredicates: [dniPredicate, nombrePredicate]))
        }
        
        if soloActivos {
            predicates.append(NSPredicate(format: "estado == %@", NSNumber(value: true)))
        }
        
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        
        request.sortDescriptors = [NSSortDescriptor(key: "apellidos", ascending: true)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al filtrar clientes: %@", error.localizedDescription)
            return []
        }
    }
}

// MARK: - Venta Repository
public final class VentaRepository {
    private let context: NSManagedObjectContext
    
    public init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    public func fetchAll() -> [Venta] {
        let request: NSFetchRequest<Venta> = NSFetchRequest<Venta>(entityName: "Venta")
        request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al obtener ventas: %@", error.localizedDescription)
            return []
        }
    }
    
    public func create(id: String, fecha: Date, cantidad: Int32, precioUnitario: Double, subtotal: Double, igv: Double, total: Double, cliente: Cliente, producto: Producto) -> Venta? {
        let venta = Venta(context: context)
        venta.id = id
        venta.fecha = fecha
        venta.cantidad = cantidad
        venta.precioUnitario = precioUnitario
        venta.subtotal = subtotal
        venta.igv = igv
        venta.total = total
        venta.cliente = cliente
        venta.producto = producto
        
        // Reducir stock del producto correspondiente
        producto.stock -= cantidad
        
        do {
            try context.save()
            return venta
        } catch {
            NSLog("Error al crear venta: %@", error.localizedDescription)
            return nil
        }
    }
    
    public func filtrar(clienteNombre: String?, fechaInicio: Date?, fechaFin: Date?) -> [Venta] {
        let request: NSFetchRequest<Venta> = NSFetchRequest<Venta>(entityName: "Venta")
        var predicates: [NSPredicate] = []
        
        if let clienteNombre = clienteNombre, !clienteNombre.isEmpty {
            predicates.append(NSPredicate(format: "cliente.nombres CONTAINS[cd] %@ OR cliente.apellidos CONTAINS[cd] %@", clienteNombre, clienteNombre))
        }
        
        if let fechaInicio = fechaInicio, let fechaFin = fechaFin {
            predicates.append(NSPredicate(format: "fecha >= %@ AND fecha <= %@", fechaInicio as NSDate, fechaFin as NSDate))
        }
        
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        
        request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al filtrar ventas: %@", error.localizedDescription)
            return []
        }
    }
}

// MARK: - Ubicacion Repository
public final class UbicacionRepository {
    private let context: NSManagedObjectContext
    
    public init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    public func fetchAll() -> [Ubicacion] {
        let request: NSFetchRequest<Ubicacion> = NSFetchRequest<Ubicacion>(entityName: "Ubicacion")
        request.sortDescriptors = [NSSortDescriptor(key: "fechaRegistro", ascending: false)]
        do {
            return try context.fetch(request)
        } catch {
            NSLog("Error al obtener ubicaciones: %@", error.localizedDescription)
            return []
        }
    }
    
    public func create(latitud: Double, longitud: Double, direccionReferencia: String?, fechaRegistro: Date) -> Ubicacion? {
        let ubicacion = Ubicacion(context: context)
        ubicacion.latitud = latitud
        ubicacion.longitud = longitud
        ubicacion.direccionReferencia = direccionReferencia
        ubicacion.fechaRegistro = fechaRegistro
        
        do {
            try context.save()
            return ubicacion
        } catch {
            NSLog("Error al guardar ubicación: %@", error.localizedDescription)
            return nil
        }
    }
}
