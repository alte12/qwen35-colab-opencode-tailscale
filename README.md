# Qwen3.5-35B-A3B (Vision + Coding) on Google Colab T4 → OpenCode via Tailscale

Run **Qwen3.5-35B-A3B** (with vision projector `mmproj-F16.gguf` for multimodal vision and document extraction) on a **Google Colab Tesla T4 (15 GB VRAM)** and connect it **directly to OpenCode** over a private, permanent **Tailscale** hostname (`http://colab-qwen35:8000/v1`) — **no `cloudflared` or `ngrok` tunnel links needed**.

## Features
- **Zero public tunnels:** Connects Colab directly to your private Tailscale mesh VPN via WireGuard (`userspace-networking`).
- **Auto GPU-first vision:** Tries `mmproj-F16.gguf` (899 MB) on the T4 GPU for fast OCR and automatically falls back to CPU (`--no-mmproj-offload`) if VRAM is tight.
- **64K context (`65536`):** Sized above OpenCode's ~16K compaction buffer using Qwen3.5's hybrid attention (`q8_0` KV cache ≈ 625 MB).
- **Thinking mode toggle:** Turn `ENABLE_THINKING = False` for fast, clean OCR/extraction or `True` for complex coding tasks.
- **Google Drive caching:** Downloads GGUF weights and the prebuilt CUDA `llama-server` tarball once, then stages them to local NVMe on future sessions.
- **Playwright MCP ready:** Pre-configured in `opencode.json` for browser-based form filling.

## Repository Contents
| File | Description |
| :--- | :--- |
| `Qwen35_T4_Colab_Tailscale.ipynb` | 6-cell Google Colab server notebook (Drive cache, CUDA `llama-server`, Tailscale, OpenAI-compatible API on port `8000`). |
| `Setup_Guide_Qwen35_T4_Tailscale_OpenCode.ipynb` | Detailed walkthrough notebook covering architecture, resources, tuning, image/PDF tips, diagnostic script, and troubleshooting. |
| `opencode.json` | OpenCode configuration pointing to `http://colab-qwen35:8000/v1` (`65536` context, `text` + `image`, Playwright MCP enabled). |
| `Start-OpenCode-Qwen35.bat` | Windows 11 launcher that checks Tailscale server status (`200` ready, `503` loading, or unreachable) before launching OpenCode. |
| `AGENTS.md` | Workspace instructions for incremental batch image/document extraction (CSV/JSONL → Excel) and verbatim OCR. |
| `.gitignore` | Keeps local scans, spreadsheets, executables, and secrets out of Git. |
| `LICENSE` | MIT License. |

## Prerequisites
- **Google Colab** (Free **T4 GPU** with 15 GB VRAM works; High-RAM recommended for `UD-Q2_K_XL`).
- **Google Drive** (~12–14 GB free for caching weights and binaries).
- **Windows 11** with [Tailscale](https://tailscale.com/download), [OpenCode](https://opencode.ai/) on `PATH`, and **Node.js 18+** (`npx` for Playwright MCP).

## Model Quantizations (`unsloth/Qwen3.5-35B-A3B-GGUF`)
| Quant | Size | Recommended Runtime |
| :--- | :---: | :--- |
| `UD-IQ2_XXS` | 10.7 GB | **Default on Free T4** (12.7 GB System RAM) |
| `UD-IQ2_M` | 11.4 GB | Slight quality bump on Free T4 |
| `UD-Q2_K_XL` | 12.2 GB | **Default on High-RAM** (≥24 GB System RAM) |
| `UD-IQ3_XXS` | 13.1 GB | Tightest VRAM fit (auto-falls back to CPU vision if needed) |

Vision projector: `mmproj-F16.gguf` (**899 MB**).

## Quick Start
1. **Tailscale Auth Key:** Open [Tailscale Admin Console → Settings → Keys](https://login.tailscale.com/admin/settings/keys), generate a key with **Reusable** and **Ephemeral** enabled, and copy it.
2. **Colab Secret:** Upload `Qwen35_T4_Colab_Tailscale.ipynb` to Google Colab. Open **Secrets (Key icon)** → add `TS_AUTHKEY` with your key → toggle **Notebook access** ON.
3. **Start Server:** Set **Runtime → Change runtime type → T4 GPU**, then click **Runtime → Run all**. Wait until Cell 5 prints `SERVER IS READY!`.
4. **Launch OpenCode:** On Windows 11 (signed into Tailscale), double-click **`Start-OpenCode-Qwen35.bat`**.

## Troubleshooting
- **`503 Loading model`:** Normal while `llama-server` loads weights into VRAM—your Tailscale connection is already working.
- **Compaction loops / overflow:** Keep `limit.context` in `opencode.json` and `CTX_SIZE` in Colab Cell 5 at **`65536`**.
- **Pure OCR without browser tools:** Set `"enabled": false` under `"playwright"` in `opencode.json` to save context and speed up turns.
- **MagicDNS disabled:** Replace `colab-qwen35` in `opencode.json` with the Tailscale IPv4 printed by Cell 4.

## Security
- Never commit your `TS_AUTHKEY` or any personal API keys. OpenCode does **not** need `TS_AUTHKEY`; it connects over your Windows Tailscale client.
- If you share your tailnet with others, set a password in `API_KEY` in Colab Cell 5 and put the same value in `opencode.json`.

## License
Released under the [MIT License](LICENSE).
