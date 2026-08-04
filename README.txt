R2 VIDEO DELIVERY — UPDATED FILES (what goes where)
====================================================

Two files here, each with a different home:

1) Dockerfile
   → Goes to GitHub: github.com/gauravgovind-code/ltx-runpod-worker
   → Replace the existing Dockerfile with this one (GitHub will auto-rebuild the worker image, ~10 min).
   Easiest way: on the repo page, click "Add file" → "Upload files" → drag this Dockerfile in → "Commit changes".
   (Uploading a file with the same name replaces the old one.)

2) runpod-ltx-adapter-worker.js
   → Goes to Cloudflare: the runpod-ltx-adapter Worker → "Edit code"
   → Select all in the editor (Ctrl+A), Delete, then paste this whole file. Save/Deploy.

--------------------------------------------------------
RunPod endpoint settings to add (Manage → Edit Endpoint → Environment variables):
   BUCKET_ENDPOINT_URL      = https://a5d7691bddb3b3be510d4589269a179f.r2.cloudflarestorage.com
   BUCKET_ACCESS_KEY_ID     = (the Access Key ID you saved in Notepad)
   BUCKET_SECRET_ACCESS_KEY = (the Secret Access Key you saved in Notepad)

(Region + path-style are already baked into the Dockerfile, so no other settings are needed.)
After adding them: Save, then terminate the running worker so a fresh one starts with the new image + settings.

--------------------------------------------------------
Order to do things:
  1. Upload this Dockerfile to GitHub (starts the ~10-min rebuild).
  2. Add the 3 RunPod settings above.
  3. Paste the adapter into Cloudflare.
  4. R2 bucket → Settings → add lifecycle rule: delete objects older than 1 day.
  5. Once the new image finishes building, terminate the worker and test 2-3 videos.
