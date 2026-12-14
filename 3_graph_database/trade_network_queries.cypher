// International trade network 2017 in Neo4j
// Countries are nodes, trade flows are TRADE relationships (exporter -> importer).

// ---------------------------------------------------------------
// Load the data (load commands from the BSAN 726 class slides)
// ---------------------------------------------------------------
LOAD CSV WITH HEADERS FROM
'https://raw.githubusercontent.com/KarAnalytics/InternationalTrade2017/main/country_names_with_info_and_latlong.csv' AS row
WITH row WHERE row.Id IS NOT NULL
MERGE (c:Country {ID: row.Id})
SET c.Country = row.Country, c.Continent = row.Continent,
    c.Population = toInteger(row.Population);

LOAD CSV WITH HEADERS FROM
'https://raw.githubusercontent.com/KarAnalytics/InternationalTrade2017/main/edges_trade_2017_simple.csv' AS row
MATCH (c1:Country {ID: row.Source})
MATCH (c2:Country {ID: row.Target})
CREATE (c1)-[rel:TRADE {YearOfTrade: toInteger(row.Year),
  TotalExportValue: toFloat(row.export_val),
  TotalImportValue: toFloat(row.import_val)}]->(c2);

// ---------------------------------------------------------------
// Check the import
// ---------------------------------------------------------------
MATCH (c:Country)
RETURN count(c);

MATCH (c)-[r:TRADE]->(d)
RETURN count(r) AS No_of_relationships;

// ---------------------------------------------------------------
// Which five European countries exported the most in 2017 (billions)?
// ---------------------------------------------------------------
MATCH (c1:Country)-[r:TRADE]->(:Country)
WHERE c1.Continent = 'Europe'
RETURN c1.Country AS Exporter,
       ROUND(SUM(r.TotalExportValue)/1000000000, 2) AS Exports_bil
ORDER BY Exports_bil DESC
LIMIT 5;

// ---------------------------------------------------------------
// Among countries with more than 100 million people, which export to the most partners?
// ---------------------------------------------------------------
MATCH (c1:Country)-[r:TRADE]->(c2:Country)
WHERE c1.Population > 100000000
RETURN c1.Country AS Country, c1.Population AS Population,
       count(DISTINCT c2) AS Export_partners
ORDER BY Export_partners DESC;

// ---------------------------------------------------------------
// Germany's ten largest export markets, what they export back, and the trade balance
// ---------------------------------------------------------------
MATCH (de:Country {Country: 'Germany'})-[r1:TRADE]->(c:Country)-[r2:TRADE]->(de)
RETURN c.Country AS Partner,
       ROUND(r1.TotalExportValue/1000000000, 2) AS Germany_exports_bil,
       ROUND(r2.TotalExportValue/1000000000, 2) AS Partner_exports_bil,
       ROUND((r1.TotalExportValue - r2.TotalExportValue)/1000000000, 2) AS Balance_bil
ORDER BY Germany_exports_bil DESC
LIMIT 10;

// ---------------------------------------------------------------
// How many African countries import from China, the total, and which countries
// ---------------------------------------------------------------
MATCH (cn:Country {Country: 'China'})-[r:TRADE]->(c:Country)
WHERE c.Continent = 'Africa'
RETURN count(c) AS African_importers,
       ROUND(SUM(r.TotalExportValue)/1000000000, 2) AS China_exports_to_Africa_bil,
       COLLECT(c.Country) AS Countries;

// ---------------------------------------------------------------
// South American countries that import from both Brazil and Argentina
// ---------------------------------------------------------------
MATCH (br:Country {Country: 'Brazil'})-[:TRADE]->(c:Country)<-[:TRADE]-(ar:Country {Country:'Argentina'})
WHERE c.Continent = 'South America'
RETURN c.Country AS Importer
ORDER BY Importer;

// The same question in SQL, if the data were stored in COUNTRY and TRADE tables:
// SELECT DISTINCT imp.Country
// FROM COUNTRY imp
// JOIN TRADE t1   ON t1.Target = imp.ID
// JOIN COUNTRY br ON t1.Source = br.ID AND br.Country = 'Brazil'
// JOIN TRADE t2   ON t2.Target = imp.ID
// JOIN COUNTRY ar ON t2.Source = ar.ID AND ar.Country = 'Argentina'
// WHERE imp.Continent = 'South America'
// ORDER BY imp.Country;

// ---------------------------------------------------------------
// Checking a GenAI query that ran but returned 0
// ---------------------------------------------------------------
// Original GenAI query: returns 0 because the nodes have no property called "name"
MATCH (c1:Country)-[r:TRADE]->(c2:Country)
WHERE c1.name = 'United States'
RETURN count(DISTINCT c2.name);

// List the property keys that actually exist
CALL db.propertyKeys();

// Fixed query
MATCH (c1:Country)-[r:TRADE]->(c2:Country)
WHERE c1.Country = 'United States'
RETURN count(DISTINCT c2.Country);

// Total US exports in billions
MATCH (c1:Country)-[r:TRADE]->(c2:Country)
WHERE c1.Country = 'United States'
RETURN ROUND(SUM(r.TotalExportValue)/1000000000, 2) AS US_exports_bil;
