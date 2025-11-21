# 快速开始指南

## ✅ 已完成的配置

### 1. Docker Hub 用户名
- ✅ 已设置为：**gaofei211**
- ✅ 镜像名称：
  - `gaofei211/simple-crud-backend:latest`
  - `gaofei211/simple-crud-frontend:latest`

### 2. 配置文件统一
- ✅ 本地和服务器使用相同的配置方式
- ✅ 都使用 `docker-compose.yml + .env` 文件
- ✅ 删除了 `docker-compose.production.yml`（不再需要）

### 3. 环境变量管理
- ✅ 统一使用 `.env` 文件管理密码
- ✅ 提供 `.env.example` 作为模板

---

## 🎯 现在你需要做的

### 步骤 1：创建本地 .env 文件

```bash
# 进入项目目录
cd /Users/gaofei.zuo/Desktop/go/personal_project/simple_be_fe_mysql_project

# 创建 .env 文件
cat > .env << 'EOF'
MYSQL_PASSWORD=password
DB_NAME=crud_db
SERVER_PORT=8080
EOF

# 也可以复制模板
# cp .env.example .env
# 然后编辑 .env 文件
```

### 步骤 2：创建 .env.example 模板（可选）

```bash
cat > .env.example << 'EOF'
# 环境变量配置模板
# 复制此文件为 .env 并修改值

# MySQL 数据库密码（必须修改！）
MYSQL_PASSWORD=your_password_here

# 数据库名称（可选，默认 crud_db）
DB_NAME=crud_db

# 后端服务端口（可选，默认 8080）
SERVER_PORT=8080
EOF
```

### 步骤 3：本地测试

```bash
# 启动项目
docker-compose up -d

# 查看状态
docker-compose ps

# 访问应用
open http://localhost
```

### 步骤 4：推送镜像到 Docker Hub

```bash
# 登录 Docker Hub
docker login
# 输入用户名: gaofei211
# 输入密码: ********

# 构建并推送
./deploy.sh

# 或手动执行
docker-compose build
docker-compose push
```

### 步骤 5：部署到服务器

```bash
# 上传配置文件到服务器
scp docker-compose.yml user@server-ip:/home/user/app/

# SSH 到服务器
ssh user@server-ip

# 在服务器上创建 .env
cd /home/user/app
cat > .env << 'EOF'
MYSQL_PASSWORD=ProductionStrongPassword_2024
DB_NAME=crud_db
SERVER_PORT=8080
EOF

# 拉取镜像并启动
docker-compose pull
docker-compose up -d

# 查看状态
docker-compose ps
```

---

## 📁 文件说明

### 配置文件

```
项目根目录/
├── docker-compose.yml        # Docker 编排（本地和服务器都用这个）✅
├── .env                      # 环境变量（本地/服务器分别创建，不提交）❌
├── .env.example              # 环境变量模板（可提交）✅
├── deploy.sh                 # 部署脚本（推送镜像用）✅
└── .gitignore                # 已配置忽略 .env ✅
```

### 不需要的文件

- ❌ `docker-compose.production.yml` - 已删除（不再需要）

---

## 🎯 配置对比

### 之前（复杂）

```
本地：docker-compose.yml（密码写死）
服务器：docker-compose.production.yml + .env
需要维护两个配置文件
```

### 现在（简化）

```
本地：docker-compose.yml + .env（测试密码）
服务器：docker-compose.yml + .env（生产密码）
只需要一个配置文件！✨
```

---

## 🔒 安全检查

```bash
# ✅ 确认 .env 在 .gitignore 中
cat .gitignore | grep .env

# ✅ 确认 .env 不会被提交
git status  # 应该看不到 .env

# ✅ 只提交 .env.example（模板）
git add .env.example
```

---

## 📝 常用命令

```bash
# === 本地开发 ===
docker-compose up -d          # 启动
docker-compose ps             # 查看状态
docker-compose logs -f        # 查看日志
docker-compose down           # 停止

# === 构建推送 ===
docker login                  # 登录
./deploy.sh                   # 一键部署
docker-compose push           # 手动推送

# === 服务器 ===
docker-compose pull           # 拉取镜像
docker-compose up -d          # 启动
docker-compose ps             # 查看状态
```

---

## 🎉 完成！

现在你的项目配置已经完全统一且简化了！

**下一步：**
1. 创建本地 `.env` 文件
2. 运行 `docker-compose up -d` 测试
3. 执行 `./deploy.sh` 推送镜像
4. 在服务器部署

祝部署顺利！🚀

