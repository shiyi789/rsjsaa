
@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
echo =============================================
echo  一键启动：如是心具身智能机器人训练平台（演示）
echo =============================================
cd /d "%~dp0"

:: 1) 检查 python
where python >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo 未检测到 Python，本脚本将自动下载并安装 Python 3.12.10（可能需要管理员权限）...
    set PY_INSTALLER=python-3.12.10-amd64.exe
    if not exist "%PY_INSTALLER%" (
        echo 正在下载 Python 安装包...
        powershell -Command "Invoke-WebRequest 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe' -OutFile '%PY_INSTALLER%'" 2>nul
        if %ERRORLEVEL% neq 0 (
            echo 下载失败，请手动访问 https://www.python.org/downloads/windows/ 下载并安装。
            pause
            exit /b 1
        )
    )
    echo 以静默模式安装 Python（可能需要管理员权限）...
    "%PY_INSTALLER%" /quiet InstallAllUsers=1 PrependPath=1
    if %ERRORLEVEL% neq 0 (
        echo Python 安装可能失败或需要管理员权限，请以管理员身份手动运行安装程序。
        pause
        exit /b 1
    )
    echo Python 安装完成。
) else (
    for /f "tokens=2 delims= " %%a in ('python --version 2^>nul') do set PV=%%a
    echo 检测到 Python %PV%
)

:: 2) 创建虚拟环境（项目本地）
if not exist "venv\Scripts\activate.bat" (
    echo 正在创建虚拟环境...
    python -m venv venv
)

call venv\Scripts\activate.bat

:: 3) 安装依赖
echo 正在安装 Python 依赖（来自 app/requirements.txt）... 
pip install --upgrade pip setuptools wheel
pip install -r app\requirements.txt

:: 4) 启动演示程序
echo 启动演示 Web 界面（Gradio）...
start "" cmd /k "cd /d %~dp0app && call ..\venv\Scripts\activate.bat && python main.py"

echo 启动完成。浏览器打开 http://127.0.0.1:7860 即可访问（如未自动打开，请手动访问）。
pause
