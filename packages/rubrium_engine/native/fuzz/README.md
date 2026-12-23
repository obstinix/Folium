# Fuzzing

`fuzz.c` hands damaged documents to the engine's C interface the way the app
does: open, lay out, read text and links, draw, convert. AddressSanitizer reports
every wrong memory access. PostScript has its own library and is not covered.

It runs on an x86_64 Android emulator, with nothing but the NDK:

```sh
cmake -S .. -B build -G Ninja -DRUBRIUM_FUZZ=ON -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_TOOLCHAIN_FILE=$NDK/build/cmake/android.toolchain.cmake \
  -DANDROID_ABI=x86_64 -DANDROID_PLATFORM=android-24 -DANDROID_STL=c++_static
ninja -C build rubrium_fuzz
adb push build/rubrium_fuzz /data/local/tmp/fuzz/
adb push $NDK/toolchains/llvm/prebuilt/*/lib/clang/*/lib/linux/libclang_rt.asan-x86_64-android.so /data/local/tmp/fuzz/
adb shell 'cd /data/local/tmp/fuzz && mkdir -p corpus found work &&
  LD_LIBRARY_PATH=. FUZZ_DIR=work ASAN_OPTIONS=allocator_may_return_null=1:detect_leaks=0 \
  ./rubrium_fuzz -fork=4 -timeout=20 -malloc_limit_mb=1500 -artifact_prefix=found/ corpus'
```

`corpus` holds small documents to start from. The first byte of each picks the
format, in the order of `kinds` in `fuzz.c`; the document follows. Files that
break something end up in `found`: run the program with such a file as its only
argument to see the report.
