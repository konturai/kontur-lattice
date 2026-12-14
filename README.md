# Kontur Lattice

Kontur Lattice is an open geospatial layer and statistics system, built from Kontur's geocint. Data is processed in PostgreSQL/PostGIS
with H3 hexagons as the statistics grid and written out as files (GeoPackage, GeoJSON, CSV and similar).

Status: pre-release, private, work in progress.

## Origin

This code is derived from the geocint family of open-source repositories by Kontur
(geocint, geocint-runner, geocint-openstreetmap, geocint-mapaction), taken as one fresh initial commit
from a cleaned tree. The history of the original repositories is not included. Internal hostnames, buckets, deployment
targets and credentials were removed or replaced with variables.

The top-level Makefile includes `runner_make` (from geocint-runner) and `osm_make` (from geocint-openstreetmap). Put
those two files next to the Makefile before running make. Set GEOCINT_WORK_DIRECTORY to a directory holding a
`config.inc.sh` based on `inner_config.inc.sh.sample`.

## Configuration

Bucket names, AWS profiles and API endpoints are make variables or environment variables with placeholder defaults
(see the top of the Makefile): S3_PRIVATE_BUCKET, S3_PUBLIC_BUCKET, S3_EVENTS_BUCKET, AWS_PROFILE_PIPELINE,
AWS_PROFILE_EVENTS, LAYERS_API_URL, PRESCALE_TO_OSM_CSV_URL. Scripts under scripts/ read their endpoints from the
environment (INSIGHTS_API_URL_<STAGE>, AUTH_URL_<STAGE>, EVENT_API_URL_<STAGE>, S3_PUBLIC_BUCKET). No secrets live
in this repository.

## Licences

- Code: MIT, (c) 2019-2025 Kontur Inc. See LICENSE.
- Data: each input keeps its own licence. OpenStreetMap-derived data is (c) OpenStreetMap contributors and falls under
  the ODbL 1.0 with share-alike. See NOTICE for attribution, the ODbL note, other share-alike sources and sources
  excluded from release (GADM).

## Quick check

    GEOCINT_WORK_DIRECTORY=$PWD make -n all     # parses and lists the plan without running it
