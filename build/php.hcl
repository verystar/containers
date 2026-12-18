variable "CURRENT_TIME" {
  default = "${formatdate("YYYYMMDDhhmmss", timeadd(timestamp(), "8h"))}"
}

target "common" {
  dockerfile = "Dockerfile"
  platforms = ["linux/amd64", "linux/arm64"]
}

function "tag" {
  params = [php_version]
  result = [
    format("registry.verystar.net/library/php:%s", "${php_version}"),
    format("registry.verystar.net/library/php:%s-%s", "${php_version}", "${CURRENT_TIME}"),
  ]
}

target "php7-1" {
  context = "php/7.1-fpm"
  inherits = ["common"]
  args = {
    php_version = "7.1.33-fpm"
    redis_version = "4.2.0"
    yaf_version = "3.0.7"
    libssh2_version = "1.9.0"
    ssh2_version = "1.2"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:7.1-fpm"],
    tag("${target.php7-1.args.php_version}"),
  )
}

target "php7-2" {
  context = "php/7.2-fpm"
  inherits = ["common"]
  args = {
    php_version = "7.2.34-fpm"
    redis_version = "4.2.0"
    yaf_version = "3.0.7"
    mcrypt_version = "1.0.1"
    libssh2_version = "1.9.0"
    ssh2_version = "1.2"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:7.2-fpm"],
    tag("${target.php7-2.args.php_version}"),
  )
}

target "php7-3" {
  context = "php/7.3-fpm"
  inherits = ["common"]
  args = {
    php_version = "7.3.33-fpm"
    redis_version = "5.3.7"
    yaf_version = "3.3.5"
    mcrypt_version = "1.0.5"
    libssh2_version = "1.10.0"
    ssh2_version = "1.3.1"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:7.3-fpm"],
    tag("${target.php7-3.args.php_version}"),
  )
}

# 从源码构建的 7.4 基础镜像,含 CVE-2026-109618/109619 修复(官方 7.4 已 EOL 不再发镜像)
target "php7-4-base" {
  context = "php/7.4-fpm-base"
  inherits = ["common"]
  tags = concat(
    ["registry.verystar.net/library/php:7.4-fpm-base"],
    tag("7.4.34-fpm-base"),
  )
}

target "php7-4" {
  context = "php/7.4-fpm"
  inherits = ["common"]
  platforms = ["linux/amd64"]
  args = {
    php_version = "7.4.34-fpm-base"
    redis_version = "5.3.7"
    yaf_version = "3.3.5"
    mcrypt_version = "1.0.6"
    libssh2_version = "1.11.0"
    ssh2_version = "1.4"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:7.4-fpm"],
    tag("7.4.34-fpm"),
  )
}

# 客户版 7.4 镜像:与 php7-4 同源(同一 base、同一扩展集),session 默认
# files(客户不一定有 Redis,内部 Redis 地址也不可推公开仓库),仅推 DockerHub;
# 客户需要 Redis session 时注入环境变量 SESSION_SAVE_PATH 自动切换
target "php7-4-github" {
  context = "php/7.4-fpm-github"
  inherits = ["common"]
  # 客户环境仅 amd64,覆盖 common 的双平台
  platforms = ["linux/amd64"]
  args = {
    php_version = "7.4.34-fpm-base"
    redis_version = "5.3.7"
    yaf_version = "3.3.5"
    mcrypt_version = "1.0.6"
    libssh2_version = "1.11.0"
    ssh2_version = "1.4"
    nsq_version = "3.5.1"
  }
  tags = [
    "verystar/php:7.4-fpm",
    "verystar/php:7.4.34-fpm",
  ]
}

target "php8-2" {
  context = "php/8.2-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.2.37-fpm"
    redis_version = "6.3.0"
    yaf_version = "3.3.7"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.5.0"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.2-fpm"],
    tag("${target.php8-2.args.php_version}"),
  )
}

target "php8-0" {
  context = "php/8.0-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.0.30-fpm"
    redis_version = "6.3.0"
    yaf_version = "3.3.7"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.5.0"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.0-fpm"],
    tag("${target.php8-0.args.php_version}"),
  )
}

target "php8-1" {
  context = "php/8.1-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.1.34-fpm"
    redis_version = "6.3.0"
    yaf_version = "3.3.7"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.5.0"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.1-fpm"],
    tag("${target.php8-1.args.php_version}"),
  )
}

target "php8-3" {
  context = "php/8.3-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.3.38-fpm"
    redis_version = "6.3.0"
    yaf_version = "3.3.7"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.5.0"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.3-fpm"],
    tag("${target.php8-3.args.php_version}"),
  )
}

target "php8-4" {
  context = "php/8.4-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.4.29-fpm"
    redis_version = "6.3.0"
    yaf_version = "3.3.7"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.5.0"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.4-fpm"],
    tag("${target.php8-4.args.php_version}"),
  )
}

target "php8-5" {
  context = "php/8.5-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.5.14-fpm"
    redis_version = "6.3.0"
    yaf_version = "3.3.7"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.5.0"
    nsq_version = "3.5.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.5-fpm"],
    tag("${target.php8-5.args.php_version}"),
  )
}

target "php8-6" {
  context = "php/8.6-fpm"
  inherits = ["common"]
  args = {
    php_version = "8.6.1-fpm"
    # 6.3.0 尚不支持 PHP 8.6,暂用 phpredis develop 的 8.6 兼容 commit
    redis_commit = "a6ce1e60b3e81ce3b25174aa5aaefd5590dc64fd"
    redis_sha256 = "79288312706263ad0744391752fd9a62273d5a73c4e6e6a42ff2819e76363533"
    yaf_version = "3.3.8"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.6.1"
  }
  tags = concat(
    ["registry.verystar.net/library/php:8.6-fpm"],
    tag("${target.php8-6.args.php_version}"),
  )
}

# 客户版 8.6 镜像:与 php8-6 同源(同一官方 base、同一扩展集与 8.6 补丁),session 默认
# files(客户不一定有 Redis,内部 Redis 地址也不可推公开仓库),仅推 DockerHub;
# 客户需要 Redis session 时注入环境变量 SESSION_SAVE_PATH 自动切换
target "php8-6-github" {
  context = "php/8.6-fpm-github"
  inherits = ["common"]
  # 客户环境仅 amd64,覆盖 common 的双平台
  platforms = ["linux/amd64"]
  args = {
    php_version = "8.6.1-fpm"
    # 6.3.0 尚不支持 PHP 8.6,暂用 phpredis develop 的 8.6 兼容 commit
    redis_commit = "a6ce1e60b3e81ce3b25174aa5aaefd5590dc64fd"
    redis_sha256 = "79288312706263ad0744391752fd9a62273d5a73c4e6e6a42ff2819e76363533"
    yaf_version = "3.3.8"
    mcrypt_version = "1.0.9"
    libssh2_version = "1.11.1"
    ssh2_version = "1.6.1"
  }
  tags = [
    "verystar/php:8.6-fpm",
    "verystar/php:8.6.1-fpm",
  ]
}
