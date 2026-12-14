#!/bin/sh
set -e

cleanup()
{
	git reset --hard
	git clean -dfx
}

build()
{
	./Configure $1 \
		no-apps no-async no-capieng no-docs no-dso no-module no-pinshared no-shared no-tests \
		--prefix=. \
		--cross-compile-prefix=$2 $3
	make -j"$(nproc)" && make DESTDIR=../$4/ install_dev
}

cleanup
build mingw i686-w64-mingw32- "" dist

cleanup
build mingw64 x86_64-w64-mingw32- -D_WIN32_WINNT=0x0501 dist64

cleanup
build mingwaarch64 aarch64-w64-mingw32- --config=../mingwaarch64.conf dist-aarch64

cleanup
patch -p1 < ../legacy.diff
build mingw i686-w64-mingw32- -D_WIN32_WINNT=0x0501 dist-legacy
cleanup
