# Custom worker-comfyui image for LTX-2.3 video on RunPod serverless.
# Fixes five gaps in the stock runpod/worker-comfyui:5.8.5-base image for LTX video:
#   1. Maps the LTX-2.3 model folders it doesn't map by default
#      (text_encoders, latent_upscale_models) so ComfyUI finds them on the volume.
#   2. Installs VideoHelperSuite (provides the VHS_VideoCombine mp4 output node).
#   3. Patches VideoHelperSuite to emit its finished video under the "images" key
#      instead of "gifs" — the stock worker only returns "images", so without this
#      the video renders but is never handed back through the API.
#   4. Points the worker's S3 upload at our fixed "ltx-videos" bucket. The stock
#      handler calls rp_upload.upload_image() with no bucket name, which defaults
#      to a bucket named by the current month ("MM-YY") — wrong for Cloudflare R2.
#   5. Configures boto3 for Cloudflare R2: region "auto" and path-style addressing
#      (R2's virtual-hosted style breaks TLS; rp_upload leaves the region unset).
FROM runpod/worker-comfyui:5.8.5-base

# 1) folder-path mapping (adds the two LTX folders to the stock config)
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml

# 2) video output node
RUN comfy-node-install comfyui-videohelpersuite

# 3) make VHS_VideoCombine return its mp4 under "images" so the worker returns it
RUN find /comfyui/custom_nodes -name '*.py' -exec sed -i 's/"gifs": \[preview\]/"images": [preview]/g' {} +

# 4) upload to our fixed R2 bucket instead of the month-named default
RUN sed -i 's#rp_upload.upload_image(job_id, temp_file_path)#rp_upload.upload_image(job_id, temp_file_path, bucket_name="ltx-videos")#' /handler.py

# 5) boto3 settings so uploads to Cloudflare R2 sign and route correctly
ENV AWS_DEFAULT_REGION=auto
RUN mkdir -p /root/.aws && printf '[default]\nregion = auto\ns3 =\n    addressing_style = path\n' > /root/.aws/config
