#!/bin/bash
set -e

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}════════════════════════════════════════════${NC}"
echo -e "${BLUE}  Simple Live Android 自动打包工具${NC}"
echo -e "${BLUE}════════════════════════════════════════════${NC}"
echo ""

# 获取项目路径
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
APP_DIR="$SCRIPT_DIR/simple_live_app"
ANDROID_DIR="$APP_DIR/android"
KEY_DIR="$ANDROID_DIR"

echo -e "${YELLOW}[1/6]${NC} 检查环境..."
cd "$SCRIPT_DIR"

# 检查 Flutter 是否安装
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}✗ Flutter 未安装${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Flutter 已找到${NC}"

# 检查 Java
if ! command -v keytool &> /dev/null; then
    echo -e "${RED}✗ keytool 未找到，请检查 Java 环境${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Java 环境正确${NC}"

echo ""
echo -e "${YELLOW}[2/6]${NC} 生成签名密钥..."
if [ ! -f "$KEY_DIR/key.jks" ]; then
    echo -e "${BLUE}ℹ 创建签名密钥...${NC}"
    keytool -genkey -v -keystore "$KEY_DIR/key.jks" \
        -keyalg RSA -keysize 2048 -validity 10000 \
        -alias simplelive \
        -keypass simplelive2024 \
        -storepass simplelive2024 \
        -dname "CN=SimpleLive, OU=Dev, O=SimpleLive, L=China, S=China, C=CN" 2>/dev/null || true
    echo -e "${GREEN}✓ 签名密钥已生成${NC}"
else
    echo -e "${GREEN}✓ 签名密钥已存在${NC}"
fi

# 确保 key.properties 存在
if [ ! -f "$KEY_DIR/key.properties" ]; then
    echo -e "${BLUE}ℹ 创建 key.properties...${NC}"
    cat > "$KEY_DIR/key.properties" << EOF
storeFile=key.jks
storePassword=simplelive2024
keyAlias=simplelive
keyPassword=simplelive2024
EOF
    echo -e "${GREEN}✓ key.properties 已创建${NC}"
else
    echo -e "${GREEN}✓ key.properties 已存在${NC}"
fi

echo ""
echo -e "${YELLOW}[3/6]${NC} 进入项目目录并获取依赖..."
cd "$APP_DIR"
echo -e "${BLUE}ℹ 运行 flutter pub get...${NC}"
flutter pub get --no-example
echo -e "${GREEN}✓ 依赖已获取${NC}"

echo ""
echo -e "${YELLOW}[4/6]${NC} 清理旧的构建文件..."
echo -e "${BLUE}ℹ 运行 flutter clean...${NC}"
flutter clean
echo -e "${GREEN}✓ 清理完成${NC}"

echo ""
echo -e "${YELLOW}[5/6]${NC} 构建 APK（这需要 5-15 分钟）..."
echo -e "${BLUE}ℹ 运行 flutter build apk --release...${NC}"
flutter build apk --release

echo ""
echo -e "${YELLOW}[6/6]${NC} 验证输出..."
OUTPUT_FILE="$APP_DIR/build/app/outputs/flutter-apk/app-release.apk"

if [ -f "$OUTPUT_FILE" ]; then
    SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
    echo -e "${GREEN}✓ APK 构建成功！${NC}"
    echo ""
    echo -e "${BLUE}════════════════════════════════════════════${NC}"
    echo -e "${GREEN}📦 打包完成！${NC}"
    echo -e "${BLUE}════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${YELLOW}APK 文件信息：${NC}"
    echo -e "  文件名: app-release.apk"
    echo -e "  大小: $SIZE"
    echo -e "  路径: $OUTPUT_FILE"
    echo ""
    echo -e "${YELLOW}获取文件方式：${NC}"
    echo -e "  ${GREEN}1. 本地路径：${NC}"
    echo -e "     $OUTPUT_FILE"
    echo ""
    echo -e "  ${GREEN}2. 复制到主目录：${NC}"
    echo -e "     cp \"$OUTPUT_FILE\" ~/"
    echo ""
    echo -e "  ${GREEN}3. ADB 安装到手机：${NC}"
    echo -e "     adb install -r \"$OUTPUT_FILE\""
    echo ""
else
    echo -e "${RED}✗ APK 构建失败${NC}"
    exit 1
fi
