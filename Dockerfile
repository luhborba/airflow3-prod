# Alinha a imagem base e constraints com Airflow 3.x + Python 3.10
ARG AIRFLOW_IMAGE=apache/airflow:3.0.5-python3.10
FROM ${AIRFLOW_IMAGE}

ENV DEBIAN_FRONTEND=noninteractive
ENV ACCEPT_EULA=Y
ENV TZ=America/Recife
# TZ do Airflow
ENV AIRFLOW__CORE__DEFAULT_TIMEZONE=America/Recife

USER root

# Pacotes base + libs que você usa
RUN apt-get update -yqq && apt-get install -yqq --no-install-recommends \
    gnupg2 ca-certificates curl wget unzip \
    freetds-dev libkrb5-dev libsasl2-dev libffi-dev unixodbc-dev \
    tdsodbc freetds-bin build-essential default-libmysqlclient-dev \
    apt-utils rsync netcat-openbsd libgssapi-krb5-2 locales libaio1 p7zip-full \
    xfonts-utils fontconfig libjpeg62-turbo libx11-6 libxcb1 libxext6 libxrender1 \
    xfonts-75dpi xfonts-base tzdata \
 && rm -rf /var/lib/apt/lists/*

# ---------- Oracle Instant Client 19.6 ----------
RUN wget -O /tmp/instantclient.zip \
      https://download.oracle.com/otn_software/linux/instantclient/19600/instantclient-basic-linux.x64-19.6.0.0.0dbru.zip \
 && unzip /tmp/instantclient.zip -d /opt/oracle \
 && rm /tmp/instantclient.zip \
 && echo /opt/oracle/instantclient_19_6 > /etc/ld.so.conf.d/oracle-instantclient.conf \
 && ldconfig
ENV LD_LIBRARY_PATH=/opt/oracle/instantclient_19_6

# ---------- ODBC 18 MSSQL ----------
RUN curl https://packages.microsoft.com/keys/microsoft.asc | apt-key add - \
 && echo "deb [arch=amd64] https://packages.microsoft.com/debian/10/prod buster main" > /etc/apt/sources.list.d/mssql-release.list \
 && apt-get update -yqq \
 && ACCEPT_EULA=Y apt-get install -y msodbcsql18 \
 && rm -rf /var/lib/apt/lists/*

# ---------- (Opcional) Relax de OpenSSL p/ servidores legados ----------
RUN chmod +rwx /etc/ssl/openssl.cnf \
 && sed -i 's/TLSv1.2/TLSv1/g' /etc/ssl/openssl.cnf \
 && sed -i 's/SECLEVEL=2/SECLEVEL=1/g' /etc/ssl/openssl.cnf

# ---------- Java (JRE 8) p/ JDBC ----------
RUN mkdir -p /usr/java \
 && curl -L -o /usr/java/java.tar.gz "https://javadl.oracle.com/webapps/download/AutoDL?BundleId=247938_0ae14417abb444ebb02b9815e2103550" \
 && tar -xzf /usr/java/java.tar.gz -C /usr/java \
 && rm /usr/java/java.tar.gz \
 && chmod -R 0777 /usr/java
ENV JAVA_HOME=/usr/java/jre1.8.0_361
ENV PATH=$JAVA_HOME/bin:$PATH

# ---------- jTDS ----------
RUN wget -O /opt/airflow/jtds-1.3.1.jar https://repo1.maven.org/maven2/net/sourceforge/jtds/jtds/1.3.1/jtds-1.3.1.jar \
 && mkdir -p /opt/airflow/drivers \
 && mv /opt/airflow/jtds-1.3.1.jar /opt/airflow/drivers/

# ---------- Python deps via requirements + constraints ----------
ARG AIRFLOW_VERSION=3.0.5
ARG PYTHON_VERSION=3.10.13
COPY requirements.txt /requirements.txt

USER airflow

RUN pip install --upgrade pip setuptools wheel \
 && pip install --no-cache-dir -r /requirements.txt \
      --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-3.0.5/constraints-3.10.txt"

# Locale pt_BR
USER root
RUN sed -i 's/# pt_BR.UTF-8 UTF-8/pt_BR.UTF-8 UTF-8/' /etc/locale.gen \
 && locale-gen
ENV LANG=pt_BR.UTF-8
ENV LC_ALL=pt_BR.UTF-8

USER airflow
