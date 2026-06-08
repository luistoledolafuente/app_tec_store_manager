import UIKit

public final class MainMenuViewController: UIViewController {
    
    // Outlets para mostrar (lista de Más opciones)
    @IBOutlet public weak var ubicacionButton: UIButton!
    @IBOutlet public weak var reportesButton: UIButton!
    @IBOutlet public weak var acercaDeButton: UIButton!
    @IBOutlet public weak var cerrarSesionButton: UIButton!
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        self.navigationItem.hidesBackButton = true
        self.title = "Más Opciones"
        
        // Habilitar auto layout programático para re-posicionamiento
        ubicacionButton.translatesAutoresizingMaskIntoConstraints = false
        reportesButton.translatesAutoresizingMaskIntoConstraints = false
        acercaDeButton.translatesAutoresizingMaskIntoConstraints = false
        cerrarSesionButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Establecer restricciones de lista vertical alineadas arriba
        NSLayoutConstraint.activate([
            // Botón 1: Ubicación
            ubicacionButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 25),
            ubicacionButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            ubicacionButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            ubicacionButton.heightAnchor.constraint(equalToConstant: 64),
            
            // Botón 2: Reportes
            reportesButton.topAnchor.constraint(equalTo: ubicacionButton.bottomAnchor, constant: 16),
            reportesButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            reportesButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            reportesButton.heightAnchor.constraint(equalToConstant: 64),
            
            // Botón 3: Acerca De
            acercaDeButton.topAnchor.constraint(equalTo: reportesButton.bottomAnchor, constant: 16),
            acercaDeButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            acercaDeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            acercaDeButton.heightAnchor.constraint(equalToConstant: 64),
            
            // Botón 4: Cerrar Sesión
            cerrarSesionButton.topAnchor.constraint(equalTo: acercaDeButton.bottomAnchor, constant: 16),
            cerrarSesionButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            cerrarSesionButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            cerrarSesionButton.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        // Estilizar botones con iconos, texto de lujo y chevron
        stylizeButton(ubicacionButton, title: "Ubicación GPS y Mapa", iconName: "map.fill", iconColor: AppTheme.secondary)
        stylizeButton(reportesButton, title: "Reportes de Ventas", iconName: "chart.bar.xaxis", iconColor: AppTheme.secondary)
        stylizeButton(acercaDeButton, title: "Acerca de TecStore", iconName: "info.circle.fill", iconColor: AppTheme.secondary)
        stylizeButton(cerrarSesionButton, title: "Cerrar Sesión", iconName: "rectangle.portrait.and.arrow.right.fill", iconColor: AppTheme.error)
        
        // Estilo de barra de navegación usando el tema de la aplicación
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = AppTheme.primary
            appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            
            navigationController?.navigationBar.standardAppearance = appearance
            navigationController?.navigationBar.scrollEdgeAppearance = appearance
            navigationController?.navigationBar.tintColor = .white
        } else {
            navigationController?.navigationBar.barTintColor = AppTheme.primary
            navigationController?.navigationBar.tintColor = .white
            navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        }
    }
    
    private func stylizeButton(_ btn: UIButton, title: String, iconName: String, iconColor: UIColor) {
        btn.backgroundColor = .white
        btn.layer.borderColor = UIColor(red: 0.92, green: 0.94, blue: 0.96, alpha: 1.0).cgColor
        btn.layer.borderWidth = 1.5
        btn.layer.cornerRadius = 14
        
        // Sombra premium sutil
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOpacity = 0.03
        btn.layer.shadowOffset = CGSize(width: 0, height: 3)
        btn.layer.shadowRadius = 4
        btn.layer.masksToBounds = false
        
        // Configurar contenido
        btn.contentHorizontalAlignment = .left
        
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.image = UIImage(systemName: iconName)
            config.imagePadding = 12
            config.imagePlacement = .leading
            config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            
            var container = AttributeContainer()
            container.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            container.foregroundColor = btn == cerrarSesionButton ? AppTheme.error : AppTheme.text
            config.attributedTitle = AttributedString(title, attributes: container)
            
            config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20)
            btn.configuration = config
            btn.tintColor = iconColor
        } else {
            btn.setTitle("      \(title)", for: .normal)
            btn.setTitleColor(btn == cerrarSesionButton ? AppTheme.error : AppTheme.text, for: .normal)
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            btn.contentEdgeInsets = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
            
            let iconView = UIImageView(image: UIImage(systemName: iconName))
            iconView.tintColor = iconColor
            iconView.translatesAutoresizingMaskIntoConstraints = false
            btn.addSubview(iconView)
            
            NSLayoutConstraint.activate([
                iconView.leadingAnchor.constraint(equalTo: btn.leadingAnchor, constant: 20),
                iconView.centerYAnchor.constraint(equalTo: btn.centerYAnchor),
                iconView.widthAnchor.constraint(equalToConstant: 22),
                iconView.heightAnchor.constraint(equalToConstant: 22)
            ])
        }
        
        // Indicador visual de flecha (chevron) en la derecha (excepto para cerrar sesión)
        if btn != cerrarSesionButton {
            let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
            arrow.tintColor = AppTheme.secondary
            arrow.translatesAutoresizingMaskIntoConstraints = false
            btn.addSubview(arrow)
            NSLayoutConstraint.activate([
                arrow.trailingAnchor.constraint(equalTo: btn.trailingAnchor, constant: -20),
                arrow.centerYAnchor.constraint(equalTo: btn.centerYAnchor),
                arrow.widthAnchor.constraint(equalToConstant: 8),
                arrow.heightAnchor.constraint(equalToConstant: 14)
            ])
        }
    }
    
    @objc private func cerrarSesionAction() {
        cerrarSesionButtonTapped(cerrarSesionButton as Any)
    }
    
    @IBAction public func cerrarSesionButtonTapped(_ sender: Any) {
        let alert = UIAlertController(title: "Cerrar Sesión", message: "¿Estás seguro de que deseas salir?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "Salir", style: .destructive, handler: { [weak self] _ in
            guard let self = self else { return }
            let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)
            
            // Restablecer el Login navigation controller (gen-01-053) como la raíz del window
            if let loginNav = storyboard.instantiateViewController(withIdentifier: "gen-01-053") as? UINavigationController,
               let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                    window.rootViewController = loginNav
                }, completion: nil)
            }
        }))
        self.present(alert, animated: true, completion: nil)
    }
}
