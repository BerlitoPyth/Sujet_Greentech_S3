let
    Source = #table(
        type table [type_batiment = text, #"Type de bâtiment" = text, Tri = Int64.Type],
        {
            {"appartement", "Appartement", 1},
            {"maison", "Maison", 2},
            // DPE réalisé pour tout un immeuble : surface et coût portent sur le bâtiment entier
            {"immeuble", "Immeuble (DPE collectif)", 3}
        }
    )
in
    Source
