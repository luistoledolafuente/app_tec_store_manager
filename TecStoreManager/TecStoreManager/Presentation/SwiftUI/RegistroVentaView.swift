import SwiftUI

public struct RegistroVentaView: View {
    @ObservedObject var viewModel: RegistroVentaViewModel
    var onSaveSuccess: () -> Void
    
    public init(viewModel: RegistroVentaViewModel, onSaveSuccess: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onSaveSuccess = onSaveSuccess
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundColor.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    if viewModel.clientes.isEmpty || viewModel.productos.isEmpty {
                        VStack(spacing: 15) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 55))
                                .foregroundColor(AppTheme.accentColor)
                            
                            Text("Faltan Datos")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.textColor)
                            
                            Text("Debe registrar al menos un Cliente Activo y un Producto con Stock mayor a 0 antes de realizar una venta.")
                                .font(.body)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 30)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        Form {
                            Section(header: Text("Información General").foregroundColor(AppTheme.primaryColor)) {
                                Picker("Cliente", selection: $viewModel.selectedCliente) {
                                    ForEach(viewModel.clientes, id: \.self) { (cli: Cliente) in
                                        Text("\(cli.apellidos ?? ""), \(cli.nombres ?? "")").tag(Optional(cli))
                                    }
                                }
                                .foregroundColor(AppTheme.textColor)
                                
                                Picker("Producto", selection: $viewModel.selectedProducto) {
                                    ForEach(viewModel.productos, id: \.self) { (prod: Producto) in
                                        Text("\(prod.nombre ?? "") (Stock: \(prod.stock))").tag(Optional(prod))
                                    }
                                }
                                .foregroundColor(AppTheme.textColor)
                                
                                DatePicker("Fecha de Venta", selection: $viewModel.fecha, displayedComponents: .date)
                                    .accentColor(AppTheme.primaryColor)
                                    .foregroundColor(AppTheme.textColor)
                            }
                            
                            Section(header: Text("Cantidad a Vender").foregroundColor(AppTheme.primaryColor)) {
                                HStack {
                                    Text("Unidades")
                                        .foregroundColor(AppTheme.textColor)
                                    Spacer()
                                    TextField("Cantidad", text: $viewModel.cantidad)
                                        .keyboardType(.numberPad)
                                        .multilineTextAlignment(.trailing)
                                }
                            }
                            
                            Section(header: Text("Desglose Financiero").foregroundColor(AppTheme.primaryColor)) {
                                HStack {
                                    Text("Subtotal")
                                    Spacer()
                                    Text(String(format: "S/ %.2f", viewModel.subtotal))
                                        .fontWeight(.semibold)
                                        .foregroundColor(AppTheme.textColor)
                                }
                                
                                HStack {
                                    Text("IGV (18%)")
                                    Spacer()
                                    Text(String(format: "S/ %.2f", viewModel.igv))
                                        .foregroundColor(.secondary)
                                }
                                
                                HStack {
                                    Text("Total")
                                        .font(.headline)
                                        .foregroundColor(AppTheme.textColor)
                                    Spacer()
                                    Text(String(format: "S/ %.2f", viewModel.total))
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(AppTheme.accentColor)
                                }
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
                        
                        // Botón de Registro de Venta
                        Button(action: {
                            if viewModel.save() {
                                onSaveSuccess()
                            }
                        }) {
                            Text("Registrar Venta")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(12)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 15)
                                .shadow(color: AppTheme.accentColor.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                    }
                }
            }
            .navigationTitle("Registrar Venta")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.loadData()
            }
        }
    }
}
