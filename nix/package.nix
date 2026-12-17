{
  lib,
  stdenv,
  cmake,
  ninja,
  sentencepiece,
  vulkan-headers,
  vulkan-loader,
  shaderc,
  spirv-headers,
  nemoSrc,
  llamaSrc,
}: let
  isLinux = stdenv.hostPlatform.isLinux;
  isDarwin = stdenv.hostPlatform.isDarwin;
in
  stdenv.mkDerivation {
    pname = "nemo-speech-sdk";
    version = "0.3.1";
    src = nemoSrc;

    postPatch = ''
      cp -r ${llamaSrc}/* llama.cpp/
    '';

    nativeBuildInputs =
      [
        cmake
        ninja
      ]
      ++ lib.optionals isLinux [
        vulkan-headers
        shaderc
        spirv-headers
      ];

    buildInputs = [
      sentencepiece
    ];

    propagatedBuildInputs = lib.optionals isLinux [
      vulkan-loader
    ];

    cmakeFlags = [
      "-DCMAKE_BUILD_TYPE=Release"
      "-DCMAKE_INSTALL_BINDIR=bin"
      "-DCMAKE_INSTALL_LIBDIR=lib"
      "-DCMAKE_INSTALL_INCLUDEDIR=include"
      "-DNEMO_SPEECH_GGML_PATCHED=OFF"
      "-DNEMO_SPEECH_BUILD_ASR=ON"
      "-DNEMO_SPEECH_BUILD_DIAR=ON"
      "-DNEMO_SPEECH_BUILD_NMT=ON"
      "-DNEMO_SPEECH_BUILD_TTS=ON"
      "-DNEMO_SPEECH_BUILD_CLI=OFF"
      "-DNEMO_SPEECH_BUILD_MIC_CAPTURE=OFF"
      "-DNEMO_SPEECH_BUILD_HTTP=OFF"
      "-DNEMO_SPEECH_BUILD_GRPC=OFF"
      "-DNEMO_SPEECH_BUILD_SPEECHLM=OFF"
      "-DNEMO_SPEECH_BUILD_S2S=OFF"
      "-DNEMO_SPEECH_BUILD_EXAMPLES=OFF"
      "-DNEMO_SPEECH_BUILD_TESTS=OFF"
      "-DNEMO_SPEECH_BUILD_TOOLS=OFF"
      "-DBUILD_TESTING=OFF"
      "-DGGML_VULKAN=${
        if isLinux
        then "ON"
        else "OFF"
      }"
      "-DGGML_METAL=${
        if isDarwin
        then "ON"
        else "OFF"
      }"
    ];

    meta = {
      description = "Native C/C++ SDK for NVIDIA NeMo speech inference with ggml";
      homepage = "https://github.com/NVIDIA/NeMo-Speech.cpp";
      license = lib.licenses.asl20;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    };
  }
