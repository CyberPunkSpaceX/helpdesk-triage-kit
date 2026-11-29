# Helpdesk Triage Kit: a static page served by unprivileged nginx (no state, no database).
FROM nginxinc/nginx-unprivileged:1.27-alpine
ARG REVISION=unknown
LABEL org.opencontainers.image.title="helpdesk-triage-kit" \
      org.opencontainers.image.description="Helpdesk troubleshooting guides + read-only PowerShell diagnostic script generator" \
      org.opencontainers.image.source="https://github.com/CyberPunkSpaceX/helpdesk-triage-kit" \
      org.opencontainers.image.revision="${REVISION}"
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY site/ /usr/share/nginx/html/
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
