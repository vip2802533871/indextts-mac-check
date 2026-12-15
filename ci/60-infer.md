# 真实推理
- model download: skipped (cache hit)
- model load: 379s, device=mps, fp16=True
- speaker prompt: ci/ref_voice.aiff (macOS say)
- inference: 3196s for 18 chars, out.wav=162KB, 3.75s audio
- speed: 852.33x realtime
- RESULT: PASSGPT2InferenceModel has generative capabilities, as `prepare_inputs_for_generation` is explicitly overwritten. However, it doesn't directly inherit from `GenerationMixin`. From 👉v4.50👈 onwards, `PreTrainedModel` will NOT inherit from `GenerationMixin`, and this model will lose the ability to call `generate` and other related functions.
  - If you're using `trust_remote_code=True`, you can get rid of this warning by loading the model with an auto class. See https://huggingface.co/docs/transformers/en/model_doc/auto#auto-classes
  - If you are the owner of the model architecture code, please modify your model class such that it inherits from `GenerationMixin` (after `PreTrainedModel`, otherwise you'll get an exception).
  - If you are not the owner of the model architecture class, please contact the model code owner to update it.
Passing a tuple of `past_key_values` is deprecated and will be removed in Transformers v4.53.0. You should pass an instance of `Cache` instead, e.g. `past_key_values=DynamicCache.from_legacy_cache(past_key_values)`.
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
  0%|          | 0/25 [00:00<?, ?it/s]  4%|▍         | 1/25 [00:08<03:11,  8.00s/it]  8%|▊         | 2/25 [00:08<01:19,  3.47s/it] 12%|█▏        | 3/25 [00:08<00:44,  2.01s/it] 16%|█▌        | 4/25 [00:08<00:27,  1.33s/it] 20%|██        | 5/25 [00:09<00:19,  1.05it/s] 24%|██▍       | 6/25 [00:09<00:13,  1.37it/s] 28%|██▊       | 7/25 [00:09<00:10,  1.71it/s] 32%|███▏      | 8/25 [00:10<00:08,  2.03it/s] 36%|███▌      | 9/25 [00:10<00:06,  2.30it/s] 40%|████      | 10/25 [00:10<00:05,  2.60it/s] 44%|████▍     | 11/25 [00:10<00:05,  2.79it/s] 48%|████▊     | 12/25 [00:11<00:04,  2.96it/s] 52%|█████▏    | 13/25 [00:11<00:03,  3.07it/s] 56%|█████▌    | 14/25 [00:11<00:03,  3.13it/s] 60%|██████    | 15/25 [00:12<00:03,  3.19it/s] 64%|██████▍   | 16/25 [00:12<00:02,  3.22it/s] 68%|██████▊   | 17/25 [00:12<00:02,  3.24it/s] 72%|███████▏  | 18/25 [00:12<00:02,  3.32it/s] 76%|███████▌  | 19/25 [00:13<00:01,  3.32it/s] 80%|████████  | 20/25 [00:13<00:01,  3.35it/s] 84%|████████▍ | 21/25 [00:13<00:01,  3.23it/s] 88%|████████▊ | 22/25 [00:14<00:00,  3.35it/s] 92%|█████████▏| 23/25 [00:14<00:00,  3.30it/s] 96%|█████████▌| 24/25 [00:14<00:00,  3.35it/s]100%|██████████| 25/25 [00:15<00:00,  3.33it/s]100%|██████████| 25/25 [00:15<00:00,  1.66it/s]
torch.Size([1, 82688])
>> gpt_gen_time: 2998.28 seconds
>> gpt_forward_time: 33.30 seconds
>> s2mel_time: 41.04 seconds
>> bigvgan_time: 11.01 seconds
>> Total inference time: 3196.08 seconds
>> Generated audio length: 3.75 seconds
>> RTF: 852.2818
>> remove old wav file: ci/out.wav
>> wav file saved to: ci/out.wav
# 真实推理
- model download: skipped (cache hit)
- model load: 379s, device=mps, fp16=True
- speaker prompt: ci/ref_voice.aiff (macOS say)
- inference: 3196s for 18 chars, out.wav=162KB, 3.75s audio
- speed: 852.33x realtime
- RESULT: PASS
