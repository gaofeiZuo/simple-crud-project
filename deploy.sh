#!/bin/bash

# 服务器部署脚本
# 使用方法: ./deploy.sh

echo "🚀 开始部署项目..."

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 设置你的 Docker Hub 用户名
DOCKER_USER="gaofei211"

echo -e "${YELLOW}1. 登录 Docker Hub...${NC}"
docker login

echo -e "${YELLOW}2. 构建镜像...${NC}"
docker-compose build

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 构建失败！${NC}"
    exit 1
fi

echo -e "${GREEN}✅ 构建成功！${NC}"

echo -e "${YELLOW}3. 推送镜像到 Docker Hub...${NC}"
docker-compose push

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 推送失败！${NC}"
    exit 1
fi

echo -e "${GREEN}✅ 推送成功！${NC}"

echo ""
echo -e "${GREEN}🎉 本地操作完成！${NC}"
echo ""
echo "接下来在服务器上执行："
echo "1. 上传 docker-compose.yml 到服务器"
echo "2. 上传 .env 文件到服务器（或在服务器上手动创建）"
echo "3. 运行: docker-compose pull"
echo "4. 运行: docker-compose up -d"
echo ""
echo "访问你的服务器 IP 即可看到应用！"
echo ""
echo "详细部署步骤请查看: DEPLOYMENT.md"

