import os
import sys
import time
import traceback

MODE = sys.argv[1] if len(sys.argv) > 1 else "import"
sys.path.insert(0, "app")


def w(path, text):
    os.makedirs("ci", exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(text)


MODULES = [
    "torch", "torchaudio", "gradio", "transformers", "librosa", "cv2", "pandas",
    "numpy", "soundfile", "safetensors", "modelscope", "wetext", "fugashi",
    "unidic_lite", "jieba", "numba", "audiotools", "pystoi", "pyloudnorm",
]


if MODE == "import":
    lines = ["# 导入测试", f"- python: {sys.version.split()[0]}", ""]
    fails = 0
    for m in MODULES:
        try:
            mod = __import__(m)
            lines.append(f"- OK   `{m}` {getattr(mod, '__version__', '')}")
        except Exception as e:
            fails += 1
            lines.append(f"- FAIL `{m}` {type(e).__name__}: {e}")
    lines.append("")
    try:
        import torch
        lines.append(f"- mps_available: {torch.backends.mps.is_available()}")
        from indextts.infer_v2 import IndexTTS2
        lines.append("- OK   `indextts.infer_v2.IndexTTS2`")
    except Exception as e:
        fails += 1
        lines.append(f"- FAIL indextts.infer_v2: {type(e).__name__}: {e}")
        lines.append("```\n" + traceback.format_exc()[-3000:] + "\n```")
    w("ci/40-import.md", "\n".join(lines))
    sys.exit(1 if fails else 0)


if MODE == "infer":
    out = []
    ok = False
    try:
        from indextts.utils.model_download import snapshot_download
        t0 = time.time()
        snapshot_download("IndexTeam/IndexTTS-2", local_dir="app/checkpoints_2")
        out.append(f"- model download: {time.time() - t0:.0f}s")
        from indextts.infer_v2 import IndexTTS2
        import torch
        device = "mps" if torch.backends.mps.is_available() else "cpu"
        t1 = time.time()
        tts = IndexTTS2(
            cfg_path="app/checkpoints_2/config.yaml",
            model_dir="app/checkpoints_2",
            use_fp16=(device == "mps"),
            use_qwen_emo=False,
        )
        out.append(f"- model load: {time.time() - t1:.0f}s, device={device}")
        text = "你好，这是苹果电脑上的声音克隆测试。"
        t2 = time.time()
        tts.infer(
            spk_audio_prompt="app/examples/voice_01.wav",
            text=text,
            output_path="ci/out.wav",
        )
        cost = time.time() - t2
        size = os.path.getsize("ci/out.wav") if os.path.exists("ci/out.wav") else 0
        out.append(f"- inference: {cost:.0f}s for {len(text)} chars, out.wav={size / 1024:.0f}KB")
        out.append("- RESULT: PASS")
        ok = True
    except Exception as e:
        out.append(f"- ERROR: {type(e).__name__}: {e}")
        out.append("```\n" + traceback.format_exc()[-4000:] + "\n```")
        out.append("- RESULT: FAIL")
    w("ci/60-infer.md", "# 真实推理\n" + "\n".join(out))
    sys.exit(0 if ok else 1)
