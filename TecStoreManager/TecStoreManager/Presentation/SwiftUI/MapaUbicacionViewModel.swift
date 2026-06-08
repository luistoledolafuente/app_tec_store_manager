import Foundation
import Combine
import MapKit
import CoreLocation
import CoreData

@MainActor
public final class MapaUbicacionViewModel: ObservableObject {
    @Published public var pinLocations: [UbicacionPin] = []
    @Published public var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -12.04318, longitude: -76.95318), // Lima, por defecto Tecsup
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    
    private let ubicacionRepo: UbicacionRepository
    
    public init(ubicacionRepo: UbicacionRepository = UbicacionRepository()) {
        self.ubicacionRepo = ubicacionRepo
        loadLocations()
    }
    
    public func loadLocations() {
        let savedUbicaciones = ubicacionRepo.fetchAll()
        self.pinLocations = savedUbicaciones.map { (ub: Ubicacion) in
            UbicacionPin(
                id: ub.objectID.uriRepresentation().absoluteString,
                coordinate: CLLocationCoordinate2D(latitude: ub.latitud, longitude: ub.longitud),
                direccionReferencia: ub.direccionReferencia ?? "Ubicación Registrada"
            )
        }
        
        // Centrar en la última ubicación registrada si existe
        if let latest = savedUbicaciones.first {
            region.center = CLLocationCoordinate2D(latitude: latest.latitud, longitude: latest.longitud)
        }
    }
    
    public func centerOnLocation(coordinate: CLLocationCoordinate2D) {
        region.center = coordinate
    }
    
    public func guardarUbicacion(latitude: Double, longitude: Double, referencia: String) -> Bool {
        let result = ubicacionRepo.create(latitud: latitude, longitud: longitude, direccionReferencia: referencia, fechaRegistro: Date())
        if result != nil {
            loadLocations()
            return true
        }
        return false
    }
}

// MARK: - Ubicacion Pin Struct para MapKit
public struct UbicacionPin: Identifiable, Equatable {
    public let id: String
    public let coordinate: CLLocationCoordinate2D
    public let direccionReferencia: String
    
    public static func == (lhs: UbicacionPin, rhs: UbicacionPin) -> Bool {
        return lhs.id == rhs.id
    }
}
