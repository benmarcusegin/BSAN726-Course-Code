# Spark analysis of Kansas City 311 call center data (run in Google Colab)
# Data: Kansas City Open Data, 311 Call Center Reported Issues (not included in this repository)

# --- Setup ---
# !pip install pyspark
from pyspark.sql import SparkSession
spark = SparkSession.builder.appName("BSAN726").getOrCreate()

FILE = "311_Call_Center_Reported_Issues_2025.csv"

# --- Load and explore ---
Fortune500_2 = spark.read.csv(FILE, header=True, encoding="ISO-8859-1")

print("Rows:", Fortune500_2.count(), "| Columns:", len(Fortune500_2.columns))
print(Fortune500_2.columns)
Fortune500_2.printSchema()

Fortune500_2.describe().show()

Fortune500_2.select("Reported Issue #", "Current Status", "Days Open",
                    "Report Source", "Issue Type", "Council District").show(5)

Fortune500_2.createOrReplaceTempView("FortuneCompanies")

# --- Open pothole reports ---
results = spark.sql("""
SELECT `Reported Issue #`, `Current Status`, `Days Open`, `Incident Address`
FROM FortuneCompanies
WHERE `Issue Type` = 'A Pothole'
AND LOWER(`Current Status`) NOT IN ('resolved', 'canceled')
""")
results.show(truncate=False)
print("Rows returned:", results.count())

# --- Which types of resolved issues take the longest to close, on average? ---
spark.sql("""
SELECT `Issue Type`,
       COUNT(*) AS Resolved_Issues,
       ROUND(AVG(TRY_CAST(`Days Open` AS INT)), 1) AS Avg_Days_Open
FROM FortuneCompanies
WHERE LOWER(`Current Status`) = 'resolved'
GROUP BY `Issue Type`
HAVING COUNT(*) >= 500
ORDER BY Avg_Days_Open DESC
LIMIT 10
""").show(truncate=False)

# --- Schema inference: header=True alone reads every column as text ---
FILE = "FortuneGlobal500_2024.csv"

# Before: RevenueMil is a string, so ORDER BY sorts alphabetically
Fortune500_2 = spark.read.csv(FILE, header=True, encoding="ISO-8859-1")
Fortune500_2.printSchema()
Fortune500_2.createOrReplaceTempView("FortuneCompanies")
spark.sql("SELECT Company, RevenueMil FROM FortuneCompanies ORDER BY RevenueMil DESC").show(5)

# After: inferSchema=True makes RevenueMil an integer, so ORDER BY sorts numerically
Fortune500_2 = spark.read.csv(FILE, header=True, inferSchema=True, encoding="ISO-8859-1")
Fortune500_2.select("RevenueMil").printSchema()
Fortune500_2.createOrReplaceTempView("FortuneCompanies")
spark.sql("SELECT Company, RevenueMil FROM FortuneCompanies ORDER BY RevenueMil DESC").show(5)
