ARG PYTHON_VERSION=3.14

FROM python:${PYTHON_VERSION}-slim AS base

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

ARG UID=10001
ARG APP_USER=python
ARG PACKAGE_VERSION=''
RUN adduser \
    --disabled-password \
    --gecos "" \
    --home "/nonexistent" \
    --shell "/sbin/nologin" \
    --no-create-home \
    --uid "${UID}" \
    ${APP_USER}


#RUN --mount=type=cache,target=/root/.cache/pip \
#    python -m pip install clickhouse-table-exporter==${PACKAGE_VERSION}

FROM base AS build
COPY . .
RUN python -m pip install --upgrade pip && python -m pip install .

FROM base AS final
COPY --from=build /usr/local/lib/python3.14/site-packages/ /usr/local/lib/python3.14/site-packages/

USER ${APP_USER}

EXPOSE 9001

CMD ["/usr/local/bin/python3","/usr/local/lib/python3.14/site-packages/exporter.py"]
