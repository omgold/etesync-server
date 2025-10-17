FROM python:3.13-alpine
COPY --from=ghcr.io/astral-sh/uv:0.13.12 /uv /bin/uv

ARG ETESYNC_VERSION

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_NO_CACHE=1 \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/venv \
    PATH="/venv/bin:$PATH"

# Install the locked dependencies first, so this layer is cached across code changes.
WORKDIR /app
COPY pyproject.toml uv.lock /app/
RUN uv sync --locked --no-dev --no-install-project

COPY . /app

RUN set -ex ;\
    mkdir -p /data-static ;\
    cd /app ;\
    mkdir -p /etc/etebase-server ;\
    ln -s /app/etebase-server.ini.example /etc/etebase-server/etebase-server.ini ;\
    ./manage.py collectstatic --noinput; \
    chmod +x entrypoint.sh; \
    ln -sf /data/etebase-server.ini /etc/etebase-server

ENV ETESYNC_VERSION=${ETESYNC_VERSION}
VOLUME /data
EXPOSE 3735

ENTRYPOINT ["/app/entrypoint.sh"]
