import SwiftUI

public struct ClienteFormView: View {
    @ObservedObject var viewModel: ClienteFormViewModel
    var onSaveSuccess: () -> Void
    
    public init(viewModel: ClienteFormViewModel, onSaveSuccess: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onSaveSuccess = onSaveSuccess
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundColor.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Form {
                        Section(header: Text("Avatar del Cliente").foregroundColor(AppTheme.primaryColor)) {
                            VStack(spacing: 12) {
                                // Mostrar la foto seleccionada de la galería si existe, de lo contrario el fallback
                                if let uiImage = viewModel.selectedUIImage {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 85, height: 85)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(AppTheme.secondaryColor, lineWidth: 2.5))
                                        .padding(.vertical, 8)
                                } else {
                                    AssetOrFallbackView(name: viewModel.imagen, size: 85)
                                        .padding(.vertical, 8)
                                }
                                
                                // Botón para abrir la galería
                                Button(action: {
                                    viewModel.showingImagePicker = true
                                }) {
                                    HStack {
                                        Image(systemName: "photo.on.rectangle")
                                        Text("Subir Imagen desde Galería")
                                    }
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                                    .background(AppTheme.secondaryColor)
                                    .cornerRadius(8)
                                    .shadow(color: AppTheme.secondaryColor.opacity(0.3), radius: 3, x: 0, y: 2)
                                }
                                
                                Text("O selecciona un avatar predefinido:")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .padding(.top, 6)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(viewModel.imagenesDisponibles, id: \.self) { item in
                                            let isSelected = viewModel.imagen == item && viewModel.selectedUIImage == nil
                                            VStack(spacing: 4) {
                                                AssetOrFallbackView(name: item, size: 48)
                                                    .overlay(
                                                        Circle()
                                                            .stroke(isSelected ? AppTheme.secondaryColor : Color.clear, lineWidth: 2.5)
                                                    )
                                                    .scaleEffect(isSelected ? 1.1 : 1.0)
                                                    .onTapGesture {
                                                        // Limpiar la imagen personalizada al seleccionar un avatar predefinido
                                                        viewModel.selectedUIImage = nil
                                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                                            viewModel.imagen = item
                                                        }
                                                    }
                                                
                                                Text(item.capitalized)
                                                    .font(.system(size: 10, weight: isSelected ? .bold : .regular))
                                                    .foregroundColor(isSelected ? AppTheme.secondaryColor : .secondary)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 6)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .sheet(isPresented: $viewModel.showingImagePicker) {
                                ImagePicker(selectedImage: $viewModel.selectedUIImage)
                            }
                        }
                        
                        Section(header: Text("Identificación y Nombres").foregroundColor(AppTheme.primaryColor)) {
                            HStack {
                                Text("DNI")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                if viewModel.isEditMode {
                                    Text(viewModel.dni)
                                        .foregroundColor(.secondary)
                                        .fontWeight(.semibold)
                                } else {
                                    TextField("8 dígitos", text: $viewModel.dni)
                                        .keyboardType(.numberPad)
                                        .multilineTextAlignment(.trailing)
                                }
                            }
                            
                            HStack {
                                Text("Nombres")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("Nombres completos", text: $viewModel.nombres)
                                    .multilineTextAlignment(.trailing)
                            }
                            
                            HStack {
                                Text("Apellidos")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("Apellidos completos", text: $viewModel.apellidos)
                                    .multilineTextAlignment(.trailing)
                            }
                        }
                        
                        Section(header: Text("Contacto y Ubicación").foregroundColor(AppTheme.primaryColor)) {
                            HStack {
                                Text("Teléfono")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("Ej. 987654321", text: $viewModel.telefono)
                                    .keyboardType(.phonePad)
                                    .multilineTextAlignment(.trailing)
                            }
                            
                            HStack {
                                Text("Correo Electrónico")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("ejemplo@correo.com", text: $viewModel.correo)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                                    .multilineTextAlignment(.trailing)
                            }
                            
                            HStack {
                                Text("Dirección")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("Dirección de domicilio", text: $viewModel.direccion)
                                    .multilineTextAlignment(.trailing)
                            }
                            
                            Toggle("Estado (Activo)", isOn: $viewModel.estado)
                                .tint(AppTheme.secondaryColor)
                                .foregroundColor(AppTheme.textColor)
                        }
                        
                        if let error = viewModel.errorMessage {
                            Section {
                                Text(error)
                                    .foregroundColor(AppTheme.errorColor)
                                    .font(.footnote)
                                    .fontWeight(.medium)
                            }
                        }
                    }
                    .background(Color.clear)
                    .scrollContentBackground(.hidden)
                    
                    // Botón para Guardar Cliente
                    Button(action: {
                        if viewModel.save() {
                            onSaveSuccess()
                        }
                    }) {
                        Text(viewModel.isEditMode ? "Guardar Cambios" : "Registrar Cliente")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor], startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 15)
                            .shadow(color: AppTheme.primaryColor.opacity(0.3), radius: 5, x: 0, y: 3)
                    }
                }
            }
            .navigationTitle(viewModel.isEditMode ? "Editar Cliente" : "Nuevo Cliente")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
