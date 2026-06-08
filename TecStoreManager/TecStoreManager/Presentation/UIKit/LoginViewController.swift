import UIKit

public final class LoginViewController: UIViewController {
    
    @IBOutlet public weak var usuarioTextField: UITextField!
    @IBOutlet public weak var contrasenaTextField: UITextField!
    
    private let loginUseCase = LoginUseCase()
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        // Estilizar campos para coincidir con la paleta de colores corporativos
        usuarioTextField.layer.borderColor = AppTheme.secondary.cgColor
        usuarioTextField.layer.borderWidth = 1.0
        usuarioTextField.layer.cornerRadius = 8
        usuarioTextField.textColor = AppTheme.text
        
        contrasenaTextField.layer.borderColor = AppTheme.secondary.cgColor
        contrasenaTextField.layer.borderWidth = 1.0
        contrasenaTextField.layer.cornerRadius = 8
        contrasenaTextField.textColor = AppTheme.text
        
        // Agregar padding a los textfields para mejorar la UX
        usuarioTextField.setLeftPaddingPoints(10)
        contrasenaTextField.setLeftPaddingPoints(10)
    }
    
    @IBAction public func ingresarButtonTapped(_ sender: UIButton) {
        let username = usuarioTextField.text ?? ""
        let password = contrasenaTextField.text ?? ""
        
        let result = loginUseCase.execute(nombreUsuario: username, contrasena: password)
        switch result {
        case .success(let usuario):
            NSLog("Login exitoso para el usuario: %@", usuario.nombreUsuario ?? "")
            
            // Instanciar el Tab Bar Controller configurado directamente en el Storyboard
            let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)
            
            guard let tabBarController = storyboard.instantiateViewController(withIdentifier: "tab-00-bar") as? UITabBarController else {
                self.mostrarAlerta(titulo: "Error de Carga", mensaje: "No se pudo instanciar la navegación principal desde el Storyboard.")
                return
            }
            
            // Personalizar Navigation Bar (Top Bar) con color primario del Style Guide en todos los Navigation Controllers de las pestañas
            let navAppearance = UINavigationBarAppearance()
            navAppearance.configureWithOpaqueBackground()
            navAppearance.backgroundColor = AppTheme.primary
            navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            
            if let viewControllers = tabBarController.viewControllers {
                for vc in viewControllers {
                    if let nav = vc as? UINavigationController {
                        nav.navigationBar.standardAppearance = navAppearance
                        nav.navigationBar.scrollEdgeAppearance = navAppearance
                        nav.navigationBar.tintColor = .white
                    }
                }
            }
            
            // Personalizar Tab Bar (Bottom Menu)
            if #available(iOS 15.0, *) {
                let tabAppearance = UITabBarAppearance()
                tabAppearance.configureWithOpaqueBackground()
                tabAppearance.backgroundColor = .white
                tabAppearance.stackedLayoutAppearance.selected.iconColor = AppTheme.secondary
                tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: AppTheme.secondary]
                tabAppearance.stackedLayoutAppearance.normal.iconColor = .gray
                tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.gray]
                
                tabBarController.tabBar.standardAppearance = tabAppearance
                tabBarController.tabBar.scrollEdgeAppearance = tabAppearance
            } else {
                tabBarController.tabBar.barTintColor = .white
                tabBarController.tabBar.tintColor = AppTheme.secondary
                tabBarController.tabBar.unselectedItemTintColor = .gray
            }
            
            // Transición fluida a la raíz de la app
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                    window.rootViewController = tabBarController
                }, completion: nil)
            }
            
            
        case .failure(let error):
            mostrarAlerta(titulo: "Error de Ingreso", mensaje: error.localizedDescription)
        }
    }
    
    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alert = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

// Extensión rápida para añadir padding interno horizontal a UITextField
extension UITextField {
    func setLeftPaddingPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
}
