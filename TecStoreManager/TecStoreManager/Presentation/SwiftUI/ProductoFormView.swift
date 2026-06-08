import SwiftUI

public struct ProductoFormView: View {
    @ObservedObject var viewModel: ProductoFormViewModel
    var onSaveSuccess: () -> Void
    
    public init(viewModel: ProductoFormViewModel, onSaveSuccess: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onSaveSuccess = onSaveSuccess
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundColor.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Form {
                        Section(header: Text("Imagen del Producto").foregroundColor(AppTheme.primaryColor)) {
                            VStack {
                                Button(action: {
                                    viewModel.showingImagePicker = true
                                }) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(uiColor: .systemGroupedBackground))
                                            .frame(height: 160)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(AppTheme.secondaryColor.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                                            )
                                        
                                        if let uiImage = viewModel.selectedUIImage {
                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(height: 160)
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                        } else {
                                            VStack(spacing: 8) {
                                                Image(systemName: "photo.badge.plus")
                                                    .font(.system(size: 32))
                                                    .foregroundColor(AppTheme.secondaryColor)
                                                Text("Subir Imagen desde Galería")
                                                    .font(.subheadline)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .sheet(isPresented: $viewModel.showingImagePicker) {
                                ImagePicker(selectedImage: $viewModel.selectedUIImage)
                            }
                        }
                        
                        Section(header: Text("Información del Producto").foregroundColor(AppTheme.primaryColor)) {
                            HStack {
                                Text("Código")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                if viewModel.isEditMode {
                                    Text(viewModel.codigo)
                                        .foregroundColor(.secondary)
                                        .fontWeight(.semibold)
                                } else {
                                    TextField("Ej. P001", text: $viewModel.codigo)
                                        .multilineTextAlignment(.trailing)
                                        .autocapitalization(.allCharacters)
                                        .disableAutocorrection(true)
                                }
                            }
                            
                            HStack {
                                Text("Nombre")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("Nombre del producto", text: $viewModel.nombre)
                                    .multilineTextAlignment(.trailing)
                            }
                            
                            Picker("Categoría", selection: $viewModel.categoria) {
                                ForEach(viewModel.categorias, id: \.self) { cat in
                                    Text(cat).tag(cat)
                                }
                            }
                            .foregroundColor(AppTheme.textColor)
                        }
                        
                        Section(header: Text("Precio e Inventario").foregroundColor(AppTheme.primaryColor)) {
                            HStack {
                                Text("Precio (S/)")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("0.00", text: $viewModel.precio)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                            }
                            
                            HStack {
                                Text("Stock Inicial")
                                    .font(.body)
                                    .foregroundColor(AppTheme.textColor)
                                Spacer()
                                TextField("0", text: $viewModel.stock)
                                    .keyboardType(.numberPad)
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
                    
                    // Botón para Guardar con estilo Premium
                    Button(action: {
                        if viewModel.save() {
                            onSaveSuccess()
                        }
                    }) {
                        Text(viewModel.isEditMode ? "Guardar Cambios" : "Registrar Producto")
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
            .navigationTitle(viewModel.isEditMode ? "Editar Producto" : "Nuevo Producto")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
