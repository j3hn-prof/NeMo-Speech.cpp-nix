# NeMo-Speech.cpp Bindings for Nix

A standalone Nix flake packaging the [NeMo-Speech.cpp](https://github.com/NVIDIA/NeMo-Speech.cpp) native C/C++ SDK.

The package builds from pinned NeMo-Speech.cpp and llama.cpp sources. It installs the public C headers, shared libraries, and CMake package files for ASR, diarization, NMT, and TTS. Linux builds use Vulkan; Apple Silicon macOS builds use Metal.

## Build

```sh
nix build
```

This produces an SDK prefix in `./result` with headers, libraries, and `lib/cmake/NeMoSpeech`.

## Use from another flake

Add this repository as an input:

```nix
inputs.nemo-speech-sdk.url = "github:j3hn-prof/nemo-speech-nix";
inputs.nemo-speech-sdk.inputs.nixpkgs.follows = "nixpkgs";
```

Then add the SDK to the consuming derivation:

```nix
buildInputs = [
  inputs.nemo-speech-sdk.packages.${system}.default
];
```

In the consuming project's CMake configuration:

```cmake
find_package(NeMoSpeech REQUIRED COMPONENTS ASR)
target_link_libraries(my_app PRIVATE NeMoSpeech::ASR)
```

Available components are `ASR`, `Diarization`, `NMT`, and `TTS`.

## Notes

- Model weights are not included. Supply a compatible GGUF model at runtime.
- The flake builds from source and does not currently provide a binary cache.
- To upgrade, update the `nemoSrc` and `llamaSrc` revisions in `flake.nix` and run `nix flake lock`.
