FROM docker.io/drupal:11-php8.4-apache-bookworm

ARG REPO_DIR=soul_d10
ARG ENV_HOST=10.0.2.2
ENV DEBIAN_FRONTEND=noninteractive \
    ENV_HOST=${ENV_HOST} \
    PATH="/var/www/html/vendor/bin:${PATH}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends mailutils ssmtp git unzip && \
    rm -rf /var/lib/apt/lists/* && \
    echo "ServerName 10.0.2.2" >> /etc/apache2/apache2.conf && \
    echo "User www-data" >> /etc/apache2/apache2.conf && \
    echo "Group www-data" >> /etc/apache2/apache2.conf && \
    unlink /var/www/html && \
    mkdir -p /var/www/html 

COPY ${REPO_DIR} /var/www/html

WORKDIR /var/www/html

# Resolve dependency versions allowed by the project's composer.json.
RUN composer update --no-interaction --prefer-dist --optimize-autoloader

# Preserve local Nava customizations after Composer finishes.
COPY ${REPO_DIR}/themes/contrib/nava /var/www/html/themes/contrib/nava

EXPOSE 80

ENTRYPOINT ["apachectl"]
CMD ["-DFOREGROUND"]

