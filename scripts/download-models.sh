#!/usr/bin/env bash
set -uo pipefail

if [ "${AUTO_DOWNLOAD_MODELS:-true}" = "false" ] || [ "${AUTO_DOWNLOAD_MODELS:-true}" = "0" ]; then
    echo "[download-models] AUTO_DOWNLOAD_MODELS is disabled. Skipping."
    exit 0
fi

MODELS="/workspace/ComfyUI/models"

mkdir -p \
    "$MODELS/diffusion_models" \
    "$MODELS/text_encoders" \
    "$MODELS/vae" \
    "$MODELS/model_patches" \
    "$MODELS/loras" \
    "$MODELS/upscale_models"

dl_aria2() {
    local dir="$1"
    local filename="$2"
    local url="$3"
    local dest="$dir/$filename"

    if [ -s "$dest" ] && [ ! -f "${dest}.aria2" ]; then
        echo "[SKIP] Already exists: $dest"
        return 0
    fi

    echo "[DOWNLOAD] $filename -> $dir"
    local extra_args=()
    if [ -n "${HF_TOKEN:-}" ] && [[ "$url" == *"huggingface.co"* ]]; then
        extra_args+=(--header="Authorization: Bearer ${HF_TOKEN}")
    fi

    aria2c \
        -x 16 -s 16 -k 4M -c \
        --max-tries=5 --retry-wait=5 \
        --auto-file-renaming=false --allow-overwrite=true \
        --summary-interval=20 --console-log-level=warn \
        "${extra_args[@]}" \
        -d "$dir" -o "$filename" "$url" || \
        echo "[WARN] Failed to download $url"
}

echo "============================================================"
echo "[1/2] Downloading Qwen-Image 2.1 models (BF16 + INT8) -> $MODELS"
echo "============================================================"

# Diffusion Models (Base & Turbo — BF16 + INT8)
dl_aria2 "$MODELS/diffusion_models" \
    "qwen_image_2.1_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_bf16.safetensors"

dl_aria2 "$MODELS/diffusion_models" \
    "qwen_image_2.1_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_int8_convrot.safetensors"

dl_aria2 "$MODELS/diffusion_models" \
    "qwen_image_2.1_turbo_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_turbo_bf16.safetensors"

dl_aria2 "$MODELS/diffusion_models" \
    "qwen_image_2.1_turbo_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_turbo_int8_convrot.safetensors"

# Text Encoders (BF16 + INT8) & Prompt Enhancer I2I (INT8)
dl_aria2 "$MODELS/text_encoders" \
    "qwen3vl_8b_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/text_encoders/qwen3vl_8b_bf16.safetensors"

dl_aria2 "$MODELS/text_encoders" \
    "qwen3vl_8b_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/text_encoders/qwen3vl_8b_int8_convrot.safetensors"

dl_aria2 "$MODELS/text_encoders" \
    "qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/text_encoders/qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors"

# VAE
dl_aria2 "$MODELS/vae" \
    "qwen_image_2.1_vae_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/vae/qwen_image_2.1_vae_bf16.safetensors"

# ControlNet Union (BF16 + INT8)
dl_aria2 "$MODELS/model_patches" \
    "qwen_image_2.1_fun_controlnet_union_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/model_patches/qwen_image_2.1_fun_controlnet_union_bf16.safetensors"

dl_aria2 "$MODELS/model_patches" \
    "qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/model_patches/qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors"

# LoRAs (ChatR Labs Uncensored Omni + 8-step Turbo; no default Pruna/Comfy turbo LoRAs)
dl_aria2 "$MODELS/loras" \
    "chatrlabs-omni-lora-v0.1-bf16.safetensors" \
    "https://huggingface.co/chatrlabs/Qwen-Image-2.1-Uncensored-Omni-LoRA-v0.1/resolve/main/chatrlabs-omni-lora-v0.1-bf16.safetensors?download=true"

dl_aria2 "$MODELS/loras" \
    "chatrlabs-omni-turbo-8step-fp32.safetensors" \
    "https://huggingface.co/chatrlabs/Qwen-Image-2.1-Uncensored-Omni-LoRA-v0.1/resolve/main/chatrlabs-omni-turbo-8step-fp32.safetensors?download=true"

echo "============================================================"
echo "[2/2] Downloading essential upscale models -> $MODELS/upscale_models"
echo "============================================================"

dl_aria2 "$MODELS/upscale_models" \
    "4x-UltraSharp.pth" \
    "https://huggingface.co/lokCX/4x-Ultrasharp/resolve/main/4x-UltraSharp.pth"

dl_aria2 "$MODELS/upscale_models" \
    "4xPurePhoto-RealPLSKR.pth" \
    "https://github.com/starinspace/StarinspaceUpscale/releases/download/Models/4xPurePhoto-RealPLSKR.pth"

echo "============================================================"
echo "[download-models] All Qwen-Image 2.1 downloads finished! Press 'R' in ComfyUI."
echo "============================================================"
df -h /workspace /storage
