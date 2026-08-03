# Custom worker-comfyui image for LTX-2.3 video on RunPod serverless.
# Fixes three gaps in the stock runpod/worker-comfyui:5.8.5-base image for LTX video:
#   1. Maps the LTX-2.3 model folders it doesn't map by default
#      (text_encoders, latent_upscale_models) so ComfyUI finds them on the volume.
#   2. Installs VideoHelperSuite (provides the VHS_VideoCombine mp4 output node).
#   3. Patches VideoHelperSuite to emit its finished video under the "images" key
#      instead of "gifs" — the stock worker only returns "images", so without this
#      the video renders but is never handed back through the API.
FROM runpod/worker-comfyui:5.8.5-base

# 1) folder-path mapping (adds the two LTX folders to the stock config)
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml

# 2) video output node
RUN comfy-node-install comfyui-videohelpersuite

# 3) make VHS_VideoCombine return its mp4 under "images" so the worker returns it
RUN find /comfyui/custom_nodes -name '*.py' -exec sed -i 's/"gifs": \[preview\]/"images": [preview]/g' {} +
