FROM ubuntu:18.04

LABEL MAINTAINER ricardio609

# prerequisite
RUN apt update && \
    apt install -y vim git cmake sudo build-essential g++ make cmake ninja-build git binutils-gold binutils-dev curl wget python-dev python3 python3-dev python3-pip autoconf automake libtool-bin python-bs4 libboost-all-dev python3-distutils &&\
    python3 -m pip install --upgrade pip && python3 -m pip install networkx pydot pydotplus

# download llvm clang libcxx libcxxabi
RUN mkdir /build && cd /build && mkdir llvm_tools && cd llvm_tools && \
    wget https://github.com/llvm/llvm-project/releases/download/llvmorg-11.0.0/llvm-11.0.0.src.tar.xz https://github.com/llvm/llvm-project/releases/download/llvmorg-11.0.0/clang-11.0.0.src.tar.xz https://github.com/llvm/llvm-project/releases/download/llvmorg-11.0.0/compiler-rt-11.0.0.src.tar.xz https://github.com/llvm/llvm-project/releases/download/llvmorg-11.0.0/libcxx-11.0.0.src.tar.xz https://github.com/llvm/llvm-project/releases/download/llvmorg-11.0.0/libcxxabi-11.0.0.src.tar.xz && \
    tar xf llvm-11.0.0.src.tar.xz && \
    tar xf clang-11.0.0.src.tar.xz && \
    tar xf compiler-rt-11.0.0.src.tar.xz && \
    tar xf libcxx-11.0.0.src.tar.xz && \
    tar xf libcxxabi-11.0.0.src.tar.xz && \
    rm *.tar.xz &&\
    mv clang-11.0.0.src /build/llvm_tools/llvm-11.0.0.src/tools/clang && \
    mv compiler-rt-11.0.0.src /build/llvm_tools/llvm-11.0.0.src/projects/compiler-rt && \
    mv libcxx-11.0.0.src /build/llvm_tools/llvm-11.0.0.src/projects/libcxx && \
    mv libcxxabi-11.0.0.src /build/llvm_tools/llvm-11.0.0.src/projects/libcxxabi

# install LLVM with Gold-plugin
RUN cd /build/llvm_tools && mkdir -p build-llvm/llvm; cd build-llvm/llvm &&\
    cmake -G "Ninja" \
    -DLIBCXX_ENABLE_SHARED=OFF -DLIBCXX_ENABLE_STATIC_ABI_LIBRARY=ON \
    -DCMAKE_BUILD_TYPE=Release -DLLVM_TARGETS_TO_BUILD="X86"  \
    -DLLVM_BINUTILS_INCDIR=/usr/include /build/llvm_tools/llvm-11.0.0.src &&\ 
    ninja && ninja install && \
    cd /build/llvm_tools && \
    mkdir -p build-llvm/msan && cd build-llvm/msan && \
    cmake -G "Ninja"  \
    -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ \
    -DLLVM_USE_SANITIZER=Memory -DCMAKE_INSTALL_PREFIX=/usr/msan/ \
    -DLIBCXX_ENABLE_SHARED=OFF -DLIBCXX_ENABLE_STATIC_ABI_LIBRARY=ON \
    -DCMAKE_BUILD_TYPE=Release -DLLVM_TARGETS_TO_BUILD="X86" \
    /build/llvm_tools/llvm-11.0.0.src  &&\
    ninja cxx && ninja install-cxx && \
    mkdir -p /usr/lib/bfd-plugins && \   
    cp /usr/local/lib/libLTO.so /usr/lib/bfd-plugins &&\
    cp /usr/local/lib/LLVMgold.so /usr/lib/bfd-plugins
# compiler AFLGO
RUN git clone https://github.com/aflgo/aflgo.git &&\
    cd aflgo && make all &&\
    cd /aflgo/llvm_mode && make all

ENV AFLGO /aflgo