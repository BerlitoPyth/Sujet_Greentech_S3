// Bonus Enedis : morceaux à remettre dans les requêtes principales le jour où on l'active.

// 1. fnDpe : ajouter à la liste Colonnes
//    "numero_voie_ban", "nom_rue_ban",
//    "type_energie_n1", "conso_5_usages_ef_energie_n1", "type_energie_n2", "conso_5_usages_ef_energie_n2",
//    "type_energie_n3", "conso_5_usages_ef_energie_n3",
//    et leurs types : texte pour numero_voie_ban, nom_rue_ban, type_energie_n*, nombre pour conso_5_usages_ef_energie_n*

// 2. DPE_Nettoye : insérer avant l'étape Colonnes, puis faire partir Colonnes de Comparable
//    et y ajouter "Conso_elec_DPE_kWh", "Conso_reelle_kWh", "Logements_adresse", "Comparable_Enedis"
    ConsoElec = Table.AddColumn(Energie, "Conso_elec_DPE_kWh", (r) => List.Sum(List.Transform({"1", "2", "3"}, (i) =>
        if Text.StartsWith(Record.Field(r, "type_energie_n" & i) ?? "", "Électricité")
        then Record.Field(r, "conso_5_usages_ef_energie_n" & i) else null)), type number),
    CleAdresse = Table.AddColumn(ConsoElec, "Cle_adresse", each
        fnCleAdresse(Text.Start([code_postal_ban], 2), Text.Combine(List.RemoveNulls({[numero_voie_ban], [nom_rue_ban]}), " ")), type text),
    Enedis = Table.ExpandTableColumn(
        Table.NestedJoin(CleAdresse, {"Cle_adresse"}, Enedis_Adresse, {"Cle_adresse"}, "Enedis", JoinKind.LeftOuter),
        "Enedis", {"Conso_reelle_kWh", "Logements_adresse"}),
    Comparable = Table.AddColumn(Enedis, "Comparable_Enedis", each
        [Conso_reelle_kWh] <> null and [Conso_elec_DPE_kWh] <> null and [type_batiment] = "appartement", type logical),

// 3. Mesures DAX
//    Nb DPE comparés à Enedis = CALCULATE ( [Nb DPE], F_DPE[Comparable_Enedis] = TRUE () )
//    Conso électrique réelle (kWh/logement/an) = CALCULATE ( AVERAGE ( F_DPE[Conso_reelle_kWh] ), F_DPE[Comparable_Enedis] = TRUE () )
//    Conso électrique estimée DPE (kWh/logement/an) = CALCULATE ( AVERAGE ( F_DPE[Conso_elec_DPE_kWh] ), F_DPE[Comparable_Enedis] = TRUE () )
//    Écart réel vs DPE = DIVIDE ( [Conso électrique réelle (kWh/logement/an)] - [Conso électrique estimée DPE (kWh/logement/an)], [Conso électrique estimée DPE (kWh/logement/an)] )
