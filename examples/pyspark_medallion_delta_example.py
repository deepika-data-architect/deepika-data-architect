"""
Synthetic example only — no real employer or client data.

Demonstrates a small medallion (Bronze -> Silver -> Gold) pipeline with
PySpark and Delta Lake, in the style of the architecture described in
../projects/02-databricks-lakehouse.md.

Bronze: raw data as received, plus ingestion metadata.
Silver: cleaned, deduplicated, quality-checked.
Gold:   business-ready aggregate for reporting.

Requires a Spark session with Delta Lake available (e.g. Databricks).
"""

from pyspark.sql import SparkSession
from pyspark.sql import functions as F
from pyspark.sql.window import Window

spark = SparkSession.builder.appName("medallion-example").getOrCreate()

# ---------------------------------------------------------------- Bronze
# Synthetic equipment readings, as they might arrive from a source system.
raw = spark.createDataFrame(
    [
        (1, "PUMP-101", "2026-01-01T08:00:00", 72.5),
        (2, "PUMP-101", "2026-01-01T09:00:00", 74.1),
        (2, "PUMP-101", "2026-01-01T09:00:00", 74.1),  # duplicate
        (3, "VALVE-220", "2026-01-01T08:30:00", None),  # missing reading
        (4, "VALVE-220", "2026-01-01T09:30:00", 41.0),
    ],
    ["reading_id", "equipment_code", "event_time", "temperature_c"],
)

bronze = raw.withColumn("ingested_at", F.current_timestamp())
bronze.write.format("delta").mode("overwrite").saveAsTable("bronze_equipment_readings")

# ---------------------------------------------------------------- Silver
# Clean: parse timestamps, drop duplicates, quarantine invalid rows.
silver_all = (
    spark.table("bronze_equipment_readings")
    .withColumn("event_ts", F.to_timestamp("event_time"))
    .dropDuplicates(["reading_id"])
)

valid = silver_all.filter(
    F.col("equipment_code").isNotNull()
    & F.col("event_ts").isNotNull()
    & F.col("temperature_c").isNotNull()
    & F.col("temperature_c").between(-50, 300)  # plausible range check
)
quarantined = silver_all.exceptAll(valid)  # kept for investigation, not dropped silently

# Keep only the latest reading per equipment per hour.
hourly = Window.partitionBy("equipment_code", F.date_trunc("hour", "event_ts")).orderBy(
    F.col("event_ts").desc()
)
silver = (
    valid.withColumn("rn", F.row_number().over(hourly))
    .filter(F.col("rn") == 1)
    .drop("rn", "event_time")
)

silver.write.format("delta").mode("overwrite").saveAsTable("silver_equipment_readings")
quarantined.write.format("delta").mode("overwrite").saveAsTable("quarantine_equipment_readings")

# ------------------------------------------------------------------ Gold
# Business-ready daily summary per equipment.
gold = (
    spark.table("silver_equipment_readings")
    .withColumn("reading_date", F.to_date("event_ts"))
    .groupBy("reading_date", "equipment_code")
    .agg(
        F.count("*").alias("reading_count"),
        F.round(F.avg("temperature_c"), 2).alias("avg_temperature_c"),
        F.max("temperature_c").alias("max_temperature_c"),
    )
)

gold.write.format("delta").mode("overwrite").saveAsTable("gold_equipment_daily_summary")

gold.orderBy("reading_date", "equipment_code").show()
