# GreenTech Solutions : performance énergétique des logements

Rapport Power BI réalisé pour **Enedis** (projet SD2, BUT Science des données, Lyon 2) : un état des lieux de la performance énergétique des logements de **Lyon, Grenoble et Lille**, à partir des diagnostics de performance énergétique (DPE) publiés par l'ADEME.

Fil rouge : **les passoires thermiques** (étiquettes F et G), que la loi Climat et résilience interdit progressivement à la location (G depuis 2025, F en 2028, E en 2034).

## Livrables

| Livrable | Emplacement |
|---|---|
| Rapport Power BI | [`Sujet_Greentech_S3.pbix`](Sujet_Greentech_S3.pbix) (et sa version projet [`Sujet_Greentech_S3.pbip`](Sujet_Greentech_S3.pbip)) |
| Rapport publié sur Power BI Online | [Ouvrir le rapport](https://app.powerbi.com/groups/81545a0c-ffc7-4de6-ba72-c4fae9229c2f/reports/018a8cc1-ee93-4412-89a1-e91805401fe6) dans l'espace de travail *Sujet_Greentech_S3* (accès sur invitation, rôle RLS Admin) ; copie partagée depuis Mon espace de travail : [lien](https://app.powerbi.com/groups/me/reports/edf16d3d-3fd8-4b88-86a9-0df49cc9984a) |
| Maquette (Figma) | [Maquette GreenTech DPE](https://www.figma.com/make/Yf7pr6qaROBHnkfzE2Jwnd) |
| Documentation technique | [`docs/Documentation_technique.pdf`](docs/Documentation_technique.pdf) (source Word à côté) |
| Documentation fonctionnelle | [`docs/Documentation_fonctionnelle.pdf`](docs/Documentation_fonctionnelle.pdf) (source Word à côté) |
| Vidéo de présentation (5 min) | [Vidéo YouTube (non répertoriée)](https://www.youtube.com/watch?v=6u0Se2li7pE) |

## Le rapport

| Page | Question à laquelle elle répond |
|---|---|
| **Vue d'ensemble** | Combien de DPE, quelle part de passoires, où sont les logements ? |
| **Passoires thermiques** | Combien de logements sont concernés par chaque échéance, dans quels secteurs, quels types de bâtiments ? |
| **Diagnostic** | D'où vient la chaleur perdue (murs, toiture, fenêtres…), combien coûte une passoire, comment est-elle chauffée ? |
| **Comparaison de villes** | Deux villes au choix, face à face sur les mêmes indicateurs |

Chiffres clés (parc existant) : **7,4 %** de passoires sur les trois villes, de 6,9 % à Lyon à 8,5 % à Lille ; dans une passoire, les **murs et la toiture** représentent près de la moitié des pertes de chaleur.

## Données

- **Sources** : API de l'ADEME, [DPE des logements existants](https://data.ademe.fr/datasets/dpe03existant) et [DPE des logements neufs](https://data.ademe.fr/datasets/dpe02neuf), depuis juillet 2021.
- **Périmètre** : Lyon (9 arrondissements), Grenoble et Lille, soit **392 724 DPE** (données au 02/12/2026).
- **Import** : Power Query interroge directement l'API, page par page (10 000 lignes par appel). L'actualisation complète prend environ 20 minutes.
- **Table de référence** : [`data/D_Etiquette.csv`](data/D_Etiquette.csv) (seuils du DPE, couleurs, échéances de la loi Climat et résilience), importée en CSV depuis ce dépôt GitHub.

## Modèle de données

Schéma en étoile :

- **Faits** : `F_DPE` (un DPE par ligne) et `F_Deperdition` (une ligne par DPE et par poste de perte de chaleur).
- **Dimensions** : `D_Geo` (Région > Département > Ville > Secteur), `D_Etiquette`, `D_Periode`, `D_TypeBatiment`, `Date`.
- **Comparaison de villes** : tables `Ville A` / `Ville B` sans relation et groupe de calcul `Comparaison`.
- **Sécurité (RLS)** : rôles *Admin*, *Responsable Auvergne-Rhône-Alpes* (Lyon, Grenoble) et *Responsable Hauts-de-France* (Lille).

## Structure du dépôt

```
Sujet_Greentech_S3.pbix              rapport Power BI (livrable)
Sujet_Greentech_S3.pbip              projet Power BI (même rapport, au format texte)
Sujet_Greentech_S3.Report/           pages et visuels du rapport (format PBIR)
Sujet_Greentech_S3.SemanticModel/    modèle de données (format TMDL) : la référence
power-query/                         requêtes Power Query, lisibles hors de Power BI
data/D_Etiquette.csv                 table de référence des étiquettes (importée en CSV)
dax/                                 mesures, table Date, groupe de calcul et règles RLS
theme/GreenTech.json                 thème Power BI de la charte graphique
power-query/bonus-enedis/            piste non intégrée : comparaison avec la consommation réelle Enedis
docs/                                documentations technique et fonctionnelle (PDF + Word), schéma et captures
```

## Ouvrir et actualiser le rapport

1. Ouvrir `Sujet_Greentech_S3.pbix` dans **Power BI Desktop** : les données y sont déjà chargées (au 02/12/2026), le rapport s'affiche immédiatement, sans connexion. La version `.pbip` ne contient pas les données et doit être actualisée à l'ouverture.
2. L'actualisation (bouton **Actualiser**, environ 20 minutes) est facultative : elle recharge les DPE depuis l'API de l'ADEME. À la première actualisation, choisir l'authentification **Anonyme** et le niveau de confidentialité **Public** pour `https://data.ademe.fr` et `https://raw.githubusercontent.com`.
3. La carte (Azure Maps) nécessite d'être connecté à un compte Power BI.

## Équipe

- Adrien Berliat
- Elsa Benhamou
- Luca Lallemand
