@echo off
setlocal
if "%~1"=="" goto usage
set "src=%~f1"
if not exist "%src%\Configure" goto usage
set "dest=%~dp0..\lib\msvc\aarch64"
set "vswhere=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "vs="
for /f "usebackq delims=" %%i in (`"%vswhere%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.ARM64 Microsoft.VisualStudio.Component.VC.Llvm.Clang -property installationPath`) do set "vs=%%i"
if not defined vs (
    echo Cannot find the Visual Studio C++ ARM64 build tools and Clang compiler. 1>&2
    exit /b 1
)
call "%vs%\VC\Auxiliary\Build\vcvarsall.bat" amd64_arm64 || exit /b 1
if /i not "%VSCMD_ARG_TGT_ARCH%"=="arm64" exit /b 1

pushd "%src%" || exit /b 1
set "args=VC-WIN64-CLANGASM-ARM no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests"
if exist makefile (
    perl -I. -Mconfigdata -e "exit(join(q{ }, @{$config{perlargv}}) ne join(q{ }, @ARGV))" %args%
    if errorlevel 1 (
        echo OpenSSL is already configured with different options. Use a fresh source tree. 1>&2
        goto failed
    )
) else (
    perl Configure %args% || goto failed
)
nmake DESTDIR=..\build install_dev || goto failed
if not exist "%dest%\" mkdir "%dest%" || goto failed
for %%i in (libcrypto.lib libssl.lib) do (
    copy /y "%%i" "%dest%\" >nul || goto failed
)
popd
exit /b 0

:failed
popd
exit /b 1

:usage
echo Usage: %~nx0 path\to\openssl-sources 1>&2
exit /b 1
