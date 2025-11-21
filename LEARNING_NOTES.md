# Docker + Vue + Go + MySQL 全栈项目学习笔记

## 📖 目录

- [项目概述](#项目概述)
- [技术栈](#技术栈)
- [Docker 核心概念理解](#docker-核心概念理解)
- [项目架构](#项目架构)
- [快速开始](#快速开始)
- [开发模式](#开发模式)
- [常见问题和解决方案](#常见问题和解决方案)
- [Docker 命令参考](#docker-命令参考)
- [数据库管理](#数据库管理)
- [最佳实践](#最佳实践)

---

## 项目概述

这是一个完整的前后端分离 CRUD 用户管理系统，实现了：
- ✅ 用户的增删改查功能
- ✅ 美观的 Web 界面
- ✅ RESTful API 设计
- ✅ Docker 容器化部署
- ✅ 数据持久化

**在线访问：**
- 前端界面: http://localhost
- 后端 API: http://localhost:8080
- 数据库端口: localhost:3306

---

## 技术栈

### 前端
- **框架**: Vue 3
- **构建工具**: Vite
- **HTTP 客户端**: Axios
- **Web 服务器**: Nginx (生产环境)

### 后端
- **语言**: Go 1.21
- **框架**: Gin
- **ORM**: GORM
- **数据库**: MySQL 8.0

### DevOps
- **容器化**: Docker
- **编排**: Docker Compose
- **数据持久化**: Docker Volume

---

## Docker 核心概念理解

### 🎯 关键概念对比

```
镜像 (Image)              容器 (Container)
─────────────            ─────────────────
📸 静态模板              ⚙️ 运行实例
💿 只读的                ✍️ 可读写的
📚 可复用               🔄 基于镜像创建
相当于：类/安装包        相当于：对象/进程
```

### 💡 我的理解演变

#### ❌ 最初的误解

**误解 1：两个项目会共用同一个 MySQL 容器？**
```
错误理解：
所有项目共用一个 MySQL 容器
↓
数据会混在一起
```

**正确理解：**
```
每个项目有独立的 MySQL 容器
- 项目 A → crud_mysql 容器（独立）
- 项目 B → another_mysql 容器（独立）
- 但它们可以共用同一个 mysql:8.0 镜像（节省空间）
```

**误解 2：镜像和容器分不清**
```
错误理解：
docker ps 显示的是镜像
```

**正确理解：**
```
docker images  → 查看镜像（模板）
docker ps      → 查看容器（运行实例）
```

#### ✅ 正确的理解

**1. 镜像层（共享）**
```
mysql:8.0 镜像（只有一份）
    ↓
可以被多个项目使用
    ↓
节省硬盘空间
```

**2. 容器层（隔离）**
```
项目 A → crud_mysql 容器（独立数据）
项目 B → another_mysql 容器（独立数据）
项目 C → third_mysql 容器（独立数据）
```

**3. 端口隔离**
```
项目 A：MySQL 映射到 3306
项目 B：MySQL 映射到 3307（避免冲突）
项目 C：MySQL 映射到 3308
```

### 📦 类比理解

```
镜像 = 软件安装包（MySQL 8.0 安装程序）
          ↓ 多次安装
    ┌─────┼─────┐
    ↓     ↓     ↓
  容器1  容器2  容器3
  (实例) (实例) (实例)
    ↓     ↓     ↓
  数据A  数据B  数据C
```

就像在电脑上安装多个虚拟机：
- 使用同一个 VirtualBox 软件（镜像）
- 但每个虚拟机是独立的（容器）
- 各自的硬盘文件不会混在一起（Volume）

---

## 项目架构

### 整体架构图

```
浏览器 (http://localhost)
    ↓
┌─────────────────────────────────────┐
│ Frontend Container (Nginx + Vue)    │
│ 端口: 80                             │
│ - 提供静态文件                       │
│ - 代理 /api 到后端                  │
└─────────────────────────────────────┘
    ↓ /api/* 请求
┌─────────────────────────────────────┐
│ Backend Container (Go + Gin)        │
│ 端口: 8080                           │
│ - RESTful API                       │
│ - GORM ORM                          │
└─────────────────────────────────────┘
    ↓ 数据库查询
┌─────────────────────────────────────┐
│ MySQL Container (MySQL 8.0)         │
│ 端口: 3306                           │
│ - 数据存储                           │
│ - 自动迁移                           │
└─────────────────────────────────────┘
    ↓ 持久化
┌─────────────────────────────────────┐
│ Docker Volume (mysql_data)          │
│ - 数据不会因容器删除而丢失           │
└─────────────────────────────────────┘
```

### 文件结构

```
simple_be_fe_mysql_project/
├── docker-compose.yml          # Docker 编排配置（总指挥）
├── README.md                   # 项目说明
│
├── backend/                    # Go 后端
│   ├── main.go                # 主程序入口
│   ├── config/
│   │   └── config.go          # 配置管理（环境变量）
│   ├── database/
│   │   └── db.go              # 数据库连接和自动迁移
│   ├── models/
│   │   └── user.go            # 用户数据模型
│   ├── handlers/
│   │   └── user_handler.go    # API 处理器（CRUD）
│   ├── go.mod                 # Go 依赖管理
│   ├── go.sum                 # 依赖校验文件
│   ├── .env                   # 环境变量配置
│   ├── Dockerfile             # 后端镜像构建配置
│   └── ENV_CONFIG.md          # 环境变量说明
│
└── frontend/                   # Vue 前端
    ├── src/
    │   ├── App.vue           # 根组件
    │   ├── main.js           # 入口文件
    │   └── components/
    │       └── UserList.vue  # 用户管理组件
    ├── index.html            # HTML 模板
    ├── package.json          # 前端依赖
    ├── vite.config.js        # Vite 配置
    ├── nginx.conf            # Nginx 配置
    ├── Dockerfile            # 前端镜像构建配置
    └── .gitignore            # Git 忽略文件
```

---

## 快速开始

### 前置要求

- Docker Desktop 已安装并运行
- 端口 80、3306、8080 未被占用

### 启动项目

```bash
# 1. 进入项目目录
cd /Users/gaofei.zuo/Desktop/go/personal_project/simple_be_fe_mysql_project

# 2. 启动所有服务
docker-compose up -d --build

# 3. 查看启动状态
docker-compose ps

# 应该看到 3 个容器都是 Up 状态：
# crud_mysql       Up    0.0.0.0:3306->3306/tcp
# crud_backend     Up    0.0.0.0:8080->8080/tcp
# crud_frontend    Up    0.0.0.0:80->80/tcp

# 4. 查看日志（可选）
docker-compose logs -f

# 5. 访问应用
# 前端: http://localhost
# 后端: http://localhost:8080/health
```

### 停止项目

```bash
# 停止但保留数据
docker-compose down

# 停止并删除所有数据（⚠️ 谨慎使用）
docker-compose down -v
```

---

## 开发模式

### 🎯 两种开发模式对比

#### 模式 1：完全 Docker 部署

**适用场景：** 最终测试、生产部署

```bash
# 启动所有容器
docker-compose up -d --build

# 访问
open http://localhost
```

**缺点：**
- ❌ 每次修改前端代码需要重新构建（2-5 分钟）
- ❌ 没有热更新
- ❌ 开发效率低

**优点：**
- ✅ 最接近生产环境
- ✅ 测试完整部署流程

---

#### 模式 2：本地开发 + Docker 后端（推荐）⭐

**适用场景：** 日常开发

```bash
# === 终端 1：启动后端 ===
docker-compose up -d backend mysql

# === 终端 2：本地运行前端 ===
cd frontend
npm install  # 首次需要
npm run dev

# 访问
open http://localhost:5173
```

**优点：**
- ✅ 热更新（修改代码立即生效，1-2 秒）
- ✅ 开发效率极高（效率提升 20-50 倍）
- ✅ 方便调试

**前端代码自动适配：**
```javascript
// 开发模式：访问 http://localhost:8080/api
// 生产模式：访问 /api（通过 Nginx 代理）
const API_BASE_URL = import.meta.env.DEV 
    ? 'http://localhost:8080/api' 
    : '/api'
```

---

### 推荐的工作流程

```
日常开发（90% 时间）
├── docker-compose up -d backend mysql
├── cd frontend && npm run dev
└── 修改代码 → 立即看到效果 ✨

阶段性测试（10% 时间）
├── docker-compose down
├── docker-compose up -d --build
└── 访问 http://localhost 测试完整部署
```

---

## 常见问题和解决方案

### 1. Go 依赖下载失败

**问题：** 无法连接到 proxy.golang.org

**解决方案：** 使用国内镜像

```dockerfile
# backend/Dockerfile
ENV GOPROXY=https://goproxy.cn,https://goproxy.io,direct
```

---

### 2. API 调用 403 Forbidden

**问题：** CORS 跨域问题或 API 地址配置错误

**原因分析：**
```
前端请求：http://localhost:8080/api/users
当前页面：http://localhost (端口 80)
浏览器判断：跨域！→ 403 Forbidden
```

**解决方案 1：** 使用相对路径（推荐）

```javascript
// frontend/src/components/UserList.vue
const API_BASE_URL = '/api'  // 通过 Nginx 代理

// 请求流程：
// 浏览器 → http://localhost/api/users
//        ↓ (同域)
//     Nginx 代理
//        ↓
//     Backend (http://backend:8080)
```

**解决方案 2：** 配置 CORS

```go
// backend/main.go
r.Use(cors.New(cors.Config{
    AllowOrigins: []string{
        "http://localhost",        // Docker 前端
        "http://localhost:80",     
        "http://localhost:5173",   // Vite 开发
    },
    AllowMethods:     []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"},
    AllowHeaders:     []string{"Origin", "Content-Type", "Accept"},
    AllowCredentials: true,
}))
```

**CORS 配置说明：**
- `AllowOrigins`：允许的请求来源（前端地址）
- 不需要配置后端自己的端口（8080）
- 配置的是"谁可以访问我"，而不是"我的地址是什么"

---

### 3. MySQL 表自动创建机制

**问题：** 数据库表是怎么创建的？

**答案：** GORM 自动迁移

**流程：**
```
1. Backend 容器启动
   ↓
2. 执行 main.go → database.InitDB()
   ↓
3. 连接 MySQL
   ↓
4. 执行 DB.AutoMigrate(&models.User{})
   ↓
5. GORM 检查 users 表是否存在
   ↓
6. 如果不存在，根据 User 结构体自动生成 CREATE TABLE SQL
   ↓
7. 在 MySQL 中创建 users 表
```

**代码位置：**
```go
// backend/database/db.go 第 33 行
if err := DB.AutoMigrate(&models.User{}); err != nil {
    log.Fatalf("Failed to migrate database: %v", err)
}
```

**表结构定义：**
```go
// backend/models/user.go
type User struct {
    ID        uint           `gorm:"primarykey"`
    Name      string         `gorm:"not null;size:100"`
    Email     string         `gorm:"not null;unique;size:100"`
    Age       int            `gorm:"not null"`
    CreatedAt time.Time
    UpdatedAt time.Time
    DeletedAt gorm.DeletedAt `gorm:"index"`
}
```

**GORM 标签映射：**
| 标签 | SQL 结果 |
|------|----------|
| `primarykey` | PRIMARY KEY, AUTO_INCREMENT |
| `not null` | NOT NULL |
| `unique` | UNIQUE KEY |
| `size:100` | VARCHAR(100) |
| `index` | KEY idx_users_deleted_at |

---

### 4. 端口被占用

**问题：** 端口冲突错误

**查看端口占用：**
```bash
# macOS/Linux
lsof -i :80
lsof -i :8080
lsof -i :3306

# Windows
netstat -ano | findstr :80
```

**解决方案：** 修改端口映射

```yaml
# docker-compose.yml
services:
  frontend:
    ports:
      - "8081:80"  # 改成 8081
  
  backend:
    ports:
      - "8082:8080"  # 改成 8082
  
  mysql:
    ports:
      - "3307:3306"  # 改成 3307
```

---

### 5. Volume 数据持久化

**问题：** 数据存在哪里？

**答案：** Docker 管理的 Volume 中

**查看 Volume：**
```bash
# 列出所有 Volume
docker volume ls

# 查看详细信息
docker volume inspect simple_be_fe_mysql_project_mysql_data
```

**数据位置：**
```
macOS: Docker 虚拟机内部
Linux: /var/lib/docker/volumes/项目名_mysql_data/_data
Windows: C:\ProgramData\docker\volumes\项目名_mysql_data\_data
```

**生命周期：**
```
docker-compose up    → 创建 Volume
docker-compose down  → Volume 保留（数据安全）
docker-compose down -v → Volume 删除（⚠️ 数据丢失）
```

**验证数据持久化：**
```bash
# 1. 添加数据
# 2. 停止容器
docker-compose down
# 3. 重新启动
docker-compose up -d
# 4. 数据还在！✅
```

---

## Docker 命令参考

### 项目管理命令

```bash
# === 启动和停止 ===
docker-compose up -d              # 启动所有服务（后台）
docker-compose up                 # 启动并查看日志
docker-compose up -d --build      # 重新构建并启动
docker-compose down               # 停止并删除容器
docker-compose down -v            # 停止并删除容器+数据卷

# === 查看状态 ===
docker-compose ps                 # 查看项目容器状态
docker-compose images             # 查看项目镜像
docker-compose logs -f            # 查看所有日志
docker-compose logs -f backend    # 查看特定服务日志

# === 重启服务 ===
docker-compose restart            # 重启所有服务
docker-compose restart backend    # 重启特定服务

# === 单独管理服务 ===
docker-compose up -d mysql        # 只启动 MySQL
docker-compose up -d backend mysql # 启动后端和 MySQL
docker-compose stop frontend      # 停止前端
```

### 容器管理命令

```bash
# === 查看容器 ===
docker ps                         # 查看运行中的容器
docker ps -a                      # 查看所有容器（包括停止的）
docker ps -a | grep crud_         # 过滤项目容器

# === 进入容器 ===
docker exec -it crud_backend sh   # 进入后端容器
docker exec -it crud_frontend sh  # 进入前端容器
docker exec -it crud_mysql bash   # 进入 MySQL 容器

# === 查看容器日志 ===
docker logs crud_backend          # 查看后端日志
docker logs -f crud_backend       # 实时查看日志
docker logs --tail 100 crud_backend # 查看最后 100 行

# === 容器资源监控 ===
docker stats                      # 查看所有容器资源占用
docker stats crud_mysql crud_backend crud_frontend
```

### 镜像管理命令

```bash
# === 查看镜像 ===
docker images                     # 查看所有镜像
docker images | grep simple_be_fe # 过滤项目镜像

# === 删除镜像 ===
docker rmi <image_id>            # 删除单个镜像
docker rmi simple_be_fe_mysql_project_backend
docker-compose down --rmi all    # 删除项目所有镜像

# === 清理未使用的镜像 ===
docker image prune               # 清理悬空镜像
docker image prune -a            # 清理所有未使用的镜像
```

### Volume 管理命令

```bash
# === 查看 Volume ===
docker volume ls                 # 列出所有 Volume
docker volume ls | grep mysql    # 过滤 MySQL Volume

# === 查看详情 ===
docker volume inspect simple_be_fe_mysql_project_mysql_data

# === 备份 Volume ===
docker run --rm \
  -v simple_be_fe_mysql_project_mysql_data:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/mysql_backup.tar.gz -C /data .

# === 恢复 Volume ===
docker run --rm \
  -v simple_be_fe_mysql_project_mysql_data:/data \
  -v $(pwd):/backup \
  alpine tar xzf /backup/mysql_backup.tar.gz -C /data

# === 删除 Volume ===
docker volume rm simple_be_fe_mysql_project_mysql_data
docker volume prune              # 清理未使用的 Volume
```

### 系统清理命令

```bash
# === 清理资源 ===
docker system df                 # 查看 Docker 占用空间
docker system prune              # 清理未使用资源
docker system prune -a           # 清理所有未使用资源
docker system prune -a --volumes # 清理包括 Volume
```

### 查找项目资源

```bash
# === 通过项目名过滤 ===
# 容器
docker ps -a --filter "label=com.docker.compose.project=simple_be_fe_mysql_project"

# 镜像
docker images --filter "label=com.docker.compose.project=simple_be_fe_mysql_project"

# 网络
docker network ls | grep simple_be_fe_mysql_project

# Volume
docker volume ls | grep simple_be_fe_mysql_project
```

---

## 数据库管理

### Navicat 连接配置

```
连接名:    Docker MySQL CRUD
主机:      localhost
端口:      3306
用户名:    root
密码:      password
数据库:    crud_db
```

### 命令行连接

```bash
# 方法 1：从宿主机连接（需要 MySQL 客户端）
mysql -h 127.0.0.1 -P 3306 -u root -ppassword crud_db

# 方法 2：进入容器后连接
docker exec -it crud_mysql mysql -uroot -ppassword crud_db
```

### 常用 SQL 操作

```sql
-- 切换数据库
USE crud_db;

-- 查看所有表
SHOW TABLES;

-- 查看表结构
DESC users;

-- 查看建表语句
SHOW CREATE TABLE users;

-- 查询数据
SELECT * FROM users;

-- 插入测试数据
INSERT INTO users (name, email, age, created_at, updated_at) 
VALUES ('张三', 'zhangsan@example.com', 25, NOW(), NOW());

-- 更新数据
UPDATE users SET age = 26 WHERE email = 'zhangsan@example.com';

-- 删除数据
DELETE FROM users WHERE email = 'zhangsan@example.com';

-- 查看数据库大小
SELECT 
    table_schema AS 'Database',
    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)'
FROM information_schema.tables
WHERE table_schema = 'crud_db';
```

### 数据库备份和恢复

```bash
# === 备份 ===
# 导出整个数据库
docker exec crud_mysql mysqldump -uroot -ppassword crud_db > backup.sql

# 导出单个表
docker exec crud_mysql mysqldump -uroot -ppassword crud_db users > users_backup.sql

# === 恢复 ===
# 恢复数据库
docker exec -i crud_mysql mysql -uroot -ppassword crud_db < backup.sql

# 恢复单个表
docker exec -i crud_mysql mysql -uroot -ppassword crud_db < users_backup.sql
```

---

## 最佳实践

### 开发建议

1. **日常开发使用本地模式**
   ```bash
   # 后端用 Docker
   docker-compose up -d backend mysql
   
   # 前端本地运行（热更新）
   cd frontend && npm run dev
   ```

2. **定期测试完整部署**
   ```bash
   # 每天或每周测试一次
   docker-compose up -d --build
   ```

3. **使用 Git 版本控制**
   ```bash
   git init
   git add .
   git commit -m "feat: initial commit"
   ```

### 环境变量管理

**后端环境变量：**
```bash
# backend/.env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=password
DB_NAME=crud_db
SERVER_PORT=8080
```

**注意：**
- `.env` 文件已添加到 `.gitignore`
- 不要提交敏感信息到 Git
- 生产环境使用不同的密码

### 代码修改后的重新构建

```bash
# 前端代码修改
docker-compose up -d --build frontend

# 后端代码修改
docker-compose up -d --build backend

# 配置文件修改（docker-compose.yml）
docker-compose down
docker-compose up -d --build
```

### 性能优化

1. **使用多阶段构建**（已实现）
   - 构建阶段：包含编译工具
   - 运行阶段：只包含运行时必需文件
   - 大幅减小镜像体积

2. **利用 Docker 缓存**
   ```dockerfile
   # 先复制依赖文件（很少变化）
   COPY go.mod go.sum ./
   RUN go mod download
   
   # 再复制源代码（经常变化）
   COPY . .
   ```

3. **使用 .dockerignore**
   ```
   node_modules/
   .git/
   *.log
   .DS_Store
   ```

### 安全建议

1. **不要使用默认密码（生产环境）**
2. **最小权限原则**
3. **定期更新依赖和镜像**
4. **不要暴露不必要的端口**
5. **使用环境变量存储敏感信息**

---

## 故障排查

### 容器无法启动

```bash
# 1. 查看详细日志
docker-compose logs backend

# 2. 查看容器状态
docker-compose ps

# 3. 检查端口占用
lsof -i :8080

# 4. 重新构建
docker-compose up -d --build
```

### 数据库连接失败

```bash
# 1. 检查 MySQL 是否启动
docker-compose ps | grep mysql

# 2. 查看 MySQL 日志
docker-compose logs mysql

# 3. 测试连接
docker exec crud_mysql mysqladmin ping -h localhost

# 4. 检查网络
docker exec crud_backend ping mysql
```

### 前端无法访问后端

```bash
# 1. 检查后端健康状态
curl http://localhost:8080/health

# 2. 检查 Nginx 配置
docker exec crud_frontend cat /etc/nginx/conf.d/default.conf

# 3. 测试 Nginx 配置
docker exec crud_frontend nginx -t

# 4. 查看浏览器控制台错误
# 打开 F12 查看 Network 和 Console
```

---

## API 接口文档

### 用户相关接口

| 方法 | 路径 | 说明 | 请求体 | 响应 |
|------|------|------|--------|------|
| GET | `/api/users` | 获取所有用户 | 无 | `{"data": [users]}` |
| GET | `/api/users/:id` | 获取单个用户 | 无 | `{"data": user}` |
| POST | `/api/users` | 创建用户 | `{name, email, age}` | `{"data": user}` |
| PUT | `/api/users/:id` | 更新用户 | `{name, email, age}` | `{"data": user}` |
| DELETE | `/api/users/:id` | 删除用户 | 无 | `{"message": "success"}` |

### 请求示例

**创建用户：**
```bash
curl -X POST http://localhost:8080/api/users \
  -H "Content-Type: application/json" \
  -d '{
    "name": "张三",
    "email": "zhangsan@example.com",
    "age": 25
  }'
```

**获取所有用户：**
```bash
curl http://localhost:8080/api/users
```

**更新用户：**
```bash
curl -X PUT http://localhost:8080/api/users/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "李四",
    "email": "lisi@example.com",
    "age": 30
  }'
```

**删除用户：**
```bash
curl -X DELETE http://localhost:8080/api/users/1
```

---

## 学习收获

### Docker 核心认知

✅ **镜像和容器的区别**
- 镜像是模板，容器是实例
- 一个镜像可以创建多个容器
- 容器之间完全隔离

✅ **数据持久化**
- Volume 独立于容器生命周期
- 删除容器不会丢失数据（除非加 -v 参数）
- Volume 存储在 Docker 管理的目录

✅ **端口映射和网络隔离**
- 容器有自己的网络命名空间
- 需要通过端口映射才能从宿主机访问
- 容器间通过 Docker 网络通信（不需要端口映射）

✅ **多项目并存**
- 每个项目有独立的容器
- 可以共用相同的镜像（节省空间）
- 需要避免端口冲突

### 全栈开发技能

✅ **前后端分离架构**
✅ **RESTful API 设计**
✅ **CORS 跨域处理**
✅ **数据库 ORM 使用**
✅ **容器化部署**
✅ **Nginx 反向代理配置**

### 开发效率提升

✅ **本地开发 + Docker 后端（20-50 倍效率提升）**
✅ **热更新实时预览**
✅ **环境变量管理**
✅ **数据库可视化管理**

---

## 后续扩展方向

### 功能增强
- [ ] 用户搜索和筛选
- [ ] 分页功能
- [ ] 用户头像上传
- [ ] 批量操作
- [ ] 导出 CSV
- [ ] 数据统计图表

### 技术优化
- [ ] JWT 身份验证
- [ ] Redis 缓存
- [ ] API 限流
- [ ] 日志系统
- [ ] 单元测试
- [ ] 集成测试

### 部署优化
- [ ] HTTPS 配置
- [ ] CI/CD 流水线
- [ ] 健康检查优化
- [ ] 自动备份脚本
- [ ] 监控和告警
- [ ] 负载均衡

---

## 参考资源

### 官方文档
- [Docker 官方文档](https://docs.docker.com/)
- [Docker Compose 文档](https://docs.docker.com/compose/)
- [Go 官方文档](https://go.dev/doc/)
- [Vue 3 文档](https://vuejs.org/)
- [Gin 框架文档](https://gin-gonic.com/)
- [GORM 文档](https://gorm.io/)

### 工具
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Navicat](https://www.navicat.com/)
- [Postman](https://www.postman.com/) - API 测试
- [VS Code](https://code.visualstudio.com/)

---

## 总结

这个项目完整展示了现代 Web 开发的最佳实践：

✅ **前后端分离架构**
✅ **容器化部署**
✅ **数据持久化**
✅ **开发生产环境分离**
✅ **API 文档化**
✅ **可视化管理工具**

通过这个项目，我深入理解了：
- Docker 的核心概念（镜像、容器、Volume）
- 容器间的网络通信
- 数据持久化机制
- 跨域问题的解决
- 开发和生产环境的差异
- 高效的开发工作流程

这是一个可以作为模板的全栈项目，为后续开发打下了坚实的基础！

---

*文档创建日期: 2024-11-20*
*最后更新: 2024-11-20*

