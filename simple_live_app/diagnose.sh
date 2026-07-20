#!/bin/bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}════════════════════════════════════════════${NC}"
echo -e "${BLUE}  打包诊断工具 - 查找失败原因${NC}"
echo -e "${BLUE}════════════════════════════════════════════${NC}"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
APP_DIR="$SCRIPT_DIR/simple_live_app"

echo -e "${YELLOW}[1]${NC} 检查 Flutter 版本..."
flutter --version
echo ""

echo -e "${YELLOW}[2]${NC} 检查 Java 版本..."
java -version
echo ""

echo -e "${YELLOW}[3]${NC} 清理所有缓存..."
cd "$APP_DIR"
rm -rf build/ .dart_tool/ pubspec.lock
flutter clean
echo -e "${GREEN}✓ 清理完成${NC}"
echo ""

echo -e "${YELLOW}[4]${NC} 获取依赖..."
flutter pub get --no-example
echo -e "${GREEN}✓ 依赖获取完成${NC}"
echo ""

echo -e "${YELLOW}[5]${NC} 运行 flutter doctor..."
flutter doctor -v
echo ""

echo -e "${YELLOW}[6]${NC} 检查 Android 项目配置..."
cd "$APP_DIR/android"
echo "gradle版本检查..."
cat settings.gradle.kts | grep -i "version"
echo ""

echo -e "${YELLOW}[7]${NC} 尝试构建 (调试模式)..."
cd "$APP_DIR"
echo "运行: flutter build apk --debug -v"
echo "日志将保存到 build_debug.log"
flutter build apk --debug -v 2>&1 | tee build_debug.log

if [ -f "build/app/outputs/flutter-apk/app-debug.apk" ]; then
    echo -e "${GREEN}✓ 调试版本构建成功！${NC}"
else
    echo -e "${RED}✗ 调试版本构建失败${NC}"
    echo -e "${YELLOW}错误日志：${NC}"
    tail -100 build_debug.log
fi
