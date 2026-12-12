############################################################
# Dockerfile to build Django Application Containers
# Based on Python 3.13
############################################################

FROM python:3.13-slim-bookworm AS dependencies

COPY requirements-prod.txt requirements.txt /code/

RUN pip3 install pip==24.3.1 -r /code/requirements-prod.txt

############################################################
# Dockerfile to run Django Application Containers
# Based on Python 3.13
############################################################

FROM python:3.13-slim-bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install --no-install-recommends -y nginx libnginx-mod-http-headers-more-filter && \
    apt-get upgrade -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY --from=dependencies /usr/local/lib/python3.13/site-packages /usr/local/lib/python3.13/site-packages
COPY --from=dependencies /usr/local/bin /usr/local/bin
COPY ./conf /code/conf
COPY ./mysite /code/mysite
COPY supervisord.conf /code/supervisord.conf

# ALLOWED_HOSTS
RUN sed -i 's/ALLOWED_HOSTS = \[\]/ALLOWED_HOSTS = \["*"\]/' /code/mysite/mysite/settings.py

# Run as an unprivileged user
RUN useradd --system --uid 10001 --home-dir /code --shell /usr/sbin/nologin app && \
    chown -R app:app /code

WORKDIR /code

USER 10001

CMD ["supervisord", "-c", "/code/supervisord.conf"]
