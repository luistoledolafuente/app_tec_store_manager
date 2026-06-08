import UIKit
import SwiftUI
import CoreData

public final class VentasListViewController: UIViewController {
    
    @IBOutlet public weak var tableView: UITableView!
    @IBOutlet public weak var searchBar: UISearchBar!
    @IBOutlet public weak var rangoFechaSegmentedControl: UISegmentedControl!
    
    private let ventaRepo = VentaRepository()
    private var ventas: [Venta] = []
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupFilters()
        loadVentas()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadVentas()
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        searchBar.delegate = self
    }
    
    private func setupFilters() {
        rangoFechaSegmentedControl.removeAllSegments()
        let items = ["Todas", "Hoy", "7 días"]
        for (index, item) in items.enumerated() {
            rangoFechaSegmentedControl.insertSegment(withTitle: item, at: index, animated: false)
        }
        rangoFechaSegmentedControl.selectedSegmentIndex = 0
    }
    
    public func loadVentas() {
        let searchText = searchBar.text ?? ""
        let selectedFilter = rangoFechaSegmentedControl.selectedSegmentIndex
        
        var fechaInicio: Date? = nil
        var fechaFin: Date? = nil
        
        let calendar = Calendar.current
        let now = Date()
        
        if selectedFilter == 1 { // Hoy
            fechaInicio = calendar.startOfDay(for: now)
            fechaFin = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: now)
        } else if selectedFilter == 2 { // Últimos 7 días
            let startOfToday = calendar.startOfDay(for: now)
            fechaInicio = calendar.date(byAdding: .day, value: -7, to: startOfToday)
            fechaFin = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: now)
        }
        
        ventas = ventaRepo.filtrar(
            clienteNombre: searchText.isEmpty ? nil : searchText,
            fechaInicio: fechaInicio,
            fechaFin: fechaFin
        )
        tableView.reloadData()
    }
    
    @IBAction public func filterChanged(_ sender: Any) {
        loadVentas()
    }
    
    @IBAction public func registrarVentaButtonTapped(_ sender: UIBarButtonItem) {
        let hostingController = makeRegistroVentaHostingController()
        self.present(hostingController, animated: true, completion: nil)
    }
    
    private func makeRegistroVentaHostingController() -> UIViewController {
        let viewModel = RegistroVentaViewModel()
        let saleView = RegistroVentaView(viewModel: viewModel) { [weak self] in
            self?.dismiss(animated: true, completion: {
                self?.loadVentas()
            })
        }
        let hostingVC = UIHostingController(rootView: saleView)
        hostingVC.modalPresentationStyle = .pageSheet
        return hostingVC
    }
}

// MARK: - UITableView Delegate & DataSource
extension VentasListViewController: UITableViewDelegate, UITableViewDataSource {
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return ventas.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "VentaCell", for: indexPath)
        let venta = ventas[indexPath.row]
        
        let clienteNombre: String
        if let cliente = venta.cliente {
            clienteNombre = "\(cliente.apellidos ?? ""), \(cliente.nombres ?? "")"
        } else {
            clienteNombre = "Cliente Desconocido"
        }
        
        let productoNombre: String
        if let producto = venta.producto {
            productoNombre = producto.nombre ?? "Producto"
        } else {
            productoNombre = "Producto Desconocido"
        }
        
        let cantidad = venta.cantidad
        let total = String(format: "S/ %.2f", venta.total)
        
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        let fechaString: String
        if let fecha = venta.fecha {
            fechaString = formatter.string(from: fecha)
        } else {
            fechaString = "-"
        }
        
        // Carga y renderizado de la imagen del producto vendido (Asset o Fallback)
        let imageName = venta.producto?.imagen ?? "caja"
        cell.imageView?.image = UIImage.makeAssetOrFallback(named: imageName, size: CGSize(width: 40, height: 40))
        cell.imageView?.layer.cornerRadius = 20
        cell.imageView?.clipsToBounds = true
        
        cell.textLabel?.text = "\(clienteNombre)"
        cell.textLabel?.textColor = AppTheme.text
        cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
        
        cell.detailTextLabel?.text = "Detalle: \(productoNombre) x\(cantidad) | Total: \(total) | \(fechaString)"
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.detailTextLabel?.font = UIFont.preferredFont(forTextStyle: .subheadline)
        
        // Mostrar el total en la derecha
        let label = UILabel()
        label.text = " \(total) "
        label.font = UIFont.boldSystemFont(ofSize: 13)
        label.textColor = AppTheme.accent
        label.sizeToFit()
        cell.accessoryView = label
        
        return cell
    }
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - UISearchBar Delegate
extension VentasListViewController: UISearchBarDelegate {
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        loadVentas()
    }
    
    public func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
