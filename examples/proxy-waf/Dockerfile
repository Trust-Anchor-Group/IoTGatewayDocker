# syntax=docker/dockerfile:1
FROM iotgateway:local

USER root
COPY --chown=app:app Gateway.config /opt/IoTGateway/Gateway.config
# Seed new data volumes. Existing volumes retain their own configuration.
COPY --chown=app:app ["Gateway.config", "WAF.xml", "/var/lib/IoT Gateway/"]
USER app
