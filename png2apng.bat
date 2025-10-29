@echo off
@REM 序列帧的命名请补零
setlocal enabledelayedexpansion

REM 设置参数
set "INPUT_FOLDERS=input\*"       REM 输入文件夹通配符
set "FPS=10"                      REM 帧率，FPS值
set "LOOP=0"                      REM 循环参数，0=无线循环
set "PNGQUANT_QUALITY=70-80"      REM 压缩质量范围

REM 添加文件夹路径设置
set "INPUT_BASE=input"
set "COMPRESSED_BASE=compressed"
set "OUTPUT_BASE=output"

REM 创建必要文件夹
if not exist "%INPUT_BASE%" mkdir "%INPUT_BASE%"
if not exist "%COMPRESSED_BASE%" mkdir "%COMPRESSED_BASE%"
if not exist "%OUTPUT_BASE%" mkdir "%OUTPUT_BASE%"

REM 计数器初始化
set counter=1

echo 当前目录：%cd%
echo.

for /D %%d in (%INPUT_FOLDERS%) do (
    if /i not "%%d"=="%~nx0" (
        echo 正在处理文件夹: %%d

        REM 1. 创建压缩文件夹（使用temp001、temp002...命名）
        set "COMPRESSED_FOLDER=%COMPRESSED_BASE%\temp!counter!"
        if !counter! lss 10 (
            set "COMPRESSED_FOLDER=%COMPRESSED_BASE%\temp00!counter!"
        ) else if !counter! lss 100 (
            set "COMPRESSED_FOLDER=%COMPRESSED_BASE%\temp0!counter!"
        )
        set /a counter+=1
        
        if not exist "!COMPRESSED_FOLDER!" mkdir "!COMPRESSED_FOLDER!"
        
        REM 2. 压缩PNG图片（使用001.png、002.png、003.png...命名）
        echo 正在压缩PNG...
        set file_counter=1
        for %%f in ("%%d\*.png") do (
            set "new_name=!file_counter!"
            if !file_counter! lss 10 (
                set "new_name=00!file_counter!"
            ) else if !file_counter! lss 100 (
                set "new_name=0!file_counter!"
            ) else (
                set "new_name=!file_counter!"
            )
            set /a file_counter+=1
            copy "%%f" "!COMPRESSED_FOLDER!\!new_name!.png" >nul
            pngquant "!COMPRESSED_FOLDER!\!new_name!.png" --quality %PNGQUANT_QUALITY% --speed 1 -f --ext .png
        )

        REM 3. 合成APNG动画，并输出到output文件夹
        echo 正在合成APNG，FPS=%FPS%...
        REM 提取原始文件夹名作为输出文件名
        for %%n in ("%%d") do set "folder_name=%%~nn"
        apngasm64 "%OUTPUT_BASE%\!folder_name!.png" "!COMPRESSED_FOLDER!\*.png" 1 %FPS% -l%LOOP% --force

        REM 检查结果
        if exist "%OUTPUT_BASE%\!folder_name!.png" (
            echo 成功生成APNG: %OUTPUT_BASE%\!folder_name!.png
        ) else (
            echo [错误] 生成失败，请检查 "!COMPRESSED_FOLDER!\" 是否存在 PNG 文件
        )
        echo.
    )
)
echo 运行结束，请检查output文件夹。
pause