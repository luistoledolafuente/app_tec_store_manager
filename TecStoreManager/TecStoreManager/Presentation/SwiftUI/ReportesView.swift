import SwiftUI

public struct ReportesView: View {
    @ObservedObject var viewModel: ReportesViewModel
    
    public init(viewModel: ReportesViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Tarjeta Financiera Principal (Monto Vendido) con degradado
                    VStack(alignment: .leading, spacing: 10) {
                        Text("MONTO TOTAL VENDIDO")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.75))
                            .tracking(1)
                        
                        Text(String(format: "S/ %.2f", viewModel.montoVendido))
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        HStack {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                            Text("\(viewModel.totalVentas) ventas concretadas")
                                .fontWeight(.semibold)
                        }
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.top, 4)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .cornerRadius(20)
                    .shadow(color: AppTheme.primaryColor.opacity(0.3), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Tarjetas métricas secundarias en HStack
                    HStack(spacing: 16) {
                        // Tarjeta de Ventas
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Circle()
                                    .fill(AppTheme.primaryColor.opacity(0.15))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Image(systemName: "cart.fill")
                                            .foregroundColor(AppTheme.primaryColor)
                                    )
                                Spacer()
                            }
                            
                            Text("Total Ventas")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fontWeight(.semibold)
                            
                            Text("\(viewModel.totalVentas)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.textColor)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        
                        // Tarjeta de Clientes
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Circle()
                                    .fill(AppTheme.secondaryColor.opacity(0.15))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Image(systemName: "person.2.fill")
                                            .foregroundColor(AppTheme.secondaryColor)
                                    )
                                Spacer()
                            }
                            
                            Text("Clientes")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fontWeight(.semibold)
                            
                            Text("\(viewModel.cantidadClientes)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.textColor)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                    }
                    .padding(.horizontal)
                    
                    // Alerta de Stock Crítico o Producto con Menor Stock
                    if let prod = viewModel.productoMenorStock {
                        let isCritical = prod.stock <= 3
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: isCritical ? "exclamationmark.triangle.fill" : "info.circle.fill")
                                    .foregroundColor(isCritical ? AppTheme.errorColor : AppTheme.accentColor)
                                    .font(.headline)
                                
                                Text(isCritical ? "Alerta de Stock Crítico" : "Producto con Menor Stock")
                                    .font(.headline)
                                    .foregroundColor(AppTheme.textColor)
                            }
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(prod.nombre ?? "Desconocido")
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundColor(AppTheme.textColor)
                                    Text("Código: \(prod.codigo ?? "") | Categoría: \(prod.categoria ?? "")")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("\(prod.stock) unidades")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(isCritical ? AppTheme.errorColor.opacity(0.12) : AppTheme.accentColor.opacity(0.12))
                                    .foregroundColor(isCritical ? AppTheme.errorColor : AppTheme.accentColor)
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        .padding(.horizontal)
                    }
                    
                    // Gráfico de Barras de Categorías
                    if !viewModel.categoryDistribution.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Productos por Categoría")
                                .font(.headline)
                                .foregroundColor(AppTheme.primaryColor)
                            
                            let maxVal = viewModel.categoryDistribution.first?.count ?? 1
                            
                            VStack(spacing: 14) {
                                ForEach(viewModel.categoryDistribution, id: \.category) { item in
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Text(item.category)
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .foregroundColor(AppTheme.textColor)
                                            Spacer()
                                            Text("\(item.count) prod.")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        GeometryReader { geo in
                                            let pct = CGFloat(item.count) / CGFloat(maxVal)
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(
                                                    LinearGradient(colors: [AppTheme.secondaryColor.opacity(0.6), AppTheme.secondaryColor], startPoint: .leading, endPoint: .trailing)
                                                )
                                                .frame(width: max(geo.size.width * pct, 6), height: 8)
                                        }
                                        .frame(height: 8)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 30)
            }
            .navigationTitle("Reportes de Gestión")
            .navigationBarTitleDisplayMode(.inline)
            .background(AppTheme.backgroundColor)
            .onAppear {
                viewModel.loadReport()
            }
        }
    }
}
