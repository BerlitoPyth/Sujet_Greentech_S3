// Clé de rapprochement DPE <-> Enedis : "69|12 RUE DE LA REPUBLIQUE"
// Les deux sources écrivent les adresses différemment ("Rue d'Isly" / "RUE D ISLY") : on retire accents et ponctuation
(departement as text, adresse as nullable text) as nullable text =>
let
    Accents = {
        {"À","A"},{"Â","A"},{"Ä","A"},{"Ç","C"},{"É","E"},{"È","E"},{"Ê","E"},{"Ë","E"},
        {"Î","I"},{"Ï","I"},{"Ô","O"},{"Ö","O"},{"Ù","U"},{"Û","U"},{"Ü","U"},{"Ÿ","Y"},{"Œ","OE"},{"Æ","AE"}
    },
    Majuscules = Text.Upper(adresse ?? ""),
    SansAccents = List.Accumulate(Accents, Majuscules, (t, p) => Text.Replace(t, p{0}, p{1})),
    Ponctuation = Text.Combine(List.Transform(Text.ToList(SansAccents), each if Text.Contains("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", _) then _ else " ")),
    Espaces = Text.Combine(List.Select(Text.Split(Ponctuation, " "), each _ <> ""), " ")
in
    if Espaces = "" then null else departement & "|" & Espaces
