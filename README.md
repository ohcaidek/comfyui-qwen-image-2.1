# ComfyUI + Qwen-Image 2.1 (RTX 4090 & RTX 5090 + SageAttention)

Docker image for Vast.ai (`ghcr.io/ohcaidek/comfyui-qwen-image-2.1:latest`) pre-configured for **Qwen-Image 2.1** (Text-to-Image, Image Edit, ControlNet Union, Prompt Enhancer I2I, and ChatR Labs Uncensored Omni LoRA).

## Included Models (Auto-downloaded into `/workspace/ComfyUI/models/`)

- **Diffusion Models (`diffusion_models/Qwen2.1/`):**
  - `qwen_image_2.1_int8_convrot.safetensors` (`6.76 GiB`)
  - `qwen_image_2.1_turbo_int8_convrot.safetensors` (`6.76 GiB`)
  - `qwen-image-2.1-step90000-INT8-ConvRot-comfy.safetensors` (`6.92 GiB`, ChatR Labs Uncensored Omni step 90k)
  - `BigLoveQiara1_int8.safetensors` (`6.86 GiB`, Civitai `3440202`, requires `CIVITAI_TOKEN`)
  - `Ray_Qwen2.1_Edit_Turbo_v1.3_int8convrot.safetensors` (`6.86 GiB`, Civitai `3395380`, requires `CIVITAI_TOKEN`)
- **Text Encoders (`text_encoders/Qwen2.1/`):**
  - `qwen3vl_8b_int8_convrot.safetensors` (`8.71 GiB`)
  - `qwen3vl_8b_abliterated_int8_convrot.safetensors` (`8.71 GiB`, NidAll Abliterated INT8 ConvRot)
  - `qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors` (`8.82 GiB`)
- **VAEs (`vae/Qwen2.1/`):**
  - `qwen_image_2.1_vae_bf16.safetensors` (`0.63 GiB`)
  - `texture_fix_vae_for_qwen_image_2.1_bf16.safetensors` (`0.63 GiB`, madebyollin Texture-Fix)
  - `None-qwenimage2.1-vae_comfy_fp32.safetensors` (`1.26 GiB`, None VAE FP32 ComfyUI)
- **ControlNet Union (`model_patches/Qwen2.1/` + symlink in `controlnet/`):**
  - `qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors` (`3.52 GiB`)
- **LoRAs (`loras/Qwen2.1/`):**
  - **Hugging Face:** `chatrlabs-omni-lora-v0.1-bf16.safetensors` (`0.63 GiB`) + `chatrlabs-omni-turbo-8step-fp32.safetensors` (`0.63 GiB`) — load both together on `qwen_image_2.1` Base (8 steps, CFG 1.0)
  - **Civitai (10 LoRAs, requires `CIVITAI_TOKEN`):**
    - `NaturalSkinDetail-V1_Qwen_image_2.1.safetensors` (`3457355`)
    - `lenovo_qwen21.safetensors` (`3349565`)
    - `nicegirls_v2_qwen21.safetensors` (`3352079`)
    - `qwen-image-2.1-consistency.safetensors` (`3364470`)
    - `Qwen2.1_Anything2RealCharacters.safetensors` (`3363600`)
    - `Qwen-Image-2.1-viggle-turbo-4step-lora-r64.safetensors` (`3351025`)
    - `Fusion_2000.safetensors` (`3363920`)
    - `grainscape_qwen21.safetensors` (`3352222`)
    - `cndamiph_Candid_Amateur_iPhone_Qwen21_v1.safetensors` (`3441588`)
    - `V2_Qwen_image_2.1_B.safetensors` (`3385540`)
- **Upscale Models (`upscale_models/`):** `4x-UltraSharp.pth`, `4xPurePhoto-RealPLSKR.pth`
- **Vision / Caption GGUF (`LLM/GGUF/`, VRAM-aware):**
  - `Qwen3.5-9B-Uncensored-HauhauCS-Aggressive` (`Q8_0` / `Q6_K` / `Q4_K_M` + `mmproj`)
  - `JoyCaption Beta One` (`Q8_0` / `Q6_K` / `Q4_K_M` + `mmproj`, shared via 0-byte symlinks between `ComfyUI-JoyCaption` & patched `ComfyUI-QwenVL`)

## RTX 4090 & RTX 5090 Acceleration

- **PyTorch `cu128`** + **Triton** + **`comfy-kitchen`**
- **SageAttention 2.2.0+** compiled for `TORCH_CUDA_ARCH_LIST="8.9;12.0"` (native RTX 4090 + RTX 5090 kernels)
- **Nunchaku `v1.2.1`** (`cu12.8`)
- **Auto GPU VRAM tuning:** `start-comfyui.sh` auto-detects `<=24GB` (RTX 4090 → `--reserve-vram 3.5` with dynamic VRAM offload) vs `>=32GB` (RTX 5090 → `--disable-dynamic-vram`).

## Vast.ai Template Settings

- **Image:** `ghcr.io/ohcaidek/comfyui-qwen-image-2.1:latest`
- **Launch Mode:** `Jupyter + SSH` (`Use Jupyter Lab interface` **UNCHECKED**)
- **On-start Script:** `entrypoint.sh`
- **Disk:** `>= 160–190 GB` ephemeral disk (`/workspace`); optional 35 GB persistent volume mounted at `/storage` (never `/workspace`).
- **Docker Options:**
  ```text
  -p 1111:1111 -p 8080:8080 -p 8188:8188 -e OPEN_BUTTON_PORT="1111" -e OPEN_BUTTON_TOKEN="1" -e JUPYTER_DIR="/" -e DATA_DIRECTORY="/workspace/" -e PORTAL_CONFIG="localhost:1111:11111:/:Instance Portal|localhost:8188:18188:/:ComfyUI|localhost:8080:18080:/:Jupyter|localhost:8080:18080:/terminals/1:Jupyter Terminal" -e AUTO_DOWNLOAD_MODELS="true" -e CIVITAI_TOKEN="<your_civitai_api_key>"
  ```
  > Set `CIVITAI_TOKEN` in your Vast.ai Template Environment Variables to auto-download the 10 Civitai LoRAs.
