import Testing
import CoreData
import Foundation
@testable import TecStoreManager

struct TecStoreManagerTests {

    @Test func testCoreDataCRUDAndSales() async throws {
        let context = CoreDataStack.shared.viewContext
        let productoRepo = ProductoRepository(context: context)
        let clienteRepo = ClienteRepository(context: context)
        let ventaRepo = VentaRepository(context: context)
        let registrarVentaUseCase = RegistrarVentaUseCase(ventaRepo: ventaRepo, productoRepo: productoRepo)
        let getReportesUseCase = GetReportesUseCase(ventaRepo: ventaRepo, clienteRepo: clienteRepo, productoRepo: productoRepo)
        
        // 1. Limpiar base de datos para asegurar consistencia
        let fetchRequest1 = NSFetchRequest<NSFetchRequestResult>(entityName: "Venta")
        let deleteRequest1 = NSBatchDeleteRequest(fetchRequest: fetchRequest1)
        
        let fetchRequest2 = NSFetchRequest<NSFetchRequestResult>(entityName: "Cliente")
        let deleteRequest2 = NSBatchDeleteRequest(fetchRequest: fetchRequest2)
        
        let fetchRequest3 = NSFetchRequest<NSFetchRequestResult>(entityName: "Producto")
        let deleteRequest3 = NSBatchDeleteRequest(fetchRequest: fetchRequest3)
        
        _ = try? context.execute(deleteRequest1)
        _ = try? context.execute(deleteRequest2)
        _ = try? context.execute(deleteRequest3)
        try? context.save()
        
        // 2. Test Producto CRUD
        let producto = productoRepo.create(
            codigo: "PTEST001",
            nombre: "Producto Test",
            categoria: "Tecnología",
            precio: 100.0,
            stock: 10,
            fechaRegistro: Date(),
            estado: true
        )
        #expect(producto != nil)
        #expect(producto?.stock == 10)
        #expect(producto?.precio == 100.0)
        
        // 3. Test Cliente CRUD
        let cliente = clienteRepo.create(
            dni: "99999999",
            nombres: "Juan",
            apellidos: "Perez",
            telefono: "987654321",
            correo: "juan@test.com",
            direccion: "Calle Falsa 123",
            estado: true
        )
        #expect(cliente != nil)
        #expect(cliente?.dni == "99999999")
        
        // 4. Test Venta CRUD (cantidad: 3)
        let result = registrarVentaUseCase.execute(cliente: cliente!, producto: producto!, cantidad: 3)
        switch result {
        case .success(let venta):
            #expect(venta.cantidad == 3)
            #expect(venta.precioUnitario == 100.0)
            #expect(venta.subtotal == 300.0)
            #expect(venta.igv == 300.0 * 0.18)
            #expect(venta.total == 354.0) // subtotal 300 + 54 (18% IGV)
            #expect(producto?.stock == 7) // Se debe haber descontado el stock (10 - 3 = 7)
        case .failure(let error):
            Issue.record("Error al registrar la venta: \(error)")
        }
        
        // 5. Test Reportes
        let reportes = getReportesUseCase.execute()
        #expect(reportes.totalVentas == 1)
        #expect(reportes.montoVendido == 354.0)
        #expect(reportes.cantidadClientes == 1)
        #expect(reportes.productoMenorStock?.codigo == "PTEST001")
        #expect(reportes.productoMenorStock?.stock == 7)
    }
}
