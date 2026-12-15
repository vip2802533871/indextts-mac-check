# 真实推理
- model download: 147s
- model load: 381s, device=mps, fp16=True
- speaker prompt: ci/ref_voice.aiff (macOS say)
- inference: 952s for 18 chars, out.wav=151KB, 3.51s audio
- speed: 271.61x realtime
- RESULT: PASS  - If you are the owner of the model architecture code, please modify your model class such that it inherits from `GenerationMixin` (after `PreTrainedModel`, otherwise you'll get an exception).
  - If you are not the owner of the model architecture class, please contact the model code owner to update it.
Passing a tuple of `past_key_values` is deprecated and will be removed in Transformers v4.53.0. You should pass an instance of `Cache` instead, e.g. `past_key_values=DynamicCache.from_legacy_cache(past_key_values)`.
>> Downloading MaskGCT semantic codec to app/checkpoints_2/hf_cache/semantic_codec_model.safetensors...
>> Downloading CAMPPlus to app/checkpoints_2/hf_cache/campplus_cn_common.bin...
>> Downloading BigVGAN to app/checkpoints_2/hf_cache/bigvgan...
>> All auxiliary models ready.
>> QwenEmotion not loaded (use_qwen_emo=False)
>> GPT weights restored from: app/checkpoints_2/gpt.pth
>> semantic_codec weights restored from: app/checkpoints_2/hf_cache/semantic_codec_model.safetensors
cfm loaded
length_regulator loaded
gpt_layer loaded
>> s2mel weights restored from: app/checkpoints_2/s2mel.pth
>> campplus_model weights restored from: app/checkpoints_2/hf_cache/campplus_cn_common.bin
Loading config.json from local directory
Loading weights from local directory
Removing weight norm...
>> bigvgan weights restored from: app/checkpoints_2/hf_cache/bigvgan
>> TextNormalizer loaded
>> bpe model loaded from: app/checkpoints_2/bpe.model
>> starting inference...
Use the specified emotion vector
  0%|          | 0/25 [00:00<?, ?it/s]  4%|▍         | 1/25 [00:08<03:30,  8.76s/it]  8%|▊         | 2/25 [00:09<01:26,  3.76s/it] 12%|█▏        | 3/25 [00:09<00:47,  2.17s/it] 16%|█▌        | 4/25 [00:09<00:29,  1.43s/it] 20%|██        | 5/25 [00:09<00:20,  1.01s/it] 24%|██▍       | 6/25 [00:10<00:14,  1.29it/s] 28%|██▊       | 7/25 [00:10<00:10,  1.66it/s] 32%|███▏      | 8/25 [00:10<00:08,  2.01it/s] 36%|███▌      | 9/25 [00:10<00:06,  2.33it/s] 40%|████      | 10/25 [00:11<00:05,  2.63it/s] 44%|████▍     | 11/25 [00:11<00:04,  2.85it/s] 48%|████▊     | 12/25 [00:11<00:04,  3.06it/s] 52%|█████▏    | 13/25 [00:12<00:03,  3.22it/s] 56%|█████▌    | 14/25 [00:12<00:03,  3.34it/s] 60%|██████    | 15/25 [00:12<00:02,  3.44it/s] 64%|██████▍   | 16/25 [00:12<00:02,  3.38it/s] 68%|██████▊   | 17/25 [00:13<00:02,  3.59it/s] 72%|███████▏  | 18/25 [00:13<00:01,  3.63it/s] 76%|███████▌  | 19/25 [00:13<00:01,  3.63it/s] 80%|████████  | 20/25 [00:13<00:01,  3.61it/s] 84%|████████▍ | 21/25 [00:14<00:01,  3.65it/s] 88%|████████▊ | 22/25 [00:14<00:00,  3.66it/s] 92%|█████████▏| 23/25 [00:14<00:00,  3.69it/s] 96%|█████████▌| 24/25 [00:15<00:00,  3.65it/s]100%|██████████| 25/25 [00:15<00:00,  3.78it/s]100%|██████████| 25/25 [00:15<00:00,  1.63it/s]
torch.Size([1, 77312])
>> gpt_gen_time: 821.62 seconds
>> gpt_forward_time: 29.16 seconds
>> s2mel_time: 46.31 seconds
>> bigvgan_time: 7.03 seconds
>> Total inference time: 952.20 seconds
>> Generated audio length: 3.51 seconds
>> RTF: 271.5762
>> wav file saved to: ci/out.wav
# 真实推理
- model download: 147s
- model load: 381s, device=mps, fp16=True
- speaker prompt: ci/ref_voice.aiff (macOS say)
- inference: 952s for 18 chars, out.wav=151KB, 3.51s audio
- speed: 271.61x realtime
- RESULT: PASS
