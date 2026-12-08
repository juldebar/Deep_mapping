FROM rocker/geospatial:4.3.2

ENV DEBIAN_FRONTEND=noninteractive

# Dépendances système : git, exiftool, python3, client PostgreSQL
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    libimage-exiftool-perl \
    python3 \
    python3-pip \
    python3-venv \
    libpq-dev \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Clonage direct depuis GitHub
ARG BRANCH=master
RUN git clone --branch ${BRANCH} --depth 1 https://github.com /app

# Installation de renv, dotenv et restauration des paquets R
RUN R -e "install.packages(c('renv', 'dotenv'), repos = c(CRAN = 'https://r-project.org'))" && \
    R -e "renv::restore(prompt = FALSE)"

# Environnement Python
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip install --no-cache-dir pandas numpy pillow jupyter psycopg2-binary python-dotenv

EXPOSE 3838 8787
