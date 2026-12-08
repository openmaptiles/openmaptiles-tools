# To create a clean image, first copy all data and scripts from import-data
# image into builder, and use import it during the docker build phase.
# Next, create an identical postgis-based image and copy resulting PGDATA dir.

# OMT_TOOLS_VERSION will be injected by the dockerhub auto-build environment
ARG OMT_TOOLS_VERSION=latest
FROM openmaptiles/import-data:${OMT_TOOLS_VERSION} AS data

ARG OMT_TOOLS_VERSION
RUN echo "**********************************************************" \
 && echo "** Preparing database using openmaptiles/postgis:${OMT_TOOLS_VERSION}..." \
 && echo "**********************************************************"


FROM openmaptiles/postgis:${OMT_TOOLS_VERSION} AS builder

# Override PGDATA to change the default location of the Postgres data directory
# to another place that has not been created as a volume
# See also a relevant discussion about data pre-packaging in
# https://github.com/docker-library/postgres/issues/661#issuecomment-573192715

# Since PG18 the whole /var/lib/postgresql is a volume (PGDATA=/var/lib/postgresql/18/docker),
# so build the database in /pgdata, which is not a volume.
ENV DATA_DIR=/import \
    PGDATA=/pgdata \
    POSTGRES_DB=openmaptiles \
    POSTGRES_USER=openmaptiles \
    POSTGRES_PASSWORD=openmaptiles

USER root

# gdal-bin provides ogr2ogr used by import_data.sh
RUN DEBIAN_FRONTEND=noninteractive apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        gdal-bin \
 && mkdir -p "${PGDATA}" \
 && chown postgres:postgres "${PGDATA}" \
 && chmod 700 "${PGDATA}"

# switch to postgres user for ownership and execution
USER postgres

COPY --from=data $DATA_DIR $DATA_DIR/

# Postgis adds 10_... script, and OMT postgis adds 20_... script, so run after both are done
COPY --from=data /usr/src/app/import_data.sh /docker-entrypoint-initdb.d/30_omt_preload.sh

COPY preload-database.sh /usr/local/bin/

# initialize and build the data dir in /pgdata (not a volume, so it is kept in the layer)
RUN preload-database.sh

# Final image - contains just the resulting PGDATA, without the copy of import-data
ARG OMT_TOOLS_VERSION
FROM openmaptiles/postgis:${OMT_TOOLS_VERSION}

LABEL maintainer="Yuri Astrakhan <YuriAstrakhan@gmail.com>"

ENV POSTGRES_DB=openmaptiles \
    POSTGRES_USER=openmaptiles \
    POSTGRES_PASSWORD=openmaptiles

# switch to postgres user for ownership and execution
USER postgres

# PGDATA (/var/lib/postgresql/18/docker) is inside the /var/lib/postgresql volume,
# COPY (unlike RUN) populates it, and the volume is initialized from the image content.
COPY --from=builder --chown=postgres:postgres /pgdata/ "${PGDATA}/"
