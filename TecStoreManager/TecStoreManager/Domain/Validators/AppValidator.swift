import Foundation

public final class AppValidator {
    
    /// Valida que una cadena no esté vacía ni contenga solo espacios en blanco.
    public static func isNotEmpty(_ value: String) -> Bool {
        return !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// Valida que el correo tenga un formato básico correcto.
    public static func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    /// Valida que el DNI tenga exactamente 8 caracteres numéricos.
    public static func isValidDNI(_ dni: String) -> Bool {
        let dniRegEx = "^[0-9]{8}$"
        let dniPred = NSPredicate(format:"SELF MATCHES %@", dniRegEx)
        return dniPred.evaluate(with: dni)
    }
    
    /// Valida que el precio sea mayor que 0.
    public static func isValidPrice(_ price: Double) -> Bool {
        return price > 0.0
    }
    
    /// Valida que el stock sea mayor o igual que 0.
    public static func isValidStock(_ stock: Int32) -> Bool {
        return stock >= 0
    }
}
