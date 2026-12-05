// Seuils de consommation du DPE 2021 (kWh/m²/an d'énergie primaire) et calendrier de la loi Climat et résilience (métropole)
// Table de référence importée depuis data/D_Etiquette.csv du dépôt GitHub : URL de base fixe + RelativePath pour l'actualisation dans le service
let
    Source = Csv.Document(
        Web.Contents("https://raw.githubusercontent.com", [RelativePath = "BerlitoPyth/Sujet_Greentech_S3/main/data/D_Etiquette.csv"]),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Entetes = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Types = Table.TransformColumnTypes(Entetes, {
        {"Etiquette", type text}, {"Tri", Int64.Type}, {"Couleur", type text}, {"Conso_max_kWh_m2", Int64.Type},
        {"Passoire", type logical}, {"Interdiction_location", Int64.Type}, {"Statut_location", type text}
    }, "en-US")
in
    Types
