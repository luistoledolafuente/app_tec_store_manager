import Foundation
import Combine
import CoreData

@MainActor
public final class RegistroVentaViewModel: ObservableObject {
    @Published public var clientes: [Cliente] = []
    @Published public var productos: [Producto] = []
    
    @Published public var selectedCliente: Cliente? = nil {
        didSet {
            updateCalculations()
        }
    }
    @Published public var selectedProducto: Producto? = nil {
        didSet {
            updateCalculations()
        }
    }
    @Published public var cantidad: String = "1" {
        didSet {
            updateCalculations()
        }
    }
    @Published public var fecha: Date = Date()
    @Published public var errorMessage: String? = nil
    
    // Valores calculados
    @Published public var subtotal: Double = 0.0
    @Published public var igv: Double = 0.0
    @Published public var total: Double = 0.0
    
    private let clienteRepo: ClienteRepository
    private let productoRepo: ProductoRepository
    private let registrarVentaUseCase: RegistrarVentaUseCase
    
    public init(
        clienteRepo: ClienteRepository? = nil,
        productoRepo: ProductoRepository? = nil,
        ventaRepo: VentaRepository? = nil
    ) {
        let resolvedClienteRepo = clienteRepo ?? ClienteRepository()
        let resolvedProductoRepo = productoRepo ?? ProductoRepository()
        let resolvedVentaRepo = ventaRepo ?? VentaRepository()
        
        self.clienteRepo = resolvedClienteRepo
        self.productoRepo = resolvedProductoRepo
        self.registrarVentaUseCase = RegistrarVentaUseCase(ventaRepo: resolvedVentaRepo, productoRepo: resolvedProductoRepo)
        
        loadData()
    }
    
    public func loadData() {
        self.clientes = clienteRepo.filtrar(busqueda: nil, soloActivos: true)
        // Solo productos activos con stock > 0
        self.productos = productoRepo.fetchAll().filter { $0.estado && $0.stock > 0 }
        
        if let firstCliente = clientes.first {
            selectedCliente = firstCliente
        }
        if let firstProducto = productos.first {
            selectedProducto = firstProducto
        }
        updateCalculations()
    }
    
    public func updateCalculations() {
        guard let producto = selectedProducto else {
            subtotal = 0.0
            igv = 0.0
            total = 0.0
            return
        }
        
        let cleanQty = cantidad.trimmingCharacters(in: .whitespacesAndNewlines)
        let qtyValue = Int32(cleanQty) ?? 0
        
        subtotal = Double(qtyValue) * producto.precio
        igv = subtotal * 0.18
        total = subtotal + igv
    }
    
    public func save() -> Bool {
        errorMessage = nil
        
        guard let cliente = selectedCliente else {
            errorMessage = "Selecciona un cliente."
            return false
        }
        
        guard let producto = selectedProducto else {
            errorMessage = "Selecciona un producto."
            return false
        }
        
        let cleanQty = cantidad.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let qtyValue = Int32(cleanQty), qtyValue > 0 else {
            errorMessage = "La cantidad debe ser un número entero mayor a 0."
            return false
        }
        
        guard producto.stock >= qtyValue else {
            errorMessage = "Stock insuficiente. Stock actual del producto: \(producto.stock)"
            return false
        }
        
        let result = registrarVentaUseCase.execute(cliente: cliente, producto: producto, cantidad: qtyValue)
        switch result {
        case .success:
            return true
        case .failure(let error):
            errorMessage = error.localizedDescription
            return false
        }
    }
}
