# 简易 CRUD 项目 - 用户管理系统

这是一个使用 Vue 3 + Go + MySQL 实现的完整 CRUD（增删改查）用户管理系统，支持 Docker 容器化部署。

## ✨ 功能特性

- ✅ 用户的增删改查（CRUD）
- ✅ 美观的 Web 界面
- ✅ RESTful API 设计
- ✅ 表单验证
- ✅ 响应式设计
- ✅ Docker 容器化部署
- ✅ 数据持久化

## 🛠 技术栈

### 后端
- **语言**: Go 1.21
- **框架**: Gin
- **ORM**: GORM
- **数据库**: MySQL 8.0

### 前端
- **框架**: Vue 3
- **构建工具**: Vite
- **HTTP 客户端**: Axios
- **Web 服务器**: Nginx (生产环境)

### DevOps
- **容器化**: Docker
- **编排**: Docker Compose
- **镜像仓库**: Docker Hub

---

## 📁 项目结构

```
simple_be_fe_mysql_project/
├── backend/                    # Go 后端服务
│   ├── main.go                # 主程序入口
│   ├── config/                # 配置模块
│   ├── database/              # 数据库连接
│   ├── models/                # 数据模型
│   ├── handlers/              # API 处理器
│   ├── go.mod                 # Go 依赖
│   ├── .env                   # 环境变量（不提交）
│   └── Dockerfile             # 后端镜像配置
│
├── frontend/                   # Vue 前端应用
│   ├── src/
│   │   ├── App.vue           # 根组件
│   │   ├── main.js           # 入口文件
│   │   └── components/
│   │       └── UserList.vue  # 用户管理组件
│   ├── package.json
│   ├── vite.config.js
│   ├── nginx.conf            # Nginx 配置
│   └── Dockerfile            # 前端镜像配置
│
├── docker-compose.yml          # Docker 编排配置
├── .env.example               # 环境变量模板
├── deploy.sh                  # 部署脚本
├── README.md                  # 项目说明（本文件）
├── DEPLOYMENT.md              # 部署指南
└── LEARNING_NOTES.md          # 学习笔记
```

---

## 🚀 快速开始

### 前置要求

- Docker Desktop 已安装并运行
- 端口 80、3306、8080 未被占用

### 本地开发（推荐方式）

#### 1. 创建环境变量文件

```bash
# 复制模板
cp .env.example .env

# 编辑 .env，设置你的配置
# MYSQL_PASSWORD=your_password
# DB_NAME=crud_db
# SERVER_PORT=8080
```

#### 2. 启动项目

```bash
# 进入项目目录
cd simple_be_fe_mysql_project

# 启动所有服务
docker-compose up -d

# 查看状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

#### 3. 访问应用

- **前端界面**: http://localhost
- **后端 API**: http://localhost:8080
- **健康检查**: http://localhost:8080/health

#### 4. 停止项目

```bash
# 停止但保留数据
docker-compose down

# 停止并删除所有数据
docker-compose down -v
```

---

## 🐳 Docker 部署到服务器

### 方式：Docker 镜像推送/拉取（专业方式）

#### 本地操作

```bash
# 1. 登录 Docker Hub
docker login

# 2. 构建并推送镜像
./deploy.sh

# 或者手动执行
docker-compose build
docker-compose push
```

#### 服务器操作

```bash
# 1. 上传配置文件
scp docker-compose.yml user@server:/home/user/app/

# 2. SSH 到服务器
ssh user@server

# 3. 创建 .env 文件（设置生产密码）
cd /home/user/app
cat > .env << 'EOF'
MYSQL_PASSWORD=YourStrongProductionPassword_2024
DB_NAME=crud_db
SERVER_PORT=8080
EOF

chmod 600 .env

# 4. 拉取镜像并启动
docker-compose pull
docker-compose up -d

# 5. 查看状态
docker-compose ps
docker-compose logs -f
```

**详细部署指南请查看**: [DEPLOYMENT.md](./DEPLOYMENT.md)

---

## 📡 API 接口

### 用户相关接口

| 方法 | 路径 | 说明 | 请求体 | 响应 |
|------|------|------|--------|------|
| GET | `/api/users` | 获取所有用户 | 无 | `{"data": [users]}` |
| GET | `/api/users/:id` | 获取单个用户 | 无 | `{"data": user}` |
| POST | `/api/users` | 创建用户 | `{name, email, age}` | `{"data": user}` |
| PUT | `/api/users/:id` | 更新用户 | `{name, email, age}` | `{"data": user}` |
| DELETE | `/api/users/:id` | 删除用户 | 无 | `{"message": "success"}` |

### 请求示例

```bash
# 创建用户
curl -X POST http://localhost:8080/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"张三","email":"zhangsan@example.com","age":25}'

# 获取所有用户
curl http://localhost:8080/api/users

# 更新用户
curl -X PUT http://localhost:8080/api/users/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"李四","email":"lisi@example.com","age":30}'

# 删除用户
curl -X DELETE http://localhost:8080/api/users/1
```

---

## ⚙️ 环境变量配置

### .env 文件格式

```bash
# MySQL 数据库密码（必须）
MYSQL_PASSWORD=your_password_here

# 数据库名称（可选，默认 crud_db）
DB_NAME=crud_db

# 后端服务端口（可选，默认 8080）
SERVER_PORT=8080
```

### 本地开发 vs 生产环境

```bash
# 本地开发 .env
MYSQL_PASSWORD=local_test_password

# 生产环境 .env
MYSQL_PASSWORD=V3ry$tr0ng_Pr0duct!on_P@ssw0rd_2024
```

**⚠️ 重要：** 
- `.env` 文件包含敏感信息，已添加到 `.gitignore`
- 使用 `.env.example` 作为模板
- 生产环境必须使用强密码

---

## 🗄 数据库

### 连接 MySQL

```bash
# 使用 Navicat 或其他工具
主机:     localhost
端口:     3306
用户名:   root
密码:     [.env 中的 MYSQL_PASSWORD]
数据库:   crud_db

# 命令行连接
docker exec -it crud_mysql mysql -uroot -p[密码] crud_db
```

### 用户表结构

```sql
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `age` int NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `deleted_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

---

## 🐳 Docker 命令参考

```bash
# === 启动和停止 ===
docker-compose up -d              # 启动所有服务
docker-compose down               # 停止并删除容器
docker-compose down -v            # 停止并删除容器+数据

# === 查看状态 ===
docker-compose ps                 # 查看容器状态
docker-compose logs -f            # 查看所有日志
docker-compose logs -f backend    # 查看后端日志

# === 重启服务 ===
docker-compose restart            # 重启所有服务
docker-compose restart backend    # 重启后端

# === 进入容器 ===
docker exec -it crud_backend sh   # 进入后端容器
docker exec -it crud_mysql bash   # 进入 MySQL 容器

# === 镜像管理 ===
docker-compose build              # 构建镜像
docker-compose push               # 推送镜像
docker-compose pull               # 拉取镜像
```

---

## 🔍 故障排查

### 端口被占用

```bash
# macOS/Linux
lsof -i :80
lsof -i :8080
lsof -i :3306

# 修改 docker-compose.yml 中的端口映射
```

### 数据库连接失败

```bash
# 查看 MySQL 日志
docker-compose logs mysql

# 等待 MySQL 完全启动（约 30 秒）
# 看到 "ready for connections" 表示成功
```

### 构建失败

```bash
# 清理缓存重新构建
docker system prune -a
docker-compose build --no-cache
```

---

## 📚 相关文档

- [DEPLOYMENT.md](./DEPLOYMENT.md) - 详细部署指南
- [LEARNING_NOTES.md](./LEARNING_NOTES.md) - Docker 学习笔记
- [backend/ENV_CONFIG.md](./backend/ENV_CONFIG.md) - 环境变量详细说明

---

## 🎯 开发建议

### 日常开发（推荐）

```bash
# 后端和数据库用 Docker
docker-compose up -d backend mysql

# 前端本地运行（支持热更新）
cd frontend
npm install
npm run dev  # 访问 http://localhost:5173
```

### 完整测试

```bash
# 使用 Docker 运行完整环境
docker-compose up -d --build
```

---

## 📊 项目特点

- ✅ **完整的前后端分离架构**
- ✅ **RESTful API 设计**
- ✅ **Docker 容器化部署**
- ✅ **数据持久化**
- ✅ **环境变量配置**
- ✅ **CORS 跨域支持**
- ✅ **自动数据库迁移**
- ✅ **生产就绪的配置**

---

## 📄 许可证

MIT License

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

**Docker Hub 镜像：**
- Backend: `gaofei211/simple-crud-backend:latest`
- Frontend: `gaofei211/simple-crud-frontend:latest`

**本地访问：**
- 前端: http://localhost
- 后端: http://localhost:8080
- 数据库: localhost:3306
