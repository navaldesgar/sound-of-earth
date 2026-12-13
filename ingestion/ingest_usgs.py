import json
from datetime import datetime, timezone

import requests
from google.cloud import bigquery

PROJECT = "sound-of-earth"
TABLE = f"{PROJECT}.raw.usgs_earthquakes"
URL = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson"


def main():
    data = requests.get(URL, timeout=30).json()
    loaded_at = datetime.now(timezone.utc).isoformat()

    rows = [
        {
            "id": f["id"],
            "payload": f,
            "loaded_at": loaded_at,
        }
        for f in data["features"]
    ]

    client = bigquery.Client(project=PROJECT)
    client.create_dataset("raw", exists_ok=True)

    job_config = bigquery.LoadJobConfig(
        schema=[
            bigquery.SchemaField("id", "STRING"),
            bigquery.SchemaField("payload", "JSON"),
            bigquery.SchemaField("loaded_at", "TIMESTAMP"),
        ],
        write_disposition="WRITE_APPEND",
    )
    client.load_table_from_json(rows, TABLE, job_config=job_config).result()
    print(f"✅ {len(rows)} sismos cargados en {TABLE}")


if __name__ == "__main__":
    main()