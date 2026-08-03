# Custom worker-comfyui image for LTX-2.3 video on RunPod serverless.
# Fixes two gaps in the stock runpod/worker-comfyui:5.8.5-base image:
#   1. Maps the LTX-2.3 model folders it doesn't map by default
#      (text_encoders, latent_upscale_models) so ComfyUI finds them on the volume.
#   2. Installs VideoHelperSuite so the workflow's video (VHS_VideoCombine) is
#      returned through the API instead of only saved to disk.
FROM runpod/worker-comfyui:5.8.5-base

# 1) folder-path mapping (adds the two LTX folders to the stock config)
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml

# 2) video output node (returns the mp4 in the job result)
RUN comfy-node-install comfyui-videohelpersuite
