# Benchmarks

Measured on 30 December 2026 on one Mac (Apple M5, 16 GB), with the same sounds, the same texts and the same models. The speed figures come from version 3.2; version 4.0 has the same engine and a new window.

## Dictation, against the engines of OpenWhispr

24 recordings, 9.7 s on average. Mean time per recording, with the median in brackets.

| | OpenWhispr | VoiceHub | |
|---|---|---|---|
| Orukeet, from sound to words | 0.21 s (0.15) | 0.08 s (0.04) | 2.6× faster |
| Whisper Large v3 Turbo | 1.17 s (1.14) | 0.25 s (0.17) | 4.7× faster |
| Cleanup with Qwen3.5 2B | 0.34 s (0.27) | 0.20 s (0.13) | 1.7× faster |
| Memory with Orukeet | 2.7 GB | 0.3 GB | 9× less |
| Memory with Whisper | 0.75 GB | 0.90 GB | a little more |
| Memory of the cleanup | 0.34 GB | 0.30 GB | about the same |
| App without models | 931 MB | 16 MB | 58× smaller |

From letting go of the key to the text on screen, everything included, a 4-second sentence takes about 0.23 s with Orukeet and 0.38 s with Whisper. We did not measure the same trip in OpenWhispr.

Accuracy: about 740 errors against 760 over 2,390 words with Orukeet; with Whisper, 40 different words against 47 over 385. The reference is not a transcript made by hand, so read this as “no worse”, not as a word error rate.

## Reading, against VoiceStudio

| | VoiceStudio | VoiceHub | |
|---|---|---|---|
| Full VoxCPM2, a 4-second sentence | 34 s | 3.1 s | 11× faster |
| VoxCPM2 at 8 bits in VoiceStudio, against our full one, per second of speech | 1.4 s | 1.0 s | 1.4× faster |
| Kokoro, 32 s of speech | 2.0 s | 0.5 s | 4× faster |
| Memory with VoxCPM2 | 8.1 GB (8 bits), 12 GB (full) | 1.2 GB | 7 to 10× less |
| Memory with Kokoro | 1.9 GB | 0.36 GB | 5× less |
| App without models | 463 MB + 3.8 GB of programs | 16 MB | about 260× smaller |

## Older Apple chips

We have only an M5. These are times on that same M5 with its neural accelerators switched off, which means the same computations an M1, M2, M3 or M4 would run. They are **not** measurements on those Macs, whose GPU and memory are also slower.

| | M5 | M5, accelerators off |
|---|---|---|
| Orukeet, mean per recording | 0.08 s | 0.12 s |
| Whisper | 0.26 s | 0.52 s |
| Cleanup | 0.21 s | 0.31 s |
| Kokoro, 32 s of speech | 0.5 s | 1.2 s |
| Full VoxCPM2, per second of speech | 1.0 s | 1.0 s |

## Good to know

- Memory is what macOS charges to the program (the figure in Activity Monitor). Model weights are read from the file and macOS can release them, so they are not counted, for any app that reads them that way.
- The time of full VoxCPM2 in VoiceStudio comes from the dates of 41 files of a real job, not from a race made on purpose. That model fills all 16 GB of this Mac: with more memory the difference may be smaller.
- Kokoro in VoiceStudio was measured through its library (mlx-audio). Neither time includes turning the text into sounds.
- VoiceStudio and OpenWhispr offer many more engines and features. VoiceHub has five chosen models.

If you measure VoiceHub on another Mac, please open an issue with the chip, the memory and the times.
