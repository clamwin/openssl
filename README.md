# OpenSSL 3.5.10 static library - built with Visual Studio 2026 CE, MinGW-w64 (cross)

## Visual Studio (with VS cmd, unpack the archive with Windows 10 tar)

### 32bit

```bat
perl Configure VC-WIN32 no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests
```

```bat
:: Optional for multicore build
set CL=/MP

nmake DESTDIR=..\build install_dev
```

### 64bit

```bat
perl Configure VC-WIN64A no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests
```

```bat
:: Optional for multicore build
set CL=/MP

nmake DESTDIR=..\build install_dev
```

### ARM64 (x64 host)

Install the MSVC ARM64 build tools, C++ Clang Compiler for Windows,
Windows SDK and Strawberry Perl.
Use a separate OpenSSL source tree for each architecture.

Run the helper from this repository's root in a regular command prompt.

```bat
cross\build-arm64.cmd C:\src\ARM64\openssl-3.5.10
```

The script locates Visual Studio with `vswhere`, runs the commands below
and copies `libcrypto.lib` and `libssl.lib` to `lib\msvc\aarch64`.

To build manually with Visual Studio 2026 Community, run these commands
from the OpenSSL source directory in a fresh `cmd.exe` window.

```bat
call "%ProgramFiles%\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" amd64_arm64
perl Configure VC-WIN64-CLANGASM-ARM no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests
nmake DESTDIR=..\build install_dev
```

This target uses `cl.exe` for C and `clang-cl.exe` for ARM64 assembly.
The manual build stages both libraries under `..\build\Program Files\OpenSSL\lib`.

## MinGW (Currently cross-compiled on Linux)

### x86

```sh
./Configure mingw no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests --cross-compile-prefix=i686-w64-mingw32- --prefix=.
make -jX
make DESTDIR=../dist/ install_dev
```

### x86 legacy build (-D\_WIN32\_WINNT=0x0501)

```sh
./Configure mingw no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests no-sse2 --cross-compile-prefix=i686-w64-mingw32- -D_WIN32_WINNT=0x0501 --prefix=.
make -jX
make DESTDIR=../dist-legacy/ install_dev
```

### x86\_x64 (-D\_WIN32\_WINNT=0x0501)

```sh
./Configure mingw64 no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests --cross-compile-prefix=x86_64-w64-mingw32- -D_WIN32_WINNT=0x0501 --prefix=.
make -jX
make DESTDIR=../dist64/ install_dev
```

### ARM64 (LLVM-MinGW)

Put LLVM-MinGW's `bin` directory first on `PATH`. From a clean OpenSSL
source tree, point `--config` at [mingwaarch64.conf](cross/mingwaarch64.conf).

```sh
./Configure --config=/path/to/clamwin/openssl/cross/mingwaarch64.conf mingwaarch64 no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests --cross-compile-prefix=aarch64-w64-mingw32- --prefix=.
make -j"$(nproc)"
make DESTDIR=../dist-aarch64/ install_dev
```

### Notes

Add -D\_WIN32\_WINNT=0x0501 to Configure command line if you need Windows XP compatibility.
