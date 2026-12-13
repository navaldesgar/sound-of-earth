import json
from datetime import datetime, timezone
from pathlib import Path

from google.cloud import bigquery

PROJECT = "sound-of-earth"
OUTPUT = Path("web/public/score.json")

QUERY = f"""
select
  earthquake_id as id,
  place,
  country_code,
  country_name,
  magnitude,
  depth_km,
  latitude,
  longitude,
  format_timestamp('%Y-%m-%dT%H:%M:%SZ', occurred_at) as occurred_at,
  note,
  gain
from `{PROJECT}.sound_of_earth.fct_earthquake_notes`
order by occurred_at
"""


def main():
    client = bigquery.Client(project=PROJECT)
    quakes = [dict(row) for row in client.query(QUERY).result()]

    countries = sorted({(q["country_code"], q["country_name"]) for q in quakes},
                       key=lambda c: c[1])

    score = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "total": len(quakes),
        "countries": [{"code": c, "name": n} for c, n in countries],
        "quakes": quakes,
    }

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(score, ensure_ascii=False, indent=2))
    print(f"🎼 Partitura con {len(quakes)} sismos guardada en {OUTPUT}")


if __name__ == "__main__":
    main()