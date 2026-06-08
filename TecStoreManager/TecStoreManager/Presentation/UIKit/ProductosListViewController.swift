import UIKit
import SwiftUI
import CoreData

public final class ProductosListViewController: UIViewController {
    
    @IBOutlet public weak var tableView: UITableView!
    @IBOutlet public weak var searchBar: UISearchBar!
    @IBOutlet public weak var categoriaSegmentedControl: UISegmentedControl!
    
    private let productoRepo = ProductoRepository()
    private var productos: [Producto] = []
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupFilters()
        loadProductos()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadProductos()
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        searchBar.delegate = self
    }
    
    private func setupFilters() {
        categoriaSegmentedControl.removeAllSegments()
        let items = ["Todos", "Tecnología", "Hogar", "Moda", "Alimentos"]
        for (index, item) in items.enumerated() {
            categoriaSegmentedControl.insertSegment(withTitle: item, at: index, animated: false)
        }
        categoriaSegmentedControl.selectedSegmentIndex = 0
    }
    
    public func loadProductos() {
        let searchText = searchBar.text ?? ""
        let selectedCategory = categoriaSegmentedControl.titleForSegment(at: categoriaSegmentedControl.selectedSegmentIndex) ?? "Todos"
        
        productos = productoRepo.filtrar(
            nombre: searchText.isEmpty ? nil : searchText,
            categoria: selectedCategory == "Todos" ? nil : selectedCategory,
            stockMinimo: nil
        )
        tableView.reloadData()
    }
    
    @IBAction public func filterChanged(_ sender: Any) {
        loadProductos()
    }
    
    @IBAction public func agregarButtonTapped(_ sender: UIBarButtonItem) {
        let hostingController = makeProductoFormHostingController(producto: nil)
        self.present(hostingController, animated: true, completion: nil)
    }
    
    // Helper requerido para instanciar el UIHostingController de forma limpia
    private func makeProductoFormHostingController(producto: Producto?) -> UIViewController {
        let viewModel = ProductoFormViewModel(producto: producto, productoRepo: self.productoRepo)
        let formView = ProductoFormView(viewModel: viewModel) { [weak self] in
            self?.dismiss(animated: true, completion: {
                self?.loadProductos()
            })
        }
        let hostingVC = UIHostingController(rootView: formView)
        hostingVC.modalPresentationStyle = .pageSheet
        return hostingVC
    }
}

// MARK: - UITableView Delegate & DataSource
extension ProductosListViewController: UITableViewDelegate, UITableViewDataSource {
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return productos.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProductoCell", for: indexPath)
        let producto = productos[indexPath.row]
        
        let nombre = producto.nombre ?? "Desconocido"
        let codigo = producto.codigo ?? ""
        let categoria = producto.categoria ?? ""
        let precio = String(format: "S/ %.2f", producto.precio)
        let stock = "\(producto.stock) unidades"
        
        // Carga y renderizado de la imagen (Asset o Fallback)
        let imageName = producto.imagen ?? "manzana"
        cell.imageView?.image = UIImage.makeAssetOrFallback(named: imageName, size: CGSize(width: 40, height: 40))
        cell.imageView?.layer.cornerRadius = 20
        cell.imageView?.clipsToBounds = true
        
        cell.textLabel?.text = "\(nombre) (\(codigo))"
        cell.textLabel?.textColor = AppTheme.text
        cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
        
        cell.detailTextLabel?.text = "Categoría: \(categoria) | Precio: \(precio) | Stock: \(stock)"
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.detailTextLabel?.font = UIFont.preferredFont(forTextStyle: .subheadline)
        
        // Indicador visual de stock bajo
        if producto.stock <= 3 {
            let label = UILabel()
            label.text = " STOCK BAJO "
            label.font = UIFont.boldSystemFont(ofSize: 10)
            label.textColor = .white
            label.backgroundColor = AppTheme.error
            label.layer.cornerRadius = 4
            label.clipsToBounds = true
            label.sizeToFit()
            cell.accessoryView = label
        } else {
            cell.accessoryView = nil
            cell.accessoryType = .disclosureIndicator
        }
        
        return cell
    }
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let producto = productos[indexPath.row]
        let hostingController = makeProductoFormHostingController(producto: producto)
        self.present(hostingController, animated: true, completion: nil)
    }
    
    public func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let producto = productos[indexPath.row]
            
            let alert = UIAlertController(title: "Eliminar Producto", message: "¿Estás seguro de que deseas eliminar \(producto.nombre ?? "")?", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel, handler: nil))
            alert.addAction(UIAlertAction(title: "Eliminar", style: .destructive, handler: { [weak self] _ in
                if let self = self {
                    let exito = self.productoRepo.delete(producto: producto)
                    if exito {
                        self.loadProductos()
                    }
                }
            }))
            self.present(alert, animated: true, completion: nil)
        }
    }
}

// MARK: - UISearchBar Delegate
extension ProductosListViewController: UISearchBarDelegate {
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        loadProductos()
    }
    
    public func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
