// Seuils de consommation du DPE 2021 (kWh/m²/an d'énergie primaire) et calendrier de la loi Climat et résilience (métropole)
let
    Source = #table(
        type table [
            Etiquette = text, Tri = Int64.Type, Couleur = text, Conso_max_kWh_m2 = nullable Int64.Type,
            Passoire = logical, Interdiction_location = nullable Int64.Type, Statut_location = text
        ],
        {
            {"A", 1, "#009C6D", 70, false, null, "Louable"},
            {"B", 2, "#52B153", 110, false, null, "Louable"},
            {"C", 3, "#78BD76", 180, false, null, "Louable"},
            {"D", 4, "#F4E70F", 250, false, null, "Louable"},
            {"E", 5, "#F0B50F", 330, false, 2034, "Interdit à la location en 2034"},
            {"F", 6, "#EB8235", 420, true, 2028, "Interdit à la location en 2028"},
            {"G", 7, "#D7221F", null, true, 2025, "Interdit à la location depuis 2025"}
        }
    )
in
    Source
