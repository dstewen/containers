# Build and release triggered by CI pipeline
# tool-eval-bench container
ARG VERSION
FROM ghcr.io/astral-sh/uv:0.13.17@sha256:8378047194bd6f361220fb1a9af9cebb3f348ae967f2c7d5997d47fc3dd64fe9 AS uv

FROM python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016 AS build

WORKDIR /build

# setuptools-scm reads this stage's Git metadata. It never reaches the final
# image, but makes every installed package version identify its source commit.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

COPY --from=uv /uv /uvx /bin/

ARG BUILD_VERSION
COPY pyproject.toml uv.lock README.md ./
COPY src ./src

ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ARG EXTRAS=""
RUN extra_args=""; \
    for extra in $(printf '%s' "$EXTRAS" | tr ',' ' '); do \
        case "$extra" in \
            perf|hf|card) extra_args="$extra_args --extra $extra" ;; \
            '') ;; \
            *) echo "unsupported EXTRAS value: $extra" >&2; exit 2 ;; \
        esac; \
    done; \
    if [ -n "$BUILD_VERSION" ]; then \
        export SETUPTOOLS_SCM_PRETEND_VERSION_FOR_TOOL_EVAL_BENCH="$BUILD_VERSION"; \
    elif [ -d .git ]; then \
        export SETUPTOOLS_SCM_PRETEND_VERSION_FOR_TOOL_EVAL_BENCH="0.0.0+g$(git rev-parse --short HEAD)"; \
    fi; \
    uv sync --locked --no-dev --no-editable $extra_args

FROM python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016

WORKDIR /app

# git is needed by tool-eval-bench's `compare` git helper; kept minimal otherwise.
# coreutils provides /bin/sleep for dgoss container test keepalive.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git coreutils \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /opt/venv /opt/venv
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# The image itself runs as this unprivileged identity.
ARG APP_UID=10001
ARG APP_GID=10001
RUN groupadd --gid "$APP_GID" tool-eval \
    && useradd --uid "$APP_UID" --gid "$APP_GID" --home-dir /app --no-create-home \
        --shell /usr/sbin/nologin tool-eval \
    && install -d --owner=tool-eval --group=tool-eval /app/data /app/runs
ENV HOME=/tmp
USER tool-eval
VOLUME ["/app/data", "/app/runs"]

ENTRYPOINT ["tool-eval-bench"]
CMD ["--help"]
# Release pipeline fix applied
# build-and-release-trigger
