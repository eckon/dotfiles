# start the local llm server, used by the `local` agent in opencode
# expands to the full command, so that everything can be adjusted before running it
#
# to change the model, replace `--hf-repo` with any gguf repository of huggingface (`<user>/<repo>:<quant>`)
# `--parallel 1` handles one request at a time, others wait instead of sharing the context
# image input uses the vision projector (mmproj) of the repository, which needs ~0.9GB of memory
# `--no-mmproj-offload` keeps it in RAM instead of VRAM: slightly slower images, but full text speed
# replace it with `--no-mmproj` to disable image input completely
# NOTE: alias, port and context need to match the provider in `config/opencode/opencode.jsonc`
abbr --add llm-start 'llama-server \
  --hf-repo huihui-ai/Huihui-Qwen4-35B-A3B-abliterated-GGUF:UD-IQ4_XS \
  --alias qwen4-uncensored \
  --host 127.0.0.1 \
  --port 8081 \
  --ctx-size 131072 \
  --parallel 1 \
  --device Vulkan0 \
  --jinja \
  --no-mmproj-offload'
