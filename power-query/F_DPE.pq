let
    Source = DPE_Nettoye,
    // Les déperditions vivent dans F_Deperdition (une ligne par poste)
    SansDeperditions = Table.RemoveColumns(Source, List.Select(Table.ColumnNames(Source), each Text.StartsWith(_, "deperditions_")))
in
    SansDeperditions
