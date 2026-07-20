@echo off
REM Simple Live Android Build Script for Windows
REM Windows 打包脚本

setlocal enabledelayedexpansion

echo ================================
echo Simple Live Android 打包脚本
echo ================================

REM 获取脚本所在目录
set SCRIPT_DIR=%~dp0
set APP_DIR=%SCRIPT_DIR%simple_live_app
set ANDROID_DIR=%APP_DIR%\android

echo.
echo 项目目录: %APP_DIR%
echo.

REM 第1步: 生成签名密钥
echo 步骤 1/4: 生成签名密钥...
if not exist "%ANDROID_DIR%\key.jks" (
    echo 签名密钥不存在，正在生成...
    keytool -genkey -v -keystore "%ANDROID_DIR%\key.jks" ^
        -keyalg RSA -keysize 2048 -validity 10000 ^
        -alias simplelive ^
        -keypass simplelive2024 ^
        -storepass simplelive2024 ^
        -dname "CN=SimpleLive, OU=Development, O=SimpleLive, L=China, ST=China, C=CN"
    echo 签名密钥生成成功
) else (
    echo 签名密钥已存在
)

echo.

REM 第2步: 进入项目目录
echo 步骤 2/4: 获取依赖...
cd /d "%APP_DIR%"
call flutter pub get
echo 依赖获取完成

echo.

REM 第3步: 清理旧构建
echo 步骤 3/4: 清理旧构建文件...
call flutter clean
echo 清理完成

echo.

REM 第4步: 构建 APK
echo 步骤 4/4: 构建 APK...
call flutter build apk --release --target-platform=android-arm64 -v

echo.
echo ================================
echo 打包完成！
echo ================================
echo.
echo APK 文件位置:
echo    %APP_DIR%\build\app\outputs\flutter-apk\app-release.apk
echo.

pause
