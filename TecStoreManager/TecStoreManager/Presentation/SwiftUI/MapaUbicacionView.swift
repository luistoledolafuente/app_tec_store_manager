import SwiftUI
import MapKit

public struct MapaUbicacionView: View {
    @ObservedObject var viewModel: MapaUbicacionViewModel
    
    public init(viewModel: MapaUbicacionViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        ZStack {
            // Mapa con anotaciones personalizadas
            Map(coordinateRegion: $viewModel.region, showsUserLocation: true, annotationItems: viewModel.pinLocations) { pin in
                MapAnnotation(coordinate: pin.coordinate) {
                    VStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .resizable()
                            .frame(width: 32, height: 32)
                            .foregroundColor(AppTheme.accentColor)
                            .background(Color.white.clipShape(Circle()))
                            .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 2)
                        
                        Text(pin.direccionReferencia)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.textColor)
                            .padding(6)
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(8)
                            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                    }
                }
            }
            .ignoresSafeArea()
            
            // Panel inferior moderno con ubicaciones guardadas
            VStack {
                Spacer()
                
                if !viewModel.pinLocations.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Puntos de Venta Registrados")
                            .font(.headline)
                            .foregroundColor(AppTheme.primaryColor)
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(viewModel.pinLocations) { pin in
                                    Button(action: {
                                        withAnimation(.easeInOut(duration: 0.6)) {
                                            viewModel.centerOnLocation(coordinate: pin.coordinate)
                                        }
                                    }) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack {
                                                Image(systemName: "mappin.and.ellipse")
                                                    .foregroundColor(AppTheme.accentColor)
                                                    .font(.footnote)
                                                Text(pin.direccionReferencia)
                                                    .font(.subheadline)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(AppTheme.textColor)
                                                    .lineLimit(1)
                                            }
                                            
                                            Text(String(format: "Lat: %.5f, Lon: %.5f", pin.coordinate.latitude, pin.coordinate.longitude))
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(Color.white)
                                        .cornerRadius(10)
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                        }
                    }
                    .background(Color.white.opacity(0.92))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: -4)
                    .padding()
                } else {
                    VStack {
                        Text("No hay ubicaciones registradas")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Color.white.opacity(0.85))
                            .cornerRadius(10)
                            .shadow(radius: 2)
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .onAppear {
            viewModel.loadLocations()
        }
    }
}
