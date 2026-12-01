-- =====================================================================
-- Partie 1 : requêtes d'extraction sur bookworld_reference.db
-- Ce sont les requêtes utilisées par pipeline.py (fonction extract).
-- =====================================================================

-- Requête 1 : filtre
-- Tous les pays du référentiel, sauf les lignes incomplètes (sans code ou sans nom) :
-- le code est la clé primaire de la table countries finale, et le nom est
-- indispensable à l'indicateur des ventes par pays.
-- Aucun pays n'est écarté par zone géographique : une future vente aux États-Unis
-- ou au Canada sera bien prise en compte.
SELECT country_code, country_name, currency_code, vat_rate, region, is_active
FROM countries
WHERE country_code IS NOT NULL
  AND country_name IS NOT NULL;

-- Requête 2 : enrichissement
-- Les canaux de vente, pour relier chaque vente (channel_code) à son canal
-- (nom, groupe, coût d'acquisition). Les noms des pays viennent de la requête 1.
SELECT channel_code, channel_name, acquisition_cost_gbp, channel_group, is_active
FROM channels;


-- =====================================================================
-- Partie 2 (bonus) : requêtes d'analyse sur bookworld_final.db
-- Elles vérifient que la base finale créée par la pipeline est exploitable.
-- =====================================================================

-- Ventes passées sur le canal WEB, de la plus grosse à la plus petite (CA en euros)
SELECT order_id, order_date, country_code, quantity, revenue_eur
FROM sales
WHERE channel_code = 'WEB'
ORDER BY revenue_eur DESC;

-- Chaque vente avec le titre du livre, le nom du pays et le nom du canal
SELECT s.order_id,
       s.order_date,
       b.book_name,
       c.country_name,
       ch.channel_name,
       s.quantity,
       s.revenue_eur
FROM sales s
JOIN books b ON s.book_id = b.book_id
JOIN countries c ON s.country_code = c.country_code
JOIN channels ch ON s.channel_code = ch.channel_code;
