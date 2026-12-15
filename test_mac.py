import os
import subprocess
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


def make_prompt():
    cand = ["app/examples/voice_01.wav", "app/examples/voice_01.mp3"]
    for c in cand:
        if os.path.exists(c):
            return c, "repo-example"
    os.makedirs("ci", exist_ok=True)
    aiff = "ci/ref_voice.aiff"
    try:
        subprocess.run(
            ["say", "-o", aiff, "-r", "160",
             "Hello, this is a test of the voice cloning engine on Apple Silicon."],
            check=True, timeout=120,
        )
        if os.path.getsize(aiff) > 20000:
            return aiff, "macOS say"
    except Exception as e:
        print("say failed:", e)
    import numpy as np
    import soundfile as sf
    sr = 22050
    t = np.linspace(0, 3.0, int(sr * 3.0), endpoint=False)
    y = 0.2 * np.sin(2 * np.pi * 220 * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 3 * t))
    p = "ci/ref_voice.wav"
    sf.write(p, y.astype("float32"), sr)
    return p, "sine-fallback"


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
        if not os.path.exists("app/checkpoints_2/gpt.pth"):
            t0 = time.time()
            snapshot_download("IndexTeam/IndexTTS-2", local_dir="app/checkpoints_2")
            out.append(f"- model download: {time.time() - t0:.0f}s")
        else:
            out.append("- model download: skipped (cache hit)")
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
        out.append(f"- model load: {time.time() - t1:.0f}s, device={device}, fp16={device == 'mps'}")
        prompt, src = make_prompt()
        out.append(f"- speaker prompt: {prompt} ({src})")
        text = "你好，这是苹果电脑上的声音克隆测试。"
        t2 = time.time()
        tts.infer(
            spk_audio_prompt=prompt,
            text=text,
            output_path="ci/out.wav",
        )
        cost = time.time() - t2
        size = os.path.getsize("ci/out.wav") if os.path.exists("ci/out.wav") else 0
        dur = 0.0
        try:
            import soundfile as sf
            dur = sf.info("ci/out.wav").duration
        except Exception:
            pass
        out.append(f"- inference: {cost:.0f}s for {len(text)} chars, out.wav={size / 1024:.0f}KB, {dur:.2f}s audio")
        if dur:
            out.append(f"- speed: {cost / dur:.2f}x realtime")
        out.append("- RESULT: PASS" if size > 5000 else "- RESULT: FAIL (empty audio)")
        ok = size > 5000
    except Exception as e:
        out.append(f"- ERROR: {type(e).__name__}: {e}")
        out.append("```\n" + traceback.format_exc()[-4000:] + "\n```")
        out.append("- RESULT: FAIL")
    w("ci/60-infer.md", "# 真实推理\n" + "\n".join(out))
    sys.exit(0 if ok else 1)
