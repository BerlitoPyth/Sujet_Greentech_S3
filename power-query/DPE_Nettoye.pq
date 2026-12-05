// Requête intermédiaire (ne pas charger dans le modèle) : sert de base à F_DPE et F_Deperdition
let
    Source = Table.Buffer(DPE_Brut),

    // L'ADEME retire déjà la plupart des DPE remplacés ; on retire ceux qui resteraient pour ne compter chaque logement qu'une fois
    Remplaces = Table.Distinct(
        Table.SelectColumns(Table.SelectRows(Source, each [numero_dpe_remplace] <> null), {"numero_dpe_remplace"})
    ),
    SansRemplaces = Table.RemoveColumns(
        Table.NestedJoin(Source, {"numero_dpe"}, Remplaces, {"numero_dpe_remplace"}, "Remplacant", JoinKind.LeftAnti),
        {"Remplacant"}
    ),
    SansDoublons = Table.Distinct(SansRemplaces, {"numero_dpe"}),

    // _geopoint = "latitude,longitude"
    Coordonnees = Table.SplitColumn(SansDoublons, "_geopoint", Splitter.SplitTextByDelimiter(","), {"Latitude", "Longitude"}),
    TypesCoord = Table.TransformColumnTypes(Coordonnees, {{"Latitude", type number}, {"Longitude", type number}}, "en-US"),

    // Certaines adresses sont géocodées à des centaines de km (jusqu'en Afrique) : hors du cadre de la ville, on vide les coordonnées
    Cadres = [#"69" = {45.70, 45.81, 4.76, 4.91}, #"59" = {50.58, 50.67, 2.95, 3.13}, #"38" = {45.15, 45.22, 5.67, 5.76}],
    DansCadre = Table.AddColumn(TypesCoord, "Dans_cadre", each
        let c = Record.Field(Cadres, Text.Start([code_postal_ban], 2))
        in [Latitude] >= c{0} and [Latitude] <= c{1} and [Longitude] >= c{2} and [Longitude] <= c{3},
        type logical),
    Latitude = Table.ReplaceValue(DansCadre, each [Latitude], each if [Dans_cadre] then [Latitude] else null, Replacer.ReplaceValue, {"Latitude"}),
    Longitude = Table.ReplaceValue(Latitude, each [Longitude], each if [Dans_cadre] then [Longitude] else null, Replacer.ReplaceValue, {"Longitude"}),
    Geocodage = Table.AddColumn(Longitude, "Adresse_exacte", each Text.StartsWith([statut_geocodage], "adresse géocodée"), type logical),

    // Valeurs aberrantes : moins de 9 m² n'est pas un logement décent ; au-delà de 1 000 kWh/m² ce sont des erreurs de saisie
    Surface = Table.ReplaceValue(Geocodage, each [surface_habitable_logement],
        each if [surface_habitable_logement] <> null and [surface_habitable_logement] < 9 then null else [surface_habitable_logement],
        Replacer.ReplaceValue, {"surface_habitable_logement"}),
    Conso = Table.ReplaceValue(Surface, each [conso_5_usages_par_m2_ep],
        each if [conso_5_usages_par_m2_ep] <> null and [conso_5_usages_par_m2_ep] > 1000 then null else [conso_5_usages_par_m2_ep],
        Replacer.ReplaceValue, {"conso_5_usages_par_m2_ep"}),

    Energie = Table.AddColumn(Conso, "Energie_chauffage", each
        let e = [type_energie_principale_chauffage] in
        if e = null or e = "Non affecté" then "Non renseigné"
        else if Text.StartsWith(e, "Électricité") then "Électricité"
        else if e = "Gaz naturel" then "Gaz"
        else if e = "Réseau de Chauffage urbain" then "Réseau de chaleur"
        else if e = "Fioul domestique" then "Fioul"
        else if Text.StartsWith(e, "Bois") then "Bois"
        else "Autre (GPL, charbon…)",
        type text),

    Colonnes = Table.SelectColumns(Energie, {
        "numero_dpe", "Source", "date_etablissement_dpe", "code_postal_ban",
        "Latitude", "Longitude", "Adresse_exacte",
        "type_batiment", "periode_construction", "annee_construction", "surface_habitable_logement",
        "etiquette_dpe", "etiquette_ges", "conso_5_usages_par_m2_ep", "emission_ges_5_usages_par_m2", "cout_total_5_usages",
        "Energie_chauffage", "qualite_isolation_enveloppe",
        "deperditions_murs", "deperditions_baies_vitrees", "deperditions_planchers_hauts", "deperditions_planchers_bas",
        "deperditions_ponts_thermiques", "deperditions_portes", "deperditions_renouvellement_air"
    }),
    // Table.ReplaceValue fait perdre le type des colonnes remplacées : Power BI les chargerait en texte
    Types = Table.TransformColumnTypes(Colonnes, {
        {"Latitude", type number}, {"Longitude", type number},
        {"surface_habitable_logement", type number}, {"conso_5_usages_par_m2_ep", type number}
    }),
    // Clé entière tirée de numero_dpe (AADD + E/N + 7 chiffres + 1 caractère) : la relation F_Deperdition -> F_DPE
    // parcourt 2,6 M de lignes, 5 fois plus vite sur un entier que sur un texte de 13 caractères (analyseur de performances)
    Cle = Table.AddColumn(Types, "Cle_dpe", each
        let n = [numero_dpe] in
        ((Number.From(Text.Start(n, 4)) * 2 + (if Text.At(n, 4) = "N" then 1 else 0)) * 10000000
            + Number.From(Text.Middle(n, 5, 7))) * 128 + Character.ToNumber(Text.End(n, 1)),
        Int64.Type)
in
    Cle
