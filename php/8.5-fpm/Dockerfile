ARG php_version
ARG mcrypt_version
ARG redis_version
ARG yaf_version
ARG libssh2_version
ARG ssh2_version
ARG nsq_version

FROM php:${php_version:-"8.5-fpm"}

ARG mcrypt_version
ARG redis_version
ARG yaf_version
ARG libssh2_version
ARG ssh2_version
ARG nsq_version

LABEL org.opencontainers.image.authors="www.verystar.net"

# ENV REQUEST_TIMEOUT 10
ENV TZ=Asia/Shanghai
ENV SESSION_SAVE_PATH="tcp://r-bp12479e0cae1bb4.redis.rds.aliyuncs.com:6379"

# Print Extension Version
RUN echo "redis version: ${redis_version}" \
    && echo "yaf version: ${yaf_version}" \
    && echo "mcrypt version: ${mcrypt_version}" \
    && echo "libssh2 version: ${libssh2_version}" \
    && echo "ssh2 version: ${ssh2_version}" \
    && echo "nsq version: ${nsq_version}"

# COPY sources.list /etc/apt/sources.list
RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf \
    libaio-dev \
    git \
    unzip \
    libssl-dev \
    libzip-dev \
    libldap2-dev \
    libfreetype6-dev \
    libjpeg-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libxslt1-dev \
    libmcrypt-dev \
    libevent-dev \
    && rm -r /var/lib/apt/lists/* \
    && ln -sf /usr/share/zoneinfo/${TZ} /etc/localtime \
    && echo "${TZ}" > /etc/timezone

# PHP 8.5 起 opcache 已内置并默认启用,docker-php-ext-install opcache 会失败(exit=2),故不显式安装
RUN docker-php-ext-install bcmath zip pdo_mysql mysqli xsl gettext pcntl \
    && docker-php-ext-configure gd --with-jpeg=/usr/include/ --with-freetype=/usr/include/ \
    && docker-php-ext-install gd \
    # Install Ldap extension
    && docker-php-ext-configure ldap --with-libdir=lib/$(uname -m)-linux-gnu/ \
    && docker-php-ext-install ldap

# Install Redis extension
RUN curl -fsSL https://pecl.php.net/get/redis-${redis_version}.tgz -o redis-${redis_version}.tgz \
    && mkdir -p /tmp/redis \
    && tar xf redis-${redis_version}.tgz -C /tmp/redis --strip-components=1 \
    && rm -f redis-${redis_version}.tgz \
    && docker-php-ext-configure /tmp/redis --enable-redis \
    && docker-php-ext-install /tmp/redis \
    && rm -rf /tmp/redis

# Install yaf extension
RUN curl -fsSL https://pecl.php.net/get/yaf-${yaf_version}.tgz -o yaf-${yaf_version}.tgz \
    && mkdir -p /tmp/yaf \
    && tar xf yaf-${yaf_version}.tgz -C /tmp/yaf --strip-components=1 \
    && rm -f yaf-${yaf_version}.tgz \
    && docker-php-ext-configure /tmp/yaf \
    && docker-php-ext-install /tmp/yaf \
    && rm -rf /tmp/yaf

# Install mcrypt extension
RUN curl -fsSL https://pecl.php.net/get/mcrypt-${mcrypt_version}.tgz -o mcrypt-${mcrypt_version}.tgz \
    && mkdir -p /tmp/mcrypt \
    && tar xf mcrypt-${mcrypt_version}.tgz -C /tmp/mcrypt --strip-components=1 \
    && rm -f mcrypt-${mcrypt_version}.tgz \
    && docker-php-ext-configure /tmp/mcrypt \
    && docker-php-ext-install /tmp/mcrypt \
    && rm -rf /tmp/mcrypt

# Install libssh2 extension
RUN curl -fsSL https://libssh2.org/download/libssh2-${libssh2_version}.tar.gz -o libssh2-${libssh2_version}.tar.gz \
    && mkdir -p /tmp/libssh2 \
    && tar xf libssh2-${libssh2_version}.tar.gz -C /tmp/libssh2 --strip-components=1 \
    && rm -f libssh2-${libssh2_version}.tar.gz \
    && cd /tmp/libssh2 \
    && ./configure \
    && make \
    && make install \
    && rm -rf /tmp/libssh2

# Install ssh2 extension
RUN curl -fsSL https://pecl.php.net/get/ssh2-${ssh2_version}.tgz -o ssh2-${ssh2_version}.tgz \
    && mkdir -p /tmp/ssh2 \
    && tar xf ssh2-${ssh2_version}.tgz -C /tmp/ssh2 --strip-components=1 \
    && rm -f ssh2-${ssh2_version}.tgz \
    && docker-php-ext-configure /tmp/ssh2 --with-ssh2 \
    && docker-php-ext-install /tmp/ssh2 \
    && rm -rf /tmp/ssh2

# Install nsq extension
# PHP 8.5 移除了 php_smart_string_public.h,nsq 扩展暂不可用,待官方适配后恢复
# RUN curl -fsSL https://pecl.php.net/get/nsq-${nsq_version}.tgz -o nsq-${nsq_version}.tgz \
#     && mkdir -p /tmp/nsq \
#     && tar xf nsq-${nsq_version}.tgz -C /tmp/nsq --strip-components=1 \
#     && rm -f nsq-${nsq_version}.tgz \
#     && docker-php-ext-configure /tmp/nsq --with-libevent-path=/usr \
#     && docker-php-ext-install /tmp/nsq \
#     && rm -rf /tmp/nsq

# OpenSSL 3 将单 DES 移入 legacy provider，PHP 的 ext/openssl 不会自动加载，
# 业务使用 openssl_encrypt('DES-ECB')/('DES-CBC') 需显式启用 legacy；双密钥 3DES
# （DES-EDE-ECB/CBC）由默认 provider 提供，无需 legacy，但一并纳入下方断言。
# Debian 配置明确要求显式激活任一 provider 时也要显式激活 default，否则默认算法
# （AES 等）不可用。
# 注意：legacy 是整体开关，RC4/MD4/BLOWFISH 等弱算法会一并可用（仅限显式调用，
# TLS 默认套件不受影响）。
RUN sed -i -e '/^\[provider_sect\]/a legacy = legacy_sect' /etc/ssl/openssl.cnf \
    && sed -i -e '/^\[default_sect\]/,/^\[/ s/^# *activate *= *1/activate = 1/' /etc/ssl/openssl.cnf \
    && printf '\n[legacy_sect]\nactivate = 1\n' >> /etc/ssl/openssl.cnf \
    # 构建期校验：des-ecb / des-cbc / des-ede-ecb / des-ede-cbc / aes-128-cbc 均存在，
    # 且下列标准向量结果正确
    # DES-ECB：key=plaintext=0123456789abcdef → 56cc09e7cfdc4cef
    # DES-CBC：key=0123456789abcdef、iv=1234567890abcdef、"Now is t" → e5c7cdde872bf27c
    # DES-EDE-ECB（双密钥 3DES）：key=0123456789abcdeffedcba9876543210、
    #   plaintext=0123456789abcdef → 1a4d672dca6cb335（等价单 DES 的 E(K1)-D(K2)-E(K1)）
    # AES-128-CBC：NIST SP 800-38A F.2.1 首块 → 7649abac8119b246cee98e9b12e9197d
    && php -r 'exit(count(array_intersect(["des-ecb", "des-cbc", "des-ede-ecb", "des-ede-cbc", "aes-128-cbc"], openssl_get_cipher_methods())) === 5 ? 0 : 1);' \
    && [ "$(php -r 'echo bin2hex(openssl_encrypt(hex2bin("0123456789abcdef"), "DES-ECB", hex2bin("0123456789abcdef"), OPENSSL_RAW_DATA | OPENSSL_ZERO_PADDING));')" = "56cc09e7cfdc4cef" ] \
    && [ "$(php -r 'echo bin2hex(openssl_encrypt(hex2bin("4e6f772069732074"), "DES-CBC", hex2bin("0123456789abcdef"), OPENSSL_RAW_DATA | OPENSSL_ZERO_PADDING, hex2bin("1234567890abcdef")));')" = "e5c7cdde872bf27c" ] \
    && [ "$(php -r 'echo bin2hex(openssl_encrypt(hex2bin("0123456789abcdef"), "DES-EDE-ECB", hex2bin("0123456789abcdeffedcba9876543210"), OPENSSL_RAW_DATA | OPENSSL_ZERO_PADDING));')" = "1a4d672dca6cb335" ] \
    && [ "$(php -r 'echo bin2hex(openssl_encrypt(hex2bin("6bc1bee22e409f96e93d7e117393172a"), "AES-128-CBC", hex2bin("2b7e151628aed2a6abf7158809cf4f3c"), OPENSSL_RAW_DATA | OPENSSL_ZERO_PADDING, hex2bin("000102030405060708090a0b0c0d0e0f")));')" = "7649abac8119b246cee98e9b12e9197d" ]

RUN sed -i -e "s/access.log/;access.log/g" /usr/local/etc/php-fpm.d/docker.conf \
    && echo "request_slowlog_timeout = 3" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "slowlog = /proc/self/fd/2" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    # 与执行时间相关
    && echo "request_terminate_timeout = MAX_EXECUTION_TIME" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "pm.max_requests = 5000" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "pm.max_children = PM_MAX_CHILDREN" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "pm.status_path = /fpm_status" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "ping.path = /fpm_ping" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "ping.response = pong" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "php_admin_value[memory_limit] = 128M" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "php_admin_value[error_log] = /proc/self/fd/2" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "php_admin_value[date.timezone] = ${TZ}" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "php_value[session.save_handler] = redis" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    # 设置上传文件大小
    && echo "php_admin_value[post_max_size] = UPLOAD_MAX_FILESIZE" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "php_admin_value[upload_max_filesize] = UPLOAD_MAX_FILESIZE" >> /usr/local/etc/php-fpm.d/zz-docker.conf \
    && echo "date.timezone = ${TZ}" >> /usr/local/etc/php/php.ini \
    && echo "expose_php = Off" >> /usr/local/etc/php/php.ini \
    && echo "display_errors = Off" >> /usr/local/etc/php/php.ini \
    && echo "log_errors = On" >> /usr/local/etc/php/php.ini \
    && echo "error_reporting = E_ALL & ~E_DEPRECATED & ~E_STRICT" >> /usr/local/etc/php/php.ini \
    && echo "error_log = /proc/self/fd/2" >> /usr/local/etc/php/php.ini \
    && echo "session.save_handler = redis" >> /usr/local/etc/php/php.ini \
    # CVE-2026-115560：禁用会话上传进度
    && echo "session.upload_progress.enabled = 0" >> /usr/local/etc/php/php.ini \
    # 设置PHP最大执行时间
    && echo "max_execution_time = MAX_EXECUTION_TIME" >> /usr/local/etc/php/php.ini

COPY docker-php-entrypoint.sh /docker-php-entrypoint
ENTRYPOINT [ "/docker-php-entrypoint" ]
CMD [ "php-fpm" ]