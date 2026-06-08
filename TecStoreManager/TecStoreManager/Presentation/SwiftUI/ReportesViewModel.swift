import Foundation
import Combine

@MainActor
public final class ReportesViewModel: ObservableObject {
    @Published public var totalVentas: Int = 0
    @Published public var montoVendido: Double = 0.0
    @Published public var cantidadClientes: Int = 0
    @Published public var productoMenorStock: Producto? = nil
    
    // Distribución de productos por categoría para el gráfico
    @Published public var categoryDistribution: [(category: String, count: Int)] = []
    
    private let getReportesUseCase: GetReportesUseCase
    private let productoRepo: ProductoRepository
    
    public init(
        ventaRepo: VentaRepository = VentaRepository(),
        clienteRepo: ClienteRepository = ClienteRepository(),
        productoRepo: ProductoRepository = ProductoRepository()
    ) {
        self.getReportesUseCase = GetReportesUseCase(ventaRepo: ventaRepo, clienteRepo: clienteRepo, productoRepo: productoRepo)
        self.productoRepo = productoRepo
        loadReport()
    }
    
    public func loadReport() {
        let summary = getReportesUseCase.execute()
        self.totalVentas = summary.totalVentas
        self.montoVendido = summary.montoVendido
        self.cantidadClientes = summary.cantidadClientes
        self.productoMenorStock = summary.productoMenorStock
        
        // Agrupar productos por categoría
        let productos = productoRepo.fetchAll()
        let grouped = Dictionary(grouping: productos) { $0.categoria ?? "Otros" }
        self.categoryDistribution = grouped.map { (key: String, value: [Producto]) in
            return (category: key, count: value.count)
        }.sorted { $0.count > $1.count }
    }
}
