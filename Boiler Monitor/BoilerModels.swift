import Foundation

struct BoilerStatus: Codable {
    let temperatureOutput: Double?
    let temperatureInlet: Double?
    let temperatureReservoir: Double?
    let waterLevel: String       // e.g. "OK" / "LOW"
    let waterFlow: String        // e.g. "Flowing" / "Not Flowing"
    let fanStatus: String        // e.g. "ON" / "OFF"
    
    enum CodingKeys: String, CodingKey {
        case temperatureOutput    = "temperature_output"
        case temperatureInlet     = "temperature_inlet"
        case temperatureReservoir = "temperature_reservoir"
        case waterLevel           = "water_level"
        case waterFlow            = "water_flow"
        case fanStatus            = "fan_status"
    }
    
    // Custom init to handle: number, string, or null for temps
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.temperatureOutput = Self.decodeDoubleOrNil(forKey: .temperatureOutput, from: container)
        self.temperatureInlet = Self.decodeDoubleOrNil(forKey: .temperatureInlet, from: container)
        self.temperatureReservoir = Self.decodeDoubleOrNil(forKey: .temperatureReservoir, from: container)
        
        self.waterLevel = (try? container.decode(String.self, forKey: .waterLevel)) ?? "N/A"
        self.waterFlow = (try? container.decode(String.self, forKey: .waterFlow)) ?? "N/A"
        self.fanStatus = (try? container.decode(String.self, forKey: .fanStatus)) ?? "N/A"
    }
    
    private static func decodeDoubleOrNil(
        forKey key: CodingKeys,
        from container: KeyedDecodingContainer<CodingKeys>
    ) -> Double? {
        // Try as Double first
        if let doubleValue = try? container.decodeIfPresent(Double.self, forKey: key) {
            return doubleValue
        }
        // Then try as String that can be converted to Double
        if let stringValue = try? container.decodeIfPresent(String.self, forKey: key),
           let doubleFromString = Double(stringValue) {
            return doubleFromString
        }
        // If null or missing, return nil
        return nil
    }
}

