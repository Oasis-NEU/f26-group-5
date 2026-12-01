import Supabase

enum DiningLocation: String, Codable, PostgrestFilterValue, CaseIterable {
    case stetson_east = "Stetson East"
    case international_village = "International Village"
    case belvidere = "Belvidere"
}
