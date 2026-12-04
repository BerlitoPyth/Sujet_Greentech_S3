// Une ligne par DPE et par poste de déperdition (W/K), existant uniquement : le neuf ne renseigne presque jamais le détail
let
    Source = Table.SelectRows(DPE_Nettoye, each [Source] = "Existant"),
    Postes = Table.SelectColumns(Source, {
        "numero_dpe",
        "deperditions_murs", "deperditions_baies_vitrees", "deperditions_planchers_hauts", "deperditions_planchers_bas",
        "deperditions_ponts_thermiques", "deperditions_portes", "deperditions_renouvellement_air"
    }),
    // Les valeurs brutes mélangent DPE d'immeuble et d'appartement : on raisonne en part des pertes de chaque DPE
    Total = Table.AddColumn(Postes, "Total", each List.Sum(List.Skip(Record.FieldValues(_), 1)), type number),
    // Le dé-pivot ignore les valeurs nulles
    Lignes = Table.UnpivotOtherColumns(Total, {"numero_dpe", "Total"}, "Poste", "Deperdition_W_K"),
    Part = Table.RemoveColumns(
        Table.AddColumn(Lignes, "Part_du_DPE", each if [Total] > 0 then [Deperdition_W_K] / [Total] else null, Percentage.Type),
        {"Total"}
    ),
    Libelles = Table.TransformColumns(Part,{{"Poste", each Record.Field([
        deperditions_murs = "Murs",
        deperditions_baies_vitrees = "Baies vitrées",
        deperditions_planchers_hauts = "Toiture / plancher haut",
        deperditions_planchers_bas = "Plancher bas",
        deperditions_ponts_thermiques = "Ponts thermiques",
        deperditions_portes = "Portes",
        deperditions_renouvellement_air = "Renouvellement d'air"
    ], _), type text}}),
    Types = Table.TransformColumnTypes(Libelles, {{"Deperdition_W_K", type number}})
in
    Types
