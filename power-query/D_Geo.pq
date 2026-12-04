// Table saisie à la main : les noms de commune de l'API sont incohérents ("LYON", "Lyon 2e Arrondissement", "old Lille")
// et 2 454 DPE n'ont ni département ni région. Le code postal, toujours renseigné, sert de clé.
let
    Source = #table(
        type table [
            code_postal_ban = text, Secteur = text, Tri_secteur = Int64.Type, Ville = text, Code_INSEE_ville = text,
            Departement = text, Code_departement = text, Region = text, Code_region = text
        ],
        {
            {"69001", "Lyon 1er", 1, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69002", "Lyon 2e", 2, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69003", "Lyon 3e", 3, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69004", "Lyon 4e", 4, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69005", "Lyon 5e", 5, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69006", "Lyon 6e", 6, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69007", "Lyon 7e", 7, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69008", "Lyon 8e", 8, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"69009", "Lyon 9e", 9, "Lyon", "69123", "Rhône", "69", "Auvergne-Rhône-Alpes", "84"},
            {"38000", "Grenoble 38000", 10, "Grenoble", "38185", "Isère", "38", "Auvergne-Rhône-Alpes", "84"},
            {"38100", "Grenoble 38100", 11, "Grenoble", "38185", "Isère", "38", "Auvergne-Rhône-Alpes", "84"},
            {"59000", "Lille 59000", 12, "Lille", "59350", "Nord", "59", "Hauts-de-France", "32"},
            {"59800", "Lille 59800", 13, "Lille", "59350", "Nord", "59", "Hauts-de-France", "32"},
            {"59777", "Lille Euralille", 14, "Lille", "59350", "Nord", "59", "Hauts-de-France", "32"},
            {"59160", "Lomme", 15, "Lille", "59350", "Nord", "59", "Hauts-de-France", "32"},
            {"59260", "Hellemmes", 16, "Lille", "59350", "Nord", "59", "Hauts-de-France", "32"}
        }
    )
in
    Source
