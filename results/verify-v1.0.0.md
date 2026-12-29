# verify.sh transcript (2026-12-28, kit v1.0.0)

```text
$ LANE_URL=http://127.0.0.1:8001 ./scripts/verify.sh
# run from the serving host
CHECK served_id PASS model=qwen4-35b-a3b-ud-iq4_xs n_ctx=1048576
CHECK served_context PASS n_ctx=1048576 want=1048576
CHECK chat_generation PASS content='READY'
CHECK prefill_decode PASS prompt_n=3658 prefill=6754.1 t/s decode=340.6 t/s wall=0.6s
CHECK tool_call PASS names=['get_weather']
CHECK vision_ocr PASS content='BLUE-FALCON-42'
SUMMARY ALL_PASS
NEEDLE PASS prompt_n=60068 prefill=8675.1 t/s decode=262.1 t/s wall=7.1s answer='FALCON-NEBULA-7391'
```
