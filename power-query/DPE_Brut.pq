let
    Existant = Table.AddColumn(fnDpe("dpe03existant"), "Source", each "Existant", type text),
    Neuf = Table.AddColumn(fnDpe("dpe02neuf"), "Source", each "Neuf", type text),
    Combine = Table.Combine({Existant, Neuf})
in
    Combine
