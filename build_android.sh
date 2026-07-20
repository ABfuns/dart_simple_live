#!/bin/bash

# Simple Live Android Build Script - macOS/Linux
# 打包 Android APK 完整脚本 (可视化版本)

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 进度条函数
show_progress() {
    local current=$1
    local total=$2
    local width=50
    local percentage=$((current * 100 / total))
    local filled=$((width * current / total))
    
    printf "\r${BLUE}["
    printf "%${filled}s" | tr ' ' '='
    printf "%$((width - filled))s" | tr ' ' '-'
    printf "]${NC} ${YELLOW}%3d%%${NC}" "$percentage"
}

print_header() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}   Simple Live Android 打包工具 v1.0   ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
    echo ""
}

print_step() {
    local step=$1
    local total=$2
    local msg=$3
    echo ""
    echo -e "${GREEN}[步骤 $step/$total]${NC} ${msg}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# 主程序
print_header

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
APP_DIR="$SCRIPT_DIR/simple_live_app"
ANDROID_DIR="$APP_DIR/android"
KEY_FILE="$ANDROID_DIR/key.jks"
OUTPUT_APK="$APP_DIR/build/app/outputs/flutter-apk/app-release.apk"

print_info "项目目录: $APP_DIR"
echo ""

# ============ 步骤 1: 生成签名密钥 ============
print_step 1 5 "生成签名密钥"

if [ ! -f "$KEY_FILE" ]; then
    print_info "签名密钥不存在，正在生成中..."
    show_progress 0 3
    sleep 1
    
    keytool -genkey -v -keystore "$KEY_FILE" \
        -keyalg RSA -keysize 2048 -validity 10000 \
        -alias simplelive \
        -keypass simplelive2024 \
        -storepass simplelive2024 \
        -dname "CN=SimpleLive, OU=Development, O=SimpleLive, L=China, ST=China, C=CN" > /dev/null 2>&1
    
    show_progress 3 3
    echo ""
    print_success "签名密钥生成成功"
else
    print_success "签名密钥已存在，跳过生成"
fi

# ============ 步骤 2: 获取依赖 ============
print_step 2 5 "获取项目依赖"

print_info "进入项目目录: $APP_DIR"
cd "$APP_DIR"

print_info "运行 flutter pub get..."
show_progress 0 3
sleep 1
flutter pub get > /dev/null 2>&1
show_progress 3 3
echo ""
print_success "依赖获取完成"

# ============ 步骤 3: 清理旧构建 ============
print_step 3 5 "清理旧构建文件"

print_info "正在清理构建缓存..."
show_progress 0 2
flutter clean > /dev/null 2>&1
show_progress 2 2
echo ""
print_success "旧构建文件清理完成"

# ============ 步骤 4: 构建 APK ============
print_step 4 5 "构建 APK 文件"

print_info "编译中（这可能需要 5-15 分钟，请耐心等待）..."
flutter build apk --release --target-platform=android-arm64

print_success "APK 构建完成"

# ============ 步骤 5: 验证输出 ============
print_step 5 5 "验证输出文件"

if [ -f "$OUTPUT_APK" ]; then
    FILE_SIZE=$(du -h "$OUTPUT_APK" | cut -f1)
    print_success "APK 文件已生成"
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}         📦 打包完成，请查看下方内容 📦        ${BLUE}║${NC}"
    echo -e "${BLUE}╠════════════════════════════════════════════╣${NC}"
    echo -e "${BLUE}║${NC} ${GREEN}✓ APK 文件已生成${NC}"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${YELLOW}文件名:${NC} app-release.apk"
    echo -e "${BLUE}║${NC}   ${YELLOW}文件大小:${NC} $FILE_SIZE"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${YELLOW}完整路径:${NC}"
    echo -e "${BLUE}║${NC}   $OUTPUT_APK"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}╠════════════════════════════════════════════╣${NC}"
    echo -e "${BLUE}║${NC}   ${YELLOW}📱 获取 APK 文件的方式:${NC}"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${GREEN}方式 1 - 直接复制:${NC}"
    echo -e "${BLUE}║${NC}   cp \"$OUTPUT_APK\" ~/"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${GREEN}方式 2 - GitHub 下载:${NC}"
    echo -e "${BLUE}║${NC}   访问: https://github.com/ABfuns/dart_simple_live"
    echo -e "${BLUE}║${NC}   进入: simple_live_app/build/app/outputs/flutter-apk/"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${GREEN}方式 3 - ADB 安装到手机:${NC}"
    echo -e "${BLUE}║${NC}   adb install -r \"$OUTPUT_APK\""
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${GREEN}方式 4 - 邮件发送:${NC}"
    echo -e "${BLUE}║${NC}   将 APK 文件通过邮件发送到手机"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}   ${GREEN}方式 5 - 云盘上传:${NC}"
    echo -e "${BLUE}║${NC}   上传到百度网盘、OneDrive 等云服务"
    echo -e "${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
    echo ""
else
    print_error "APK 文件生成失败"
    echo -e "${RED}请检查构建日志中的错误信息${NC}"
    exit 1
fi

echo ""
