# syntax=docker/dockerfile:1
FROM python:3.11-slim-bookworm

# 安装 tzdata 确保日期上下文注入使用准确的北京时间
RUN apt-get update && \
    apt-get install -y --no-install-recommends tzdata ca-certificates && \
    rm -rf /var/lib/apt/lists/*

ENV TZ=Asia/Shanghai \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /app

# 先安装 Python 依赖以充分利用 Docker 层缓存（包含 setuptools 供 micloud sdist 安装）
COPY requirements.txt ./
RUN pip install --no-cache-dir --upgrade pip setuptools wheel && \
    pip install --no-cache-dir -r requirements.txt

# 复制项目源码与启动脚本
COPY main.py config.yaml.example ./
COPY xiaomi ./xiaomi
COPY bridge ./bridge
COPY console ./console
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh && \
    chmod +x /usr/local/bin/docker-entrypoint.sh

# 构建期自检：验证主程序、FastAPI 控制台及 micloud RC4 签名依赖全部可正常导入
RUN python3 -c "import main; from micloud.miutils import decrypt_rc4, generate_enc_params; print('Smoke test passed: main + micloud RC4 OK')"

EXPOSE 8199
VOLUME ["/root/.xiaomi-llm-bridge"]

ENTRYPOINT ["docker-entrypoint.sh"]
