# syntax=docker/dockerfile:1
# Build from the parent of the IoTGateway and IoTGatewayDocker directories.
# The published service and utilities must be self-contained linux-x64 builds.
FROM mcr.microsoft.com/dotnet/runtime-deps:8.0

WORKDIR /opt/IoTGateway
EXPOSE 80/tcp 443/tcp

# Deployment settings are supplied at runtime with --env-file or --env.
ENV GATEWAY_SIMPLE_SETUP="false"
LABEL env.GATEWAY_SIMPLE_SETUP="true or 1 for simplified setup, false or 0 for detailed setup."

ENV GATEWAY_DB_PROVIDER="Waher.IoTGateway.Setup.Databases.InternalDatabase"
LABEL env.GATEWAY_DB_PROVIDER="Fully qualified name of the database provider to use."

ENV MONGO_DB_HOST=""
LABEL env.MONGO_DB_HOST="Host name of MongoDB database service."

ENV MONGO_DB_NAME=""
LABEL env.MONGO_DB_NAME="Name of database to connect to."

ENV MONGO_DB_DEFAULT="Default"
LABEL env.MONGO_DB_DEFAULT="Optional name of default collection. If not provided, the default collection name will be Default."

ENV MONGO_DB_USER=""
LABEL env.MONGO_DB_USER="User name to use when connecting to MongoDB database service."

ENV MONGO_DB_PASSWORD=""
LABEL env.MONGO_DB_PASSWORD="Password to authenticate user."

ENV MONGO_DB_PORT="27017"
LABEL env.MONGO_DB_PORT="Optional port number used in connnection. If not provided, the library default port number will be used."

ENV FILES_DB_SALT=""
LABEL env.FILES_DB_SALT="Available on machines that do not have operating system support to secure cryptographic keys, to ensure encryption in each instance is done using a unique key."

ENV GATEWAY_PII_CONSENT="true"
LABEL env.GATEWAY_PII_CONSENT="true or 1 to give consent for processing personal inforamtion, false or 0 otherwise."

ENV GATEWAY_RESTORE="false"
LABEL env.GATEWAY_RESTORE="true or 1 if a restore should be performed, false or 0 if no restore should be performed. (If not, the following variables can be skipped.)"

ENV GATEWAY_RESTORE_BAKFILE=""
LABEL env.GATEWAY_RESTORE_BAKFILE="File name of backup file to restore."

ENV GATEWAY_RESTORE_KEYFILE=""
LABEL env.GATEWAY_RESTORE_KEYFILE="Optional file name of key file corresponding to the backup file, if available."

ENV GATEWAY_RESTORE_OVERWRITE=""
LABEL env.GATEWAY_RESTORE_OVERWRITE="If restore should overwrite existing information."

ENV GATEWAY_RESTORE_COLLECTIONS=""
LABEL env.GATEWAY_RESTORE_COLLECTIONS="Optional comma-separated list of collections to restore. Empty value represents all collections."

ENV GATEWAY_RESTORE_PARTS=""
LABEL env.GATEWAY_RESTORE_PARTS="Optional comma-separated list of parts to restore. Empty value represents all parts. Available parts include Database, Ledger and Files."

ENV GATEWAY_BACKUP="true"
LABEL env.GATEWAY_BACKUP="true or 1 if automatic backups should be performed, false or 0 if no automatic backups should be performed. (If not, the following variables can be skipped.)"

ENV GATEWAY_BACKUP_TIME="05:00"
LABEL env.GATEWAY_BACKUP_TIME="A TimeSpan value representing a time of day, determining when automatic backups are performed."

ENV GATEWAY_BACKUP_DAYS="3"
LABEL env.GATEWAY_BACKUP_DAYS="The number of days daily backups are kept."

ENV GATEWAY_BACKUP_MONTHS="3"
LABEL env.GATEWAY_BACKUP_MONTHS="The number of months monthly backups are kept."

ENV GATEWAY_BACKUP_YEARS="3"
LABEL env.GATEWAY_BACKUP_YEARS="The number of years yearly backups are kept."

ENV GATEWAY_BACKUP_FOLDER="/var/lib/IoT Gateway/Backup"
LABEL env.GATEWAY_BACKUP_FOLDER="Optional variable determining the folder backup files are to be stored, if different from the default backup folder."

ENV GATEWAY_KEY_FOLDER="/var/lib/IoT Gateway/Keys"
LABEL env.GATEWAY_KEY_FOLDER="Optional variable determining the folder key files are to be stored, if different from the default key folder."

ENV GATEWAY_BACKUP_HOSTS=""
LABEL env.GATEWAY_BACKUP_HOSTS="A comma-separated list of secondary backup hosts for redundant storage of backup files."

ENV GATEWAY_KEY_HOSTS=""
LABEL env.GATEWAY_KEY_HOSTS="A comma-separated list of secondary key hosts for redundant storage of key files."

ENV GATEWAY_DOMAIN_USE="false"
LABEL env.GATEWAY_DOMAIN_USE="true or 1 if gateway uses a domain name, false or 0 if not."

ENV GATEWAY_HR_NAME=""
LABEL env.GATEWAY_HR_NAME="Default Human-readable name for gateway."

ENV GATEWAY_HR_NAME_LANG=""
LABEL env.GATEWAY_HR_NAME_LANG="Language code (ISO-639-1) of GATEWAY_HR_NAME."

ENV GATEWAY_HR_DESC=""
LABEL env.GATEWAY_HR_DESC="Default Human-readable description of gateway."

ENV GATEWAY_HR_DESC_LANG=""
LABEL env.GATEWAY_HR_DESC_LANG="Language code (ISO-639-1) of GATEWAY_HR_DESC."

ENV GATEWAY_HR_NAME_LOC="en"
LABEL env.GATEWAY_HR_NAME_LOC="Comma-separated list of Language Codes (ISO-639-1) for available localizations of the human-readable name for the gateway."

ENV GATEWAY_HR_NAME_en=""
LABEL env.GATEWAY_HR_NAME_en="Localized Human-readable name for the gateway, where [lang] is replaced by any of the ISO-639-1 language codes available in GATEWAY_HR_NAME_LOC."

ENV GATEWAY_HR_DESC_LOC="en"
LABEL env.GATEWAY_HR_DESC_LOC="Comma-separated list of Language Codes (ISO-639-1) for available localizations of the human-readable description of the gateway."

ENV GATEWAY_HR_DESC_en=""
LABEL env.GATEWAY_HR_DESC_en="Localized Human-readable description of the gateway, where [lang] is replaced by any of the ISO-639-1 language codes available in GATEWAY_HR_DESC_LOC."

ENV GATEWAY_DOMAIN_NAME=""
LABEL env.GATEWAY_DOMAIN_NAME="Main Domain Name of the gateway."

ENV GATEWAY_DOMAIN_ALT_NAMES=""
LABEL env.GATEWAY_DOMAIN_ALT_NAMES="Comma-separated list of alternative domain names for the gateway, if defined."

ENV GATEWAY_DYNDNS="false"
LABEL env.GATEWAY_DYNDNS="true or 1 if gateway should use a Dynamic DNS-service, false or 0 if IP-address of Gateway is static."

ENV GATEWAY_ENCRYPTION="false"
LABEL env.GATEWAY_ENCRYPTION="true or 1 if gateway should use X.509-based encryption (for example TLS over HTTP, HTTPS), false or 0 if encryption is disabled."

ENV GATEWAY_CA_CUSTOM="false"
LABEL env.GATEWAY_CA_CUSTOM="true or 1 if gateway should use a custom Certificate Authority (must support ACME), false or 0 if Let’s Encrypt should be used to generate certificates for the gateway."

ENV GATEWAY_ACME_EMAIL=""
LABEL env.GATEWAY_ACME_EMAIL="E-mail address for contact person associated with generated certificates."

ENV GATEWAY_ACME_ACCEPT_TOS="true"
LABEL env.GATEWAY_ACME_ACCEPT_TOS="If Certificate Authority Terms of Services are accepted."

ENV GATEWAY_DYNDNS_TEMPLATE=""
LABEL env.GATEWAY_DYNDNS_TEMPLATE="Name of template to use for reporting IP address changes to the Dynamic DNS-service."

ENV GATEWAY_DYNDNS_CHECK=""
LABEL env.GATEWAY_DYNDNS_CHECK="Script to use to check the current public IP address of the gateway."

ENV GATEWAY_DYNDNS_UPDATE=""
LABEL env.GATEWAY_DYNDNS_UPDATE="Script to use to update the current public IP address of the gateway in the Dynamic DNS service."

ENV GATEWAY_DYNDNS_ACCOUNT=""
LABEL env.GATEWAY_DYNDNS_ACCOUNT="Account of the gateway in the Dynamic DNS service."

ENV GATEWAY_DYNDNS_PASSWORD=""
LABEL env.GATEWAY_DYNDNS_PASSWORD="Password of the Dynamic DNS service account."

ENV GATEWAY_DYNDNS_INTERVAL="300"
LABEL env.GATEWAY_DYNDNS_INTERVAL="Interval (in seconds) for checking if the IP address has changed."

ENV GATEWAY_ACME_DIRECTORY=""
LABEL env.GATEWAY_ACME_DIRECTORY="URL to the custom ACME directory to use to generate certificates for the gateway if a custom CA has been selected."

ENV GATEWAY_XMPP_HOST=""
LABEL env.GATEWAY_XMPP_HOST="XMPP broker to connect to."

ENV GATEWAY_XMPP_TRANSPORT="C2S"
LABEL env.GATEWAY_XMPP_TRANSPORT="XMPP transport method (a.k.a. binding). Can be C2S (default if variable not available), BOSH (Bidirectional HTTP) or WS (Web-socket)."

ENV GATEWAY_XMPP_PORT="5222"
LABEL env.GATEWAY_XMPP_PORT="Optional Port number to use when connecting to host. (If C2S binding has been selected.) If not provided, the default port number will be used."

ENV GATEWAY_XMPP_BOSHURL=""
LABEL env.GATEWAY_XMPP_BOSHURL="URL to use when connecting to host. (If BOSH binding has been selected)."

ENV GATEWAY_XMPP_WSURL=""
LABEL env.GATEWAY_XMPP_WSURL="URL to use when connecting to host. (If WS binding has been selected)."

ENV GATEWAY_XMPP_CREATE=""
LABEL env.GATEWAY_XMPP_CREATE="If an account is to be created."

ENV GATEWAY_XMPP_CREATE_KEY=""
LABEL env.GATEWAY_XMPP_CREATE_KEY="API-Key to use when creating account, if host is not one of the featured hosts."

ENV GATEWAY_XMPP_CREATE_SECRET=""
LABEL env.GATEWAY_XMPP_CREATE_SECRET="API-Key secret to use when creating account, if host is not one of the featured hosts."

ENV GATEWAY_XMPP_ACCOUNT=""
LABEL env.GATEWAY_XMPP_ACCOUNT="Name of account."

ENV GATEWAY_XMPP_PASSWORD=""
LABEL env.GATEWAY_XMPP_PASSWORD="Password of account. If creating an account, this variable is optional. If not available, a secure password will be generated."

ENV GATEWAY_XMPP_ACCOUNT_NAME=""
LABEL env.GATEWAY_XMPP_ACCOUNT_NAME="Optional Human-readable name of account."

ENV GATEWAY_XMPP_LOG="false"
LABEL env.GATEWAY_XMPP_LOG="Optional. true or 1 if gateway should log communication to program data folder, false or 0 if communication should not be logged (default)."

ENV GATEWAY_XMPP_TRUST="false"
LABEL env.GATEWAY_XMPP_TRUST="Optional. true or 1 if gateway should trust server certificate, even if it does not validate, false or 0 if server should be distrusted (default)."

ENV GATEWAY_XMPP_OBS_AUTH="false"
LABEL env.GATEWAY_XMPP_OBS_AUTH="Optional. true or 1 if gateway should be allowed to use obsolete and insecure authentication mechanisms, false or 0 if only secure mechanisms should be allowed (default)."

ENV GATEWAY_XMPP_CLEAR_PWD="false"
LABEL env.GATEWAY_XMPP_CLEAR_PWD="Optional. true or 1 if gateway should store password as-is in the database, false or 0 if only the password hash should be stored (default)."

ENV GATEWAY_ID_USE="false"
LABEL env.GATEWAY_ID_USE="If a legal identity is to be used by the gateway. If used, the folllowing optional variables can be used to provide information going into the application."

ENV GATEWAY_ID_FIRST=""
LABEL env.GATEWAY_ID_FIRST="First name of legal identity."

ENV GATEWAY_ID_MIDDLE=""
LABEL env.GATEWAY_ID_MIDDLE="Middle name of legal identity."

ENV GATEWAY_ID_LAST=""
LABEL env.GATEWAY_ID_LAST="Last name of legal identity."

ENV GATEWAY_ID_PNR=""
LABEL env.GATEWAY_ID_PNR="Personal number of legal identity."

ENV GATEWAY_ID_ADDR=""
LABEL env.GATEWAY_ID_ADDR="Address (line 1) of legal identity."

ENV GATEWAY_ID_ADDR2=""
LABEL env.GATEWAY_ID_ADDR2="Address (line 2) of legal identity."

ENV GATEWAY_ID_ZIP=""
LABEL env.GATEWAY_ID_ZIP="Postal code of legal identity."

ENV GATEWAY_ID_AREA=""
LABEL env.GATEWAY_ID_AREA="Area of legal identity."

ENV GATEWAY_ID_CITY=""
LABEL env.GATEWAY_ID_CITY="City of legal identity."

ENV GATEWAY_ID_REGION=""
LABEL env.GATEWAY_ID_REGION="Region of legal identity."

ENV GATEWAY_ID_COUNTRY=""
LABEL env.GATEWAY_ID_COUNTRY="Country of legal identity."

ENV GATEWAY_ID_NATIONALITY=""
LABEL env.GATEWAY_ID_NATIONALITY="Nationality of legal identity."

ENV GATEWAY_ID_GENDER=""
LABEL env.GATEWAY_ID_GENDER="Gender of legal identity."

ENV GATEWAY_ID_BDATE=""
LABEL env.GATEWAY_ID_BDATE="Birth Date of legal identity."

ENV GATEWAY_ID_ORGNAME=""
LABEL env.GATEWAY_ID_ORGNAME="Organization name of legal identity."

ENV GATEWAY_ID_ORGDEPT=""
LABEL env.GATEWAY_ID_ORGDEPT="Organization department of legal identity."

ENV GATEWAY_ID_ORGROLE=""
LABEL env.GATEWAY_ID_ORGROLE="Organization role of legal identity."

ENV GATEWAY_ID_ORGNR=""
LABEL env.GATEWAY_ID_ORGNR="Organization number of legal identity."

ENV GATEWAY_ID_ORGADDR=""
LABEL env.GATEWAY_ID_ORGADDR="Organization address (line 1) of legal identity."

ENV GATEWAY_ID_ORGADDR2=""
LABEL env.GATEWAY_ID_ORGADDR2="Organization address (line 2) of legal identity."

ENV GATEWAY_ID_ORGZIP=""
LABEL env.GATEWAY_ID_ORGZIP="Organization postal code of legal identity."

ENV GATEWAY_ID_ORGAREA=""
LABEL env.GATEWAY_ID_ORGAREA="Organization area of legal identity."

ENV GATEWAY_ID_ORGCITY=""
LABEL env.GATEWAY_ID_ORGCITY="Organization city of legal identity."

ENV GATEWAY_ID_ORGREGION=""
LABEL env.GATEWAY_ID_ORGREGION="Organization region of legal identity."

ENV GATEWAY_ID_ORGCOUNTRY=""
LABEL env.GATEWAY_ID_ORGCOUNTRY="Organization country of legal identity."

ENV GATEWAY_ID_ALT=""
LABEL env.GATEWAY_ID_ALT="Comma-separated list of alternative fields to send in identity application. Add GATEWAY_ID_ALT_[field] for each."

ENV GATEWAY_ID_PASSWORD=""
LABEL env.GATEWAY_ID_PASSWORD="Protect legal identity with this password."

ENV GATEWAY_ROSTER_ADD=""
LABEL env.GATEWAY_ROSTER_ADD="Optional Comma-separated list of Bare JIDs to add to the roster."

ENV GATEWAY_ROSTER_SUBSCRIBE=""
LABEL env.GATEWAY_ROSTER_SUBSCRIBE="Optional Comma-separated list of Bare JIDs to send presence subscription requests to."

ENV GATEWAY_ROSTER_ACCEPT=""
LABEL env.GATEWAY_ROSTER_ACCEPT="Optional Comma-separated list of Bare JIDs to accept presence subscription requests from."

ENV GATEWAY_ROSTER_GROUPS=""
LABEL env.GATEWAY_ROSTER_GROUPS="Optional Comma-separated list of groups to define."

ENV GATEWAY_THEME_ID="WinterDawn"
LABEL env.GATEWAY_THEME_ID="ID of theme to use."

ENV GATEWAY_NOTIFICATION_JIDS=""
LABEL env.GATEWAY_NOTIFICATION_JIDS="JIDs (or e-mail addresses) of operators of gateway."

ENV GATEWAY_NOTIFICATION_URLS=""
LABEL env.GATEWAY_NOTIFICATION_URLS="Webhook URLs of operators of gateway."

ENV DOTNET_EnableDiagnostics="0"
LABEL env.DOTNET_EnableDiagnostics="If .NET diagnostics should be activated."

# Include the complete published service so dependency/resource changes are automatic.
COPY --chown=app:app ["IoTGateway/Waher.IoTGateway.Svc/bin/Release/PublishOutputLinux/", "/opt/IoTGateway/"]
# Use the source configuration, as in the previous image.
COPY --chown=app:app ["IoTGateway/Waher.IoTGateway.Svc/Gateway.config", "/opt/IoTGateway/"]

# Utilities have separate publish outputs. Copy their own artifacts without
# replacing the service's shared runtime and dependency assemblies.
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.AnalyzeClock/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.AnalyzeClock*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.AnalyzeDB/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.AnalyzeDB*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Asn1ToCSharp/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Asn1ToCSharp*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Csp/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Csp*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.DeleteDB/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.DeleteDB*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.ExStat/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.ExStat*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Extract/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Extract*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.GenManifest/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.GenManifest*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Install/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Install*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Markdown/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Markdown*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.RegEx/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.RegEx*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.RunScript/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.RunScript*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Sign/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Sign*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.TextDiff/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.TextDiff*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Transform/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Transform*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Translate/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Translate*", "/opt/IoTGateway/"]
COPY --chown=app:app ["IoTGateway/Utilities/Waher.Utility.Upload/bin/Release/PublishOutputLinux/linux-x64/Waher.Utility.Upload*", "/opt/IoTGateway/"]

# Seed new Docker volumes directly; no temporary resource tree is stored in layers.
# Keep /opt writable by app because the gateway manages installed packages.
RUN set -eu; \
    mkdir -p "/var/lib/IoT Gateway/Keys"; \
    cp /opt/IoTGateway/Gateway.config "/var/lib/IoT Gateway/"; \
    for directory in Default Graphics Highlight Language Reports Root Transforms; do \
        cp -R "/opt/IoTGateway/$directory" "/var/lib/IoT Gateway/"; \
    done; \
    chmod +x /opt/IoTGateway/Waher.IoTGateway.Svc \
        /opt/IoTGateway/Waher.Utility.AnalyzeClock \
        /opt/IoTGateway/Waher.Utility.AnalyzeDB \
        /opt/IoTGateway/Waher.Utility.Asn1ToCSharp \
        /opt/IoTGateway/Waher.Utility.Csp \
        /opt/IoTGateway/Waher.Utility.DeleteDB \
        /opt/IoTGateway/Waher.Utility.ExStat \
        /opt/IoTGateway/Waher.Utility.Extract \
        /opt/IoTGateway/Waher.Utility.GenManifest \
        /opt/IoTGateway/Waher.Utility.Install \
        /opt/IoTGateway/Waher.Utility.Markdown \
        /opt/IoTGateway/Waher.Utility.RegEx \
        /opt/IoTGateway/Waher.Utility.RunScript \
        /opt/IoTGateway/Waher.Utility.Sign \
        /opt/IoTGateway/Waher.Utility.TextDiff \
        /opt/IoTGateway/Waher.Utility.Transform \
        /opt/IoTGateway/Waher.Utility.Translate \
        /opt/IoTGateway/Waher.Utility.Upload; \
    chown app:app /opt/IoTGateway; \
    chown -R app:app "/var/lib/IoT Gateway"

# Declare after seeding so volume contents survive with either Docker builder.
VOLUME ["/var/lib/IoT Gateway"]
USER app
ENTRYPOINT ["/opt/IoTGateway/Waher.IoTGateway.Svc", "-console"]
