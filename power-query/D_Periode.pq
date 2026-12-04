// La 1re réglementation thermique date de 1974 et la RT 2012 s'applique aux permis déposés à partir de 2013
let
    Source = #table(
        type table [periode_construction = text, Periode = text, Tri = Int64.Type, Grande_periode = text, Tri_grande_periode = Int64.Type],
        {
            {"avant 1948", "Avant 1948", 1, "Avant 1975 (sans réglementation thermique)", 1},
            {"1948-1974", "1948-1974", 2, "Avant 1975 (sans réglementation thermique)", 1},
            {"1975-1977", "1975-1977", 3, "1975-2000", 2},
            {"1978-1982", "1978-1982", 4, "1975-2000", 2},
            {"1983-1988", "1983-1988", 5, "1975-2000", 2},
            {"1989-2000", "1989-2000", 6, "1975-2000", 2},
            {"2001-2005", "2001-2005", 7, "2001-2012", 3},
            {"2006-2012", "2006-2012", 8, "2001-2012", 3},
            {"2013-2021", "2013-2021", 9, "Depuis 2013 (RT 2012 et RE 2020)", 4},
            {"après 2021", "Après 2021", 10, "Depuis 2013 (RT 2012 et RE 2020)", 4}
        }
    )
in
    Source
