import UIKit

public final class RegisterUserViewController: UIViewController {
    
    @IBOutlet public weak var usuarioTextField: UITextField!
    @IBOutlet public weak var contrasenaTextField: UITextField!
    @IBOutlet public weak var confirmarContrasenaTextField: UITextField!
    
    private let registrarUseCase = RegistrarUsuarioUseCase()
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        usuarioTextField.layer.borderColor = AppTheme.secondary.cgColor
        usuarioTextField.layer.borderWidth = 1.0
        usuarioTextField.layer.cornerRadius = 8
        usuarioTextField.textColor = AppTheme.text
        usuarioTextField.setLeftPaddingPoints(10)
        
        contrasenaTextField.layer.borderColor = AppTheme.secondary.cgColor
        contrasenaTextField.layer.borderWidth = 1.0
        contrasenaTextField.layer.cornerRadius = 8
        contrasenaTextField.textColor = AppTheme.text
        contrasenaTextField.setLeftPaddingPoints(10)
        
        confirmarContrasenaTextField.layer.borderColor = AppTheme.secondary.cgColor
        confirmarContrasenaTextField.layer.borderWidth = 1.0
        confirmarContrasenaTextField.layer.cornerRadius = 8
        confirmarContrasenaTextField.textColor = AppTheme.text
        confirmarContrasenaTextField.setLeftPaddingPoints(10)
    }
    
    @IBAction public func registrarButtonTapped(_ sender: UIButton) {
        let username = usuarioTextField.text ?? ""
        let password = contrasenaTextField.text ?? ""
        let confirmPassword = confirmarContrasenaTextField.text ?? ""
        
        guard !username.isEmpty && !password.isEmpty else {
            mostrarAlerta(titulo: "Campos Vacíos", mensaje: "Todos los campos son obligatorios.")
            return
        }
        
        guard password == confirmPassword else {
            mostrarAlerta(titulo: "Contraseñas no coinciden", mensaje: "La contraseña y su confirmación deben ser idénticas.")
            return
        }
        
        let result = registrarUseCase.execute(nombreUsuario: username, contrasena: password)
        switch result {
        case .success:
            let alert = UIAlertController(title: "Registro Exitoso", message: "El usuario se ha registrado correctamente.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default, handler: { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
                self?.dismiss(animated: true, completion: nil)
            }))
            self.present(alert, animated: true, completion: nil)
            
        case .failure(let error):
            mostrarAlerta(titulo: "Error de Registro", mensaje: error.localizedDescription)
        }
    }
    
    @IBAction public func volverButtonTapped(_ sender: UIButton) {
        if let nav = self.navigationController {
            nav.popViewController(animated: true)
        } else {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alert = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
