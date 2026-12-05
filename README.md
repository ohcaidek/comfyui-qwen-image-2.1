# ComfyUI + Qwen-Image 2.1 (RTX 4090 & RTX 5090 + SageAttention)

Docker image for Vast.ai (`ghcr.io/ohcaidek/comfyui-qwen-image-2.1:latest`) pre-configured for **Qwen-Image 2.1** (Text-to-Image, Image Edit, ControlNet Union, Prompt Enhancer I2I, and ChatR Labs Uncensored Omni LoRA).

## Included Models (Auto-downloaded into `/workspace/ComfyUI/models/`)

- **Diffusion Models (`diffusion_models/`):**
  - `qwen_image_2.1_bf16.safetensors` (`13.25 GiB`) & `qwen_image_2.1_int8_convrot.safetensors` (`6.76 GiB`)
  - `qwen_image_2.1_turbo_bf16.safetensors` (`13.25 GiB`) & `qwen_image_2.1_turbo_int8_convrot.safetensors` (`6.76 GiB`)
- **Text Encoders (`text_encoders/`):**
  - `qwen3vl_8b_bf16.safetensors` (`16.33 GiB`) & `qwen3vl_8b_int8_convrot.safetensors` (`8.71 GiB`)
  - `qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors` (`8.82 GiB`)
- **VAE (`vae/`):** `qwen_image_2.1_vae_bf16.safetensors` (`0.63 GiB`)
- **ControlNet Union (`model_patches/`):**
  - `qwen_image_2.1_fun_controlnet_union_bf16.safetensors` (`7.03 GiB`) & `qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors` (`3.52 GiB`)
- **LoRAs (`loras/`):**
  - `chatrlabs-omni-lora-v0.1-bf16.safetensors` (`0.63 GiB`) + `chatrlabs-omni-turbo-8step-fp32.safetensors` (`0.63 GiB`) — load both together on `qwen_image_2.1` Base (8 steps, CFG 1.0)
- **Upscale Models (`upscale_models/`):** `4x-UltraSharp.pth`, `4xPurePhoto-RealPLSKR.pth`

## RTX 4090 & RTX 5090 Acceleration

- **PyTorch `cu128`** + **Triton** + **`comfy-kitchen`**
- **SageAttention 2.2.0+** compiled for `TORCH_CUDA_ARCH_LIST="8.9;12.0"` (native RTX 4090 + RTX 5090 kernels)
- **Nunchaku `v1.2.1`** (`cu12.8`)
- **Auto GPU VRAM tuning:** `start-comfyui.sh` auto-detects `<=24GB` (RTX 4090 → `--reserve-vram 3.5` with dynamic VRAM offload) vs `>=32GB` (RTX 5090 → `--disable-dynamic-vram`).

## Vast.ai Template Settings

- **Image:** `ghcr.io/ohcaidek/comfyui-qwen-image-2.1:latest`
- **Launch Mode:** `Jupyter + SSH` (`Use Jupyter Lab interface` **UNCHECKED**)
- **On-start Script:** `entrypoint.sh`
- **Disk:** `>= 180–220 GB` ephemeral disk (`/workspace`); optional 35 GB persistent volume mounted at `/storage` (never `/workspace`).
- **Docker Options:**
  ```text
  -p 1111:1111 -p 8080:8080 -p 8188:8188 -e OPEN_BUTTON_PORT="1111" -e OPEN_BUTTON_TOKEN="1" -e JUPYTER_DIR="/" -e DATA_DIRECTORY="/workspace/" -e PORTAL_CONFIG="localhost:1111:11111:/:Instance Portal|localhost:8188:18188:/:ComfyUI|localhost:8080:18080:/:Jupyter|localhost:8080:18080:/terminals/1:Jupyter Terminal" -e AUTO_DOWNLOAD_MODELS="true"
  ```
