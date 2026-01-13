@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

set "root=%~dp0"
if "%root:~-1%"=="\" set "root=%root:~0,-1%"
set "output=%root%\文件目录.txt"
set "file_count=0"
set "dir_count=0"
set "start_time=%date% %time%"

echo 开始扫描目录：%root% > "%output%"
echo. >> "%output%"

:: 先获取总数（文件和目录的数量）
set "total_items=0"
for /f %%i in ('dir /s /b /a "%root%" 2^>nul ^| find /c ":"') do set "total_items=%%i"

:: 开始递归扫描和输出
call :scan_dir "%root%" ""

echo. >> "%output%"
echo 扫描完成。 >> "%output%"
echo 开始时间：%start_time% >> "%output%"
echo 结束时间：%date% %time% >> "%output%"
echo 文件数量：%file_count% >> "%output%"
echo 目录数量：%dir_count% >> "%output%"

:: 计算总大小
for /f "tokens=*" %%i in ('dir /s /a-d "%root%" 2^>nul ^| find "File(s)"') do set "summary=%%i"
for /f "tokens=3 delims= " %%a in ("!summary!") do set "total_bytes=%%a"
set "total_bytes=!total_bytes:,=!"
if not defined total_bytes set "total_bytes=0"

echo 总大小：!total_bytes! 字节 >> "%output%"

echo 扫描完成。输出已保存到 %output%
goto :eof

:scan_dir
set "current=%~1"
set "prefix=%~2"

:: 获取子目录列表（排序）
set "dirs="
for /f "delims=" %%d in ('dir /b /ad /on "%current%" 2^>nul') do set "dirs=!dirs! "%%d""

:: 获取文件列表（排序）
set "files="
for /f "delims=" %%f in ('dir /b /a-d /on "%current%" 2^>nul') do set "files=!files! "%%f""

:: 计算总子项数
set "item_count=0"
for %%i in (!dirs! !files!) do set /a item_count+=1

set "item_index=0"
for %%i in (!dirs! !files!) do (
    set /a item_index+=1
    set "item=%%~i"
    
    if !item_index! equ !item_count! (
        set "branch=└─"
        set "next_prefix=%prefix%   "
    ) else (
        set "branch=├─"
        set "next_prefix=%prefix%│  "
    )
    
    if exist "%current%\!item!\" (
        :: 目录
        set /a dir_count+=1
        echo %prefix%%branch%📁 !item! >> "%output%"
        call :scan_dir "%current%\!item!" "%next_prefix%"
    ) else (
        :: 文件
        set /a file_count+=1
        set "size=0"
        for %%s in ("%current%\!item!") do set "size=%%~zs"
        if not defined size set "size=0"
        if "!size!"=="" set "size=0"
        call :format_size !size!
        echo %prefix%%branch%📄 !item! !formatted_size! >> "%output%"
    )
    
    :: 更新进度
    set /a processed=!file_count! + !dir_count!
    if !total_items! gtr 0 (
        set /a progress=!processed! * 100 / !total_items!
        title 扫描进度：!progress!%%
    )
)
goto :eof

:format_size
set "bytes=%1"
if %bytes% geq 4294967296 (
    set "formatted_size=(%bytes% 字节)"
    goto :eof
)
set /a "kb=%bytes%/1024"
set /a "mb=%bytes%/1048576"
set /a "gb=%bytes%/1073741824"
if %bytes% lss 1024 (
    set "formatted_size=(%bytes% 字节)"
    goto :eof
)
if %bytes% lss 1048576 (
    set "formatted_size=(%kb% KB)"
    goto :eof
)
if %bytes% lss 1073741824 (
    set "formatted_size=(%mb% MB)"
    goto :eof
)
set "formatted_size=(%gb% GB)"
goto :eof