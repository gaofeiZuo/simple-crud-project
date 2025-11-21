# 生产环境部署指南

## 📋 部署前准备

### 1. 准备服务器
- 安装 Docker 和 Docker Compose
- 配置防火墙（开放 80, 443 端口）

### 2. 创建环境变量文件

在服务器上创建 `.env` 文件：

```bash
# 创建 .env 文件
cat > .env << 'EOF'
MYSQL_PASSWORD=你的强密码_2024_Production
EOF
```

⚠️ **重要：** 使用强密码，不要使用默认密码！

### 3. 上传配置文件

```bash
# 从本地上传到服务器
scp docker-compose.production.yml user@server:/home/user/app/docker-compose.yml
scp .env user@server:/home/user/app/.env
```

### 4. 部署应用

```bash
# SSH 到服务器
ssh user@server

# 进入应用目录
cd /home/user/app

# 拉取最新镜像
docker-compose pull

# 启动应用
docker-compose up -d

# 查看状态
docker-compose ps
```

## 🔧 环境变量说明

### 必需的环境变量

- `MYSQL_PASSWORD`: MySQL root 密码（必须修改！）

### 可选的环境变量

- `DB_NAME`: 数据库名称（默认: crud_db）
- `SERVER_PORT`: 后端服务端口（默认: 8080）

## 🔒 安全建议

1. **密码安全**
   - 使用强密码（至少 16 位，包含大小写字母、数字、特殊字符）
   - 不要使用默认密码
   - 定期更换密码

2. **文件权限**
   ```bash
   chmod 600 .env  # 只有所有者可读写
   ```

3. **不要提交到 Git**
   - `.env` 文件不应该提交到版本控制
   - 只提交 `.env.example` 作为模板

4. **使用 HTTPS**
   - 配置 SSL 证书（Let's Encrypt）
   - 强制 HTTPS 访问

## 📊 配置文件说明

### docker-compose.yml（本地开发）
- 用于本地开发和测试
- 可以包含测试密码
- 不会部署到生产环境

### docker-compose.production.yml（生产环境）
- 用于服务器部署
- 使用环境变量管理敏感信息
- 配置了自动重启策略

### backend/.env（本地后端配置）
- 本地开发时的后端配置
- 已添加到 .gitignore
- 不会影响 Docker 部署

## 🚀 快速部署命令

```bash
# 一键部署脚本
#!/bin/bash

# 1. 创建目录
mkdir -p /home/user/app
cd /home/user/app

# 2. 创建 .env 文件
cat > .env << 'EOF'
MYSQL_PASSWORD=YourStrongPassword_2024
EOF

chmod 600 .env

# 3. 创建 docker-compose.yml
# （上传 docker-compose.production.yml 并重命名）

# 4. 拉取并启动
docker-compose pull
docker-compose up -d

# 5. 查看日志
docker-compose logs -f
```

## 🔍 验证部署

```bash
# 检查容器状态
docker-compose ps

# 测试后端 API
curl http://localhost:8080/health

# 测试前端
curl http://localhost

# 查看日志
docker-compose logs backend
docker-compose logs frontend
docker-compose logs mysql
```

## 🆘 故障排查

### 数据库连接失败
```bash
# 检查 MySQL 容器
docker-compose logs mysql

# 检查环境变量
docker-compose config

# 验证密码
docker exec -it crud_mysql mysql -uroot -p
```

### 端口被占用
```bash
# 查看端口占用
netstat -tulnp | grep :80
netstat -tulnp | grep :8080

# 停止冲突的服务
sudo systemctl stop nginx
```

### 镜像拉取失败
```bash
# 手动拉取
docker pull yourname/simple-crud-backend:latest
docker pull yourname/simple-crud-frontend:latest

# 检查 Docker Hub 连接
docker login
```

## 📝 更新应用

```bash
# 本地推送新镜像后
# 在服务器上：

# 1. 拉取最新镜像
docker-compose pull

# 2. 重启服务
docker-compose up -d

# 3. 清理旧镜像
docker image prune -f
```

## 🔄 回滚版本

```bash
# 如果新版本有问题，回滚到旧版本

# 1. 修改 docker-compose.yml
backend:
  image: yourname/simple-crud-backend:v1.0.0  # 指定旧版本

# 2. 拉取旧版本
docker-compose pull

# 3. 重启
docker-compose up -d
```

