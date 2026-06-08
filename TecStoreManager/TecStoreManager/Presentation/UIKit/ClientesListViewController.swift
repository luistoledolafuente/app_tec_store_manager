import UIKit
import SwiftUI
import CoreData

public final class ClientesListViewController: UIViewController {
    
    @IBOutlet public weak var tableView: UITableView!
    @IBOutlet public weak var searchBar: UISearchBar!
    @IBOutlet public weak var estadoSwitch: UISwitch! // Activo: solo activos, Inactivo: todos
    
    private let clienteRepo = ClienteRepository()
    private var clientes: [Cliente] = []
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        loadClientes()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadClientes()
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        searchBar.delegate = self
    }
    
    public func loadClientes() {
        let searchText = searchBar.text ?? ""
        let soloActivos = estadoSwitch.isOn
        
        clientes = clienteRepo.filtrar(
            busqueda: searchText.isEmpty ? nil : searchText,
            soloActivos: soloActivos
        )
        tableView.reloadData()
    }
    
    @IBAction public func estadoFilterChanged(_ sender: UISwitch) {
        loadClientes()
    }
    
    @IBAction public func agregarButtonTapped(_ sender: UIBarButtonItem) {
        let hostingController = makeClienteFormHostingController(cliente: nil)
        self.present(hostingController, animated: true, completion: nil)
    }
    
    private func makeClienteFormHostingController(cliente: Cliente?) -> UIViewController {
        let viewModel = ClienteFormViewModel(cliente: cliente, clienteRepo: self.clienteRepo)
        let formView = ClienteFormView(viewModel: viewModel) { [weak self] in
            self?.dismiss(animated: true, completion: {
                self?.loadClientes()
            })
        }
        let hostingVC = UIHostingController(rootView: formView)
        hostingVC.modalPresentationStyle = .pageSheet
        return hostingVC
    }
}

// MARK: - UITableView Delegate & DataSource
extension ClientesListViewController: UITableViewDelegate, UITableViewDataSource {
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return clientes.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ClienteCell", for: indexPath)
        let cliente = clientes[indexPath.row]
        
        let nombres = cliente.nombres ?? ""
        let apellidos = cliente.apellidos ?? ""
        let dni = cliente.dni ?? ""
        let telefono = cliente.telefono ?? "-"
        let estado = cliente.estado ? "Activo" : "Inactivo"
        
        // Carga y renderizado de la imagen (Asset o Fallback)
        let imageName = cliente.imagen ?? "avatar1"
        cell.imageView?.image = UIImage.makeAssetOrFallback(named: imageName, size: CGSize(width: 40, height: 40))
        cell.imageView?.layer.cornerRadius = 20
        cell.imageView?.clipsToBounds = true
        
        cell.textLabel?.text = "\(apellidos), \(nombres)"
        cell.textLabel?.textColor = AppTheme.text
        cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
        
        cell.detailTextLabel?.text = "DNI: \(dni) | Tel: \(telefono) | Estado: \(estado)"
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.detailTextLabel?.font = UIFont.preferredFont(forTextStyle: .subheadline)
        
        // Indicador de estado activo/inactivo
        let badge = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 12))
        badge.layer.cornerRadius = 6
        badge.backgroundColor = cliente.estado ? AppTheme.secondary : .lightGray
        cell.accessoryView = badge
        
        return cell
    }
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let cliente = clientes[indexPath.row]
        let hostingController = makeClienteFormHostingController(cliente: cliente)
        self.present(hostingController, animated: true, completion: nil)
    }
    
    public func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let cliente = clientes[indexPath.row]
            
            let alert = UIAlertController(title: "Eliminar Cliente", message: "¿Estás seguro de que deseas eliminar a \(cliente.nombres ?? "")?", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel, handler: nil))
            alert.addAction(UIAlertAction(title: "Eliminar", style: .destructive, handler: { [weak self] _ in
                if let self = self {
                    let exito = self.clienteRepo.delete(cliente: cliente)
                    if exito {
                        self.loadClientes()
                    }
                }
            }))
            self.present(alert, animated: true, completion: nil)
        }
    }
}

// MARK: - UISearchBar Delegate
extension ClientesListViewController: UISearchBarDelegate {
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        loadClientes()
    }
    
    public func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
