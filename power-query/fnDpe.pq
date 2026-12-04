// Extrait les DPE de Lyon (9 arrondissements), Grenoble et Lille depuis l'API ADEME.
// dataset : "dpe03existant" ou "dpe02neuf"
(dataset as text) as table =>
let
    Colonnes = {
        "numero_dpe", "numero_dpe_remplace", "date_etablissement_dpe",
        "code_insee_ban", "code_postal_ban", "nom_commune_ban", "code_departement_ban", "code_region_ban",
        "_geopoint", "statut_geocodage",
        "type_batiment", "periode_construction", "annee_construction", "surface_habitable_logement", "zone_climatique",
        "etiquette_dpe", "etiquette_ges", "conso_5_usages_par_m2_ep", "emission_ges_5_usages_par_m2",
        "cout_total_5_usages", "type_energie_principale_chauffage", "qualite_isolation_enveloppe",
        "deperditions_murs", "deperditions_baies_vitrees", "deperditions_planchers_hauts", "deperditions_planchers_bas",
        "deperditions_ponts_thermiques", "deperditions_portes", "deperditions_renouvellement_air"
    },
    Filtre = "code_insee_ban:(59350 OR 38185 OR 69381 OR 69382 OR 69383 OR 69384 OR 69385 OR 69386 OR 69387 OR 69388 OR 69389)",

    // URL de base fixe + RelativePath/Query : sinon Power BI Online refuse l'actualisation (source dynamique)
    Page = (after as nullable text) as record =>
        Json.Document(
            Web.Contents(
                "https://data.ademe.fr",
                [
                    RelativePath = "data-fair/api/v1/datasets/" & dataset & "/lines",
                    Query = [size = "10000", select = Text.Combine(Colonnes, ","), qs = Filtre]
                        & (if after = null then [] else [after = after]),
                    Timeout = #duration(0, 0, 5, 0)
                ]
            )
        ),

    // L'API limite à 10 000 lignes par page : on suit le curseur "after" contenu dans le lien "next"
    Pages = List.Generate(
        () => Page(null),
        each _ <> null and List.Count([results]) > 0,
        each if Record.HasFields(_, "next") then Page(Uri.Parts([next])[Query][after]) else null,
        each [results]
    ),

    // L'API omet les champs vides et ajoute "_score" : on normalise chaque ligne sur la liste de colonnes
    Lignes = List.Transform(List.Combine(Pages), each Record.SelectFields(_, Colonnes, MissingField.UseNull)),
    Table = Table.FromRecords(Lignes, Colonnes),
    Types = Table.TransformColumnTypes(
        Table,
        {
            {"numero_dpe", type text}, {"numero_dpe_remplace", type text}, {"date_etablissement_dpe", type date},
            {"code_insee_ban", type text}, {"code_postal_ban", type text}, {"nom_commune_ban", type text},
            {"code_departement_ban", type text}, {"code_region_ban", type text},
            {"_geopoint", type text}, {"statut_geocodage", type text},
            {"type_batiment", type text}, {"periode_construction", type text}, {"annee_construction", Int64.Type},
            {"surface_habitable_logement", type number}, {"zone_climatique", type text},
            {"etiquette_dpe", type text}, {"etiquette_ges", type text}, {"conso_5_usages_par_m2_ep", type number},
            {"emission_ges_5_usages_par_m2", type number}, {"cout_total_5_usages", type number},
            {"type_energie_principale_chauffage", type text}, {"qualite_isolation_enveloppe", type text},
            {"deperditions_murs", type number}, {"deperditions_baies_vitrees", type number},
            {"deperditions_planchers_hauts", type number}, {"deperditions_planchers_bas", type number},
            {"deperditions_ponts_thermiques", type number}, {"deperditions_portes", type number},
            {"deperditions_renouvellement_air", type number}
        },
        "en-US"
    )
in
    Types
