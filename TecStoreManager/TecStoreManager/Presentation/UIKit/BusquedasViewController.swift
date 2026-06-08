import UIKit
import CoreData

public final class BusquedasViewController: UIViewController {
    
    @IBOutlet public weak var tipoBusquedaSegmentedControl: UISegmentedControl!
    @IBOutlet public weak var searchBar: UISearchBar!
    @IBOutlet public weak var tableView: UITableView!
    
    private let productoRepo = ProductoRepository()
    private let clienteRepo = ClienteRepository()
    private let ventaRepo = VentaRepository()
    
    private var productosResult: [Producto] = []
    private var clientesResult: [Cliente] = []
    private var ventasResult: [Venta] = []
    
    private enum TipoBusqueda: Int {
        case productos = 0
        case clientes = 1
        case ventas = 2
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupSegmentedControl()
        ejecutarBusqueda()
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        searchBar.delegate = self
    }
    
    private func setupSegmentedControl() {
        tipoBusquedaSegmentedControl.removeAllSegments()
        tipoBusquedaSegmentedControl.insertSegment(withTitle: "Productos", at: 0, animated: false)
        tipoBusquedaSegmentedControl.insertSegment(withTitle: "Clientes", at: 1, animated: false)
        tipoBusquedaSegmentedControl.insertSegment(withTitle: "Ventas", at: 2, animated: false)
        tipoBusquedaSegmentedControl.selectedSegmentIndex = 0
    }
    
    public func ejecutarBusqueda() {
        let searchText = searchBar.text ?? ""
        let seleccion = TipoBusqueda(rawValue: tipoBusquedaSegmentedControl.selectedSegmentIndex) ?? .productos
        
        switch seleccion {
        case .productos:
            productosResult = productoRepo.filtrar(nombre: searchText.isEmpty ? nil : searchText, categoria: nil, stockMinimo: nil)
            clientesResult = []
            ventasResult = []
            
        case .clientes:
            clientesResult = clienteRepo.filtrar(busqueda: searchText.isEmpty ? nil : searchText, soloActivos: false)
            productosResult = []
            ventasResult = []
            
        case .ventas:
            ventasResult = ventaRepo.filtrar(clienteNombre: searchText.isEmpty ? nil : searchText, fechaInicio: nil, fechaFin: nil)
            productosResult = []
            clientesResult = []
        }
        
        tableView.reloadData()
    }
    
    @IBAction public func tipoBusquedaChanged(_ sender: UISegmentedControl) {
        searchBar.text = ""
        ejecutarBusqueda()
    }
}

// MARK: - UITableView Delegate & DataSource
extension BusquedasViewController: UITableViewDelegate, UITableViewDataSource {
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let seleccion = TipoBusqueda(rawValue: tipoBusquedaSegmentedControl.selectedSegmentIndex) ?? .productos
        switch seleccion {
        case .productos: return productosResult.count
        case .clientes: return clientesResult.count
        case .ventas: return ventasResult.count
        }
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BusquedaCell", for: indexPath)
        let seleccion = TipoBusqueda(rawValue: tipoBusquedaSegmentedControl.selectedSegmentIndex) ?? .productos
        
        // Limpiar vistas previas personalizadas
        cell.accessoryView = nil
        cell.accessoryType = .none
        
        switch seleccion {
        case .productos:
            let prod = productosResult[indexPath.row]
            
            // Carga y renderizado de la imagen (Asset o Fallback)
            let imageName = prod.imagen ?? "manzana"
            cell.imageView?.image = UIImage.makeAssetOrFallback(named: imageName, size: CGSize(width: 40, height: 40))
            cell.imageView?.layer.cornerRadius = 20
            cell.imageView?.clipsToBounds = true
            
            cell.textLabel?.text = prod.nombre
            cell.textLabel?.textColor = AppTheme.text
            cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
            
            let stockStatus = prod.stock > 0 ? "Stock: \(prod.stock)" : "Sin stock"
            cell.detailTextLabel?.text = "Código: \(prod.codigo ?? "") | Categ: \(prod.categoria ?? "") | S/ \(String(format: "%.2f", prod.precio)) | \(stockStatus)"
            cell.detailTextLabel?.textColor = .secondaryLabel
            
            let badge = UILabel()
            badge.text = " S/ \(String(format: "%.2f", prod.precio)) "
            badge.font = UIFont.boldSystemFont(ofSize: 12)
            badge.textColor = .white
            badge.backgroundColor = AppTheme.primary
            badge.layer.cornerRadius = 4
            badge.clipsToBounds = true
            badge.sizeToFit()
            cell.accessoryView = badge
            
        case .clientes:
            let cli = clientesResult[indexPath.row]
            
            // Carga y renderizado de la imagen (Asset o Fallback)
            let imageName = cli.imagen ?? "avatar1"
            cell.imageView?.image = UIImage.makeAssetOrFallback(named: imageName, size: CGSize(width: 40, height: 40))
            cell.imageView?.layer.cornerRadius = 20
            cell.imageView?.clipsToBounds = true
            
            cell.textLabel?.text = "\(cli.apellidos ?? ""), \(cli.nombres ?? "")"
            cell.textLabel?.textColor = AppTheme.text
            cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
            
            cell.detailTextLabel?.text = "DNI: \(cli.dni ?? "") | Correo: \(cli.correo ?? "-")"
            cell.detailTextLabel?.textColor = .secondaryLabel
            
            let indicator = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
            indicator.layer.cornerRadius = 5
            indicator.backgroundColor = cli.estado ? AppTheme.secondary : .lightGray
            cell.accessoryView = indicator
            
        case .ventas:
            let vta = ventasResult[indexPath.row]
            
            // Carga y renderizado de la imagen del producto vendido (Asset o Fallback)
            let imageName = vta.producto?.imagen ?? "caja"
            cell.imageView?.image = UIImage.makeAssetOrFallback(named: imageName, size: CGSize(width: 40, height: 40))
            cell.imageView?.layer.cornerRadius = 20
            cell.imageView?.clipsToBounds = true
            
            let cliNombre: String
            if let cliente = vta.cliente {
                cliNombre = "\(cliente.apellidos ?? ""), \(cliente.nombres ?? "")"
            } else {
                cliNombre = "Cliente Desconocido"
            }
            
            cell.textLabel?.text = "Venta a: \(cliNombre)"
            cell.textLabel?.textColor = AppTheme.text
            cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
            
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            
            let fechaString: String
            if let fecha = vta.fecha {
                fechaString = formatter.string(from: fecha)
            } else {
                fechaString = "-"
            }
            
            let prodNombre: String
            if let producto = vta.producto {
                prodNombre = producto.nombre ?? "Producto"
            } else {
                prodNombre = "Producto Desconocido"
            }
            
            cell.detailTextLabel?.text = "Producto: \(prodNombre) x\(vta.cantidad) | Total: S/ \(String(format: "%.2f", vta.total)) | \(fechaString)"
            cell.detailTextLabel?.textColor = .secondaryLabel
            
            let amountLabel = UILabel()
            amountLabel.text = " S/ \(String(format: "%.2f", vta.total)) "
            amountLabel.font = UIFont.boldSystemFont(ofSize: 12)
            amountLabel.textColor = AppTheme.accent
            amountLabel.sizeToFit()
            cell.accessoryView = amountLabel
        }
        
        return cell
    }
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - UISearchBar Delegate
extension BusquedasViewController: UISearchBarDelegate {
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        ejecutarBusqueda()
    }
    
    public func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
