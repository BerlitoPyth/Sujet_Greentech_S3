// Une ligne par DPE et par poste de déperdition (W/K), existant uniquement : le neuf ne renseigne presque jamais le détail
let
    Source = Table.SelectRows(DPE_Nettoye, each [Source] = "Existant"),
    Postes = Table.SelectColumns(Source, {
        "Cle_dpe",
        "deperditions_murs", "deperditions_baies_vitrees", "deperditions_planchers_hauts", "deperditions_planchers_bas",
        "deperditions_ponts_thermiques", "deperditions_portes", "deperditions_renouvellement_air"
    }),
    // Les valeurs brutes mélangent DPE d'immeuble et d'appartement : on raisonne en part des pertes de chaque DPE
    Total = Table.AddColumn(Postes, "Total", each List.Sum(List.Skip(Record.FieldValues(_), 1)), type number),
    // Le dé-pivot ignore les valeurs nulles
    Lignes = Table.UnpivotOtherColumns(Total, {"Cle_dpe", "Total"}, "Poste", "Deperdition_W_K"),
    // Arrondi à 0,1 point : 566 000 valeurs distinctes -> moins de 1 000, dictionnaire VertiPaq divisé par ~20 (analyseur de performances)
    // Deperdition_W_K n'est utilisée par aucun visuel ni mesure : retirée du modèle
    Part = Table.RemoveColumns(
        Table.AddColumn(Lignes, "Part_du_DPE", each if [Total] > 0 then Number.Round([Deperdition_W_K] / [Total], 3) else null, Percentage.Type),
        {"Total", "Deperdition_W_K"}
    ),
    Libelles = Table.TransformColumns(Part,{{"Poste", each Record.Field([
        deperditions_murs = "Murs",
        deperditions_baies_vitrees = "Baies vitrées",
        deperditions_planchers_hauts = "Toiture / plancher haut",
        deperditions_planchers_bas = "Plancher bas",
        deperditions_ponts_thermiques = "Ponts thermiques",
        deperditions_portes = "Portes",
        deperditions_renouvellement_air = "Renouvellement d'air"
    ], _), type text}})
in
    Libelles
