FROM python:3.14.4-slim

RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

RUN useradd --system --uid 10001 --no-create-home --shell /usr/sbin/nologin app

# Pin pip exactly: it vendors certifi, so an unpinned or cached pip can
# ship an outdated CA bundle. Install from the lock file so the image gets
# the same versions that the SCA scan checks.
COPY requirements.lock .
RUN python -m pip install --no-cache-dir --upgrade "pip==26.2.2" \
    && python -m pip install --no-cache-dir -r requirements.lock

COPY app/ ./app/

USER app

EXPOSE 8000

# Single worker: products are stored in process memory.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
