import UIKit
import CoreLocation
import SwiftUI

public final class UbicacionViewController: UIViewController, CLLocationManagerDelegate {
    
    @IBOutlet public weak var infoLabel: UILabel!
    @IBOutlet public weak var referenceTextField: UITextField!
    @IBOutlet public weak var saveButton: UIButton!
    @IBOutlet public weak var mapContainerView: UIView!
    
    private let locationManager = CLLocationManager()
    private var currentCoordinate: CLLocationCoordinate2D? = nil
    private let mapViewModel = MapaUbicacionViewModel()
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupGPS()
        setupUI()
        embedMap()
    }
    
    private func setupGPS() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    private func setupUI() {
        saveButton.backgroundColor = AppTheme.accent
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 8
        saveButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        
        infoLabel.textColor = AppTheme.text
        infoLabel.text = "Buscando señal GPS..."
        
        referenceTextField.layer.borderColor = AppTheme.secondary.cgColor
        referenceTextField.layer.borderWidth = 1.0
        referenceTextField.layer.cornerRadius = 8
        referenceTextField.setLeftPaddingPoints(10)
        referenceTextField.textColor = AppTheme.text
    }
    
    private func embedMap() {
        let mapView = MapaUbicacionView(viewModel: mapViewModel)
        self.embedSwiftUIView(mapView, in: mapContainerView)
    }
    
    @IBAction public func registrarUbicacionTapped(_ sender: UIButton) {
        guard let coord = currentCoordinate else {
            mostrarAlerta(titulo: "Ubicación no disponible", mensaje: "Aún no se ha detectado tu señal GPS actual.")
            return
        }
        
        let referencia = referenceTextField.text ?? ""
        guard AppValidator.isNotEmpty(referencia) else {
            mostrarAlerta(titulo: "Referencia obligatoria", mensaje: "Por favor, ingresa una descripción o referencia para registrar la ubicación.")
            return
        }
        
        let exito = mapViewModel.guardarUbicacion(latitude: coord.latitude, longitude: coord.longitude, referencia: referencia)
        if exito {
            mostrarAlerta(titulo: "Ubicación Guardada", mensaje: "Se ha registrado el punto de venta exitosamente.")
            referenceTextField.text = ""
            referenceTextField.resignFirstResponder()
        } else {
            mostrarAlerta(titulo: "Error de Guardado", mensaje: "No se pudo registrar la ubicación en la base de datos.")
        }
    }
    
    // MARK: - CLLocationManagerDelegate
    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentCoordinate = location.coordinate
        
        infoLabel.text = String(format: "Latitud: %.5f, Longitud: %.5f", location.coordinate.latitude, location.coordinate.longitude)
        
        // Centrar mapa en la ubicación capturada
        mapViewModel.centerOnLocation(coordinate: location.coordinate)
        
        // Detener actualizaciones para ahorrar batería
        locationManager.stopUpdatingLocation()
    }
    
    public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        NSLog("Error al obtener ubicación GPS: %@", error.localizedDescription)
        infoLabel.text = "GPS inactivo o sin permisos."
    }
    
    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alert = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

// MARK: - Helper de Integración SwiftUI en UIKit
extension UIViewController {
    public func embedSwiftUIView<Content: View>(_ swiftUIView: Content, in containerView: UIView) {
        let hostingController = UIHostingController(rootView: swiftUIView)
        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(hostingController.view)
        
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: containerView.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        hostingController.didMove(toParent: self)
    }
}
