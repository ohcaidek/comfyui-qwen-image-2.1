#!/usr/bin/env bash
set -uo pipefail

if [ "${AUTO_DOWNLOAD_MODELS:-true}" = "false" ] || [ "${AUTO_DOWNLOAD_MODELS:-true}" = "0" ]; then
    echo "[download-models] AUTO_DOWNLOAD_MODELS is disabled. Skipping."
    exit 0
fi

MODELS="/workspace/ComfyUI/models"

mkdir -p \
    "$MODELS/diffusion_models/Qwen2.1" \
    "$MODELS/text_encoders/Qwen2.1" \
    "$MODELS/vae/Qwen2.1" \
    "$MODELS/model_patches/Qwen2.1" \
    "$MODELS/loras/Qwen2.1" \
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

dl_civitai() {
    local dir="$1"
    local model_version_id="$2"
    local file_id="${3:-}"
    local filename="${4:-}"
    local marker="$dir/.civitai_${model_version_id}.done"

    if [ -n "$filename" ] && [ -s "$dir/$filename" ]; then
        echo "[SKIP] Already exists: $dir/$filename"
        return 0
    fi
    if [ -f "$marker" ]; then
        echo "[SKIP] Civitai model $model_version_id already downloaded."
        return 0
    fi
    if [ -z "${CIVITAI_TOKEN:-}" ]; then
        echo "[WARN] CIVITAI_TOKEN is not set! Skipping Civitai model $model_version_id${filename:+ ($filename)}."
        echo "       Set CIVITAI_TOKEN in Vast.ai Template Environment Variables."
        return 0
    fi

    local url="https://civitai.red/api/download/models/${model_version_id}"
    if [ -n "$file_id" ]; then
        url="${url}?fileId=${file_id}&token=${CIVITAI_TOKEN}"
    else
        url="${url}?token=${CIVITAI_TOKEN}"
    fi

    echo "[CIVITAI] Downloading model version $model_version_id${filename:+ ($filename)} -> $dir"
    # Use curl -fSL (single GET request) to avoid R2/S3 HEAD 403 errors from wget --content-disposition
    if [ -n "$filename" ]; then
        local dest="$dir/$filename"
        local part="${dest}.part"
        if curl -fSL --retry 3 --retry-delay 5 -o "$part" "$url" 2>/tmp/civitai_err.txt && [ -s "$part" ]; then
            mv -f "$part" "$dest"
            touch "$marker"
        else
            rm -f "$part"
            local err_msg
            err_msg="$(tr '\n' ' ' < /tmp/civitai_err.txt 2>/dev/null | sed -E 's/token=[A-Za-z0-9_-]+/token=REDACTED/g')"
            echo "[WARN] Failed to download Civitai model $model_version_id ($err_msg)"
        fi
    else
        if (cd "$dir" && curl -fSL --retry 3 --retry-delay 5 -J -O "$url" 2>/tmp/civitai_err.txt); then
            touch "$marker"
        else
            local err_msg
            err_msg="$(tr '\n' ' ' < /tmp/civitai_err.txt 2>/dev/null | sed -E 's/token=[A-Za-z0-9_-]+/token=REDACTED/g')"
            echo "[WARN] Failed to download Civitai model $model_version_id ($err_msg)"
        fi
    fi
    rm -f /tmp/civitai_err.txt
}

echo "============================================================"
echo "[1/2] Downloading Qwen-Image 2.1 models (BF16 + INT8) -> $MODELS"
echo "============================================================"

# Diffusion Models (Base & Turbo — BF16 + INT8)
dl_aria2 "$MODELS/diffusion_models/Qwen2.1" \
    "qwen_image_2.1_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_bf16.safetensors"

dl_aria2 "$MODELS/diffusion_models/Qwen2.1" \
    "qwen_image_2.1_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_int8_convrot.safetensors"

dl_aria2 "$MODELS/diffusion_models/Qwen2.1" \
    "qwen_image_2.1_turbo_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_turbo_bf16.safetensors"

dl_aria2 "$MODELS/diffusion_models/Qwen2.1" \
    "qwen_image_2.1_turbo_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/diffusion_models/qwen_image_2.1_turbo_int8_convrot.safetensors"

# Text Encoders (BF16 + INT8) & Prompt Enhancer I2I (INT8)
dl_aria2 "$MODELS/text_encoders/Qwen2.1" \
    "qwen3vl_8b_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/text_encoders/qwen3vl_8b_bf16.safetensors"

dl_aria2 "$MODELS/text_encoders/Qwen2.1" \
    "qwen3vl_8b_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/text_encoders/qwen3vl_8b_int8_convrot.safetensors"

dl_aria2 "$MODELS/text_encoders/Qwen2.1" \
    "qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/text_encoders/qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors"

# VAE
dl_aria2 "$MODELS/vae/Qwen2.1" \
    "qwen_image_2.1_vae_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/vae/qwen_image_2.1_vae_bf16.safetensors"

# ControlNet Union (BF16 + INT8)
dl_aria2 "$MODELS/model_patches/Qwen2.1" \
    "qwen_image_2.1_fun_controlnet_union_bf16.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/model_patches/qwen_image_2.1_fun_controlnet_union_bf16.safetensors"

dl_aria2 "$MODELS/model_patches/Qwen2.1" \
    "qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors" \
    "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/model_patches/qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors"

# Symlink Comfy-Org Union checkpoints into models/controlnet/ for T8 QwenImage21UnionLoader (0 extra disk)
mkdir -p "$MODELS/controlnet"
[ -f "$MODELS/model_patches/Qwen2.1/qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors" ] && \
    ln -sfn "$MODELS/model_patches/Qwen2.1/qwen_image_2.1_fun_controlnet_union_int8_convrot.safetensors" \
            "$MODELS/controlnet/Qwen-Image-2.1-Fun-Controlnet-Union-ComfyUI.safetensors"
[ -f "$MODELS/model_patches/Qwen2.1/qwen_image_2.1_fun_controlnet_union_bf16.safetensors" ] && \
    ln -sfn "$MODELS/model_patches/Qwen2.1/qwen_image_2.1_fun_controlnet_union_bf16.safetensors" \
            "$MODELS/controlnet/Qwen-Image-2.1-Fun-Controlnet-Union-BF16.safetensors"

# LoRAs (Hugging Face — ChatR Labs Uncensored Omni + 8-step Turbo; no default Pruna/Comfy turbo LoRAs)
dl_aria2 "$MODELS/loras/Qwen2.1" \
    "chatrlabs-omni-lora-v0.1-bf16.safetensors" \
    "https://huggingface.co/chatrlabs/Qwen-Image-2.1-Uncensored-Omni-LoRA-v0.1/resolve/main/chatrlabs-omni-lora-v0.1-bf16.safetensors?download=true"

dl_aria2 "$MODELS/loras/Qwen2.1" \
    "chatrlabs-omni-turbo-8step-fp32.safetensors" \
    "https://huggingface.co/chatrlabs/Qwen-Image-2.1-Uncensored-Omni-LoRA-v0.1/resolve/main/chatrlabs-omni-turbo-8step-fp32.safetensors?download=true"

# LoRAs (Civitai — uses CIVITAI_TOKEN env var via curl -fSL)
dl_civitai "$MODELS/loras/Qwen2.1" "3457355" "3358473" "NaturalSkinDetail-V1_Qwen_image_2.1.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3349565" "3236680" "lenovo_qwen21.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3352079" "3239364" "nicegirls_v2_qwen21.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3364470" "3252343" "qwen-image-2.1-consistency.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3363600" "3251418" "Qwen2.1_Anything2RealCharacters.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3351025" "3238196" "Qwen-Image-2.1-viggle-turbo-4step-lora-r64.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3363920" "3251755" "Fusion_2000.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3352222" "3239474" "grainscape_qwen21.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3441588" "3339692" "cndamiph_Candid_Amateur_iPhone_Qwen21_v1.safetensors"
dl_civitai "$MODELS/loras/Qwen2.1" "3385540" "3274370" "V2_Qwen_image_2.1_B.safetensors"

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
echo "[VL] Downloading Qwen3.5-9B-Uncensored-HauhauCS-Aggressive (VRAM-aware GGUF)"
echo "============================================================"
QWEN35_GGUF_DIR="$MODELS/LLM/GGUF/HauhauCS/Qwen3.5-9B-Uncensored-HauhauCS-Aggressive"
GPU_VRAM_MIB="$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | sort -nr | head -n 1 | tr -dc '0-9' || true)"
GPU_VRAM_MIB="${GPU_VRAM_MIB:-0}"
if [ "$GPU_VRAM_MIB" -ge 20000 ]; then
    QWEN35_GGUF_FILE="Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf"
elif [ "$GPU_VRAM_MIB" -ge 14000 ]; then
    QWEN35_GGUF_FILE="Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q6_K.gguf"
else
    QWEN35_GGUF_FILE="Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf"
fi
echo "[VL] Detected GPU VRAM: ${GPU_VRAM_MIB} MiB -> selected ${QWEN35_GGUF_FILE}"
dl_aria2 "$QWEN35_GGUF_DIR" \
    "mmproj-Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-BF16.gguf" \
    "https://huggingface.co/HauhauCS/Qwen3.5-9B-Uncensored-HauhauCS-Aggressive/resolve/main/mmproj-Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-BF16.gguf"
dl_aria2 "$QWEN35_GGUF_DIR" \
    "$QWEN35_GGUF_FILE" \
    "https://huggingface.co/HauhauCS/Qwen3.5-9B-Uncensored-HauhauCS-Aggressive/resolve/main/${QWEN35_GGUF_FILE}"

echo "============================================================"
echo "[download-models] All Qwen-Image 2.1 downloads finished! Press 'R' in ComfyUI."
echo "============================================================"
df -h /workspace /storage
