import SwiftUI

struct ContentView: View {
    @StateObject private var service = BoilerService()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.10, green: 0.12, blue: 0.20),
                        Color(red: 0.05, green: 0.05, blue: 0.10)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                Group {
                    if service.isLoading && service.status == nil {
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Loading boiler data…")
                                .foregroundColor(.white.opacity(0.8))
                        }
                    } else if let status = service.status {
                        ScrollView {
                            VStack(spacing: 20) {
                                
                                // ---------------------------------------------------------
                                // LOGO SECTION
                                // ---------------------------------------------------------
                                Image("farm_logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 140)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .shadow(radius: 8)
                                    .padding(.top, 12)
                                
                                headerSection(status)
                                tempsSection(status)
                                flowAndLevelSection(status)
                                fanSection(status)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 24)
                        }
                    } else if let error = service.errorMessage {
                        VStack(spacing: 16) {
                            Text("Error")
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            
                            Text(error)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                            
                            Button {
                                Task { await service.fetchStatus() }
                            } label: {
                                Text("Retry")
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .background(Color.white)
                                    .foregroundColor(.blue)
                                    .cornerRadius(12)
                            }
                        }
                        .padding()
                    } else {
                        VStack(spacing: 12) {
                            Text("No data yet.")
                                .foregroundColor(.white)
                            Button {
                                Task { await service.fetchStatus() }
                            } label: {
                                Text("Load Data")
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .background(Color.white)
                                    .foregroundColor(.blue)
                                    .cornerRadius(12)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Boiler Monitor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await service.fetchStatus() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.white)
                    }
                }
            }
            .task {
                await service.fetchStatus()
            }
        }
    }
    
    // MARK: - Sections
    
    private func headerSection(_ status: BoilerStatus) -> some View {
        let mainTemp = status.temperatureReservoir ?? status.temperatureOutput ?? status.temperatureInlet
        
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Boiler Status")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(status.waterLevel.uppercased() == "OK" ? "Operating" : "Attention Needed")
                        .font(.subheadline)
                        .foregroundColor(status.waterLevel.uppercased() == "OK" ? .green : .orange)
                }
                
                Spacer()
                
                if let temp = mainTemp {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(Int(round(temp)))°F")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Reservoir")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                } else {
                    Text("N/A")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.06))
            )
        }
    }
    
    private func tempsSection(_ status: BoilerStatus) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Temperatures")
                .font(.headline)
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                tempCard(
                    title: "Output",
                    icon: "arrow.up.circle",
                    value: status.temperatureOutput
                )
                tempCard(
                    title: "Inlet",
                    icon: "arrow.down.circle",
                    value: status.temperatureInlet
                )
                tempCard(
                    title: "Reservoir",
                    icon: "flame",
                    value: status.temperatureReservoir
                )
            }
        }
    }
    
    private func tempCard(title: String, icon: String, value: Double?) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundColor(.orange)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
            
            if let value = value {
                Text("\(Int(round(value)))°F")
                    .font(.headline)
                    .foregroundColor(.white)
            } else {
                Text("N/A")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
    
    private func flowAndLevelSection(_ status: BoilerStatus) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                // Flow card
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundColor(.cyan)
                        Text("Water Flow")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    Text(status.waterFlow)
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.06))
                )
                
                // Level card
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "barometer")
                            .foregroundColor(.yellow)
                        Text("Water Level")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    Text(status.waterLevel.uppercased())
                        .font(.headline)
                        .foregroundColor(status.waterLevel.uppercased() == "OK" ? .green : .red)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.06))
                )
            }
        }
    }
    
    private func fanSection(_ status: BoilerStatus) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Fan")
                .font(.headline)
                .foregroundColor(.white)
            
            HStack {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(status.fanStatus.uppercased() == "ON" ? Color.green : Color.gray)
                            .frame(width: 28, height: 28)
                        
                        Image(systemName: "fanblades.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(status.fanStatus.uppercased() == "ON" ? "Running" : "Off")
                            .font(.subheadline)
                            .foregroundColor(.white)
                        Text("Current fan status")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
            )
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

