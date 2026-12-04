// Requête intermédiaire (ne pas charger) : consommation électrique réelle 2025 par adresse, Lyon et Lille.
// Grenoble est absente : son réseau n'est pas géré par Enedis. Seules les adresses d'au moins 10 logements sont publiées.
let
    Colonnes = {"code_commune", "adresse", "nombre_de_logements", "consommation_annuelle_totale_de_ladresse_mwh"},

    Page = (after as nullable text) as record =>
        Json.Document(
            Web.Contents(
                "https://opendata.enedis.fr",
                [
                    RelativePath = "data-fair/api/v1/datasets/msevy38s3ddly25n79bh8v-r/lines",
                    Query = [size = "10000", select = Text.Combine(Colonnes, ","), qs = "code_commune:(69123 OR 59350) AND annee:2025"]
                        & (if after = null then [] else [after = after]),
                    Timeout = #duration(0, 0, 5, 0)
                ]
            )
        ),
    Pages = List.Generate(
        () => Page(null),
        each _ <> null and List.Count([results]) > 0,
        each if Record.HasFields(_, "next") then Page(Uri.Parts([next])[Query][after]) else null,
        each [results]
    ),
    Lignes = List.Transform(List.Combine(Pages), each Record.SelectFields(_, Colonnes, MissingField.UseNull)),
    Table = Table.FromRecords(Lignes, Colonnes),
    Types = Table.TransformColumnTypes(Table, {
        {"code_commune", type text}, {"adresse", type text},
        {"nombre_de_logements", Int64.Type}, {"consommation_annuelle_totale_de_ladresse_mwh", type number}
    }, "en-US"),
    Cle = Table.AddColumn(Types, "Cle_adresse", each fnCleAdresse(Text.Start([code_commune], 2), [adresse]), type text),
    // Quelques adresses se confondent une fois normalisées : on les regroupe en recalculant la moyenne par logement
    ParAdresse = Table.Group(Cle, {"Cle_adresse"}, {
        {"Logements_adresse", each List.Sum([nombre_de_logements]), Int64.Type},
        {"Conso_totale_MWh", each List.Sum([consommation_annuelle_totale_de_ladresse_mwh]), type number}
    }),
    Moyenne = Table.AddColumn(ParAdresse, "Conso_reelle_kWh", each [Conso_totale_MWh] * 1000 / [Logements_adresse], type number)
in
    Table.RemoveColumns(Moyenne, {"Conso_totale_MWh"})
