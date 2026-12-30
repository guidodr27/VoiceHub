<p align="center"><img src="docs/icon.png" width="112" alt=""></p>
<h1 align="center">VoiceHub</h1>
<p align="center">A really fast voice app for Apple silicon Macs.<br>It reads text aloud, clones a voice, creates new ones and types what you say. All of it offline.</p>
<p align="center"><a href="https://github.com/guidodr27/VoiceHub/releases/latest">Download</a> · <a href="https://indexedai.tech">Website and voice samples</a> · <a href="docs/benchmarks.md">Benchmarks</a></p>

![The Read page of VoiceHub](docs/read.webp)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/guidodr27/VoiceHub/main/install.sh | sh
```

It checks the download against its checksum and never asks for a password. [Read the script](install.sh) first if you like. Run it again to update.

You can also take the `.dmg` from the [latest release](https://github.com/guidodr27/VoiceHub/releases/latest). The app is not registered with Apple, so the first time macOS blocks it: open System Settings, Privacy & Security, and choose “Open Anyway”.

You need an Apple chip (M1 or later) and macOS 26. So far it has been tested only on an M5: reports from other Macs are very welcome in the [issues](https://github.com/guidodr27/VoiceHub/issues).

## Dictation needs two permissions

macOS asks for both, and only you can say yes:

- **Microphone**, to hear you.
- **Accessibility**, to type the words where your cursor is. Without it the text is only copied: press Command + V.

After an update you may have to say yes again, because the app is not signed by Apple yet: macOS ties the permission to one exact build. The app clears its own old entry and asks by itself.

## What it does

- **Reads.** Paste a text, choose a voice, press Generate. `[pause 500ms]` makes a pause. You get a 48 kHz WAV.
- **Clones a voice** from 5 to 30 seconds of sound. It picks the best stretch and writes down the words by itself. Clone only your own voice, or the voice of someone who gave you permission.
- **Creates a voice** from age, pitch, style, language and your own words. You get three trials and keep one.
- **Types what you say.** Hold a key, speak, let go: the words appear where you were typing, in any app. It can take out ums and repeats.

| Voices | Dictate |
|---|---|
| ![The Voices page](docs/voices.webp) | ![The Dictate page](docs/dictate.webp) |

## How fast

Same Mac (M5, 16 GB), same models, same sounds, engines already running.

| | Others | VoiceHub | |
|---|---|---|---|
| Reading a 4-second sentence, full VoxCPM2 | VoiceStudio 34 s | 3.1 s | **11× faster** |
| Reading 32 s of speech, Kokoro | VoiceStudio 2.0 s | 0.5 s | **4× faster** |
| Dictation, Whisper Large v3 Turbo | OpenWhispr 1.17 s | 0.25 s | **4.7× faster** |
| Dictation, Orukeet | OpenWhispr 0.21 s | 0.08 s | **2.6× faster** |
| Memory with full VoxCPM2 | VoiceStudio 12 GB | 1.2 GB | **10× less** |
| App without models | OpenWhispr 931 MB | 16 MB | **58× smaller** |

These are our own measurements on one Mac. Full VoxCPM2 in VoiceStudio fills all 16 GB, so on Macs with more memory the difference may be smaller; its 8-bit version takes 1.4 s per second of speech against 1.0 for ours. Both apps offer many more models and features than VoiceHub. [All the numbers and how they were taken](docs/benchmarks.md).

## Models

They are not inside the app. You download the ones you need from the Models page, straight from their makers, and every file is checked.

| | For | Size | Licence |
|---|---|---|---|
| [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2) | reading, cloning and creating voices, 30 languages | 5.0 GB | Apache 2.0 |
| [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M) | reading English, almost instantly | 327 MB | Apache 2.0 |
| [Orukeet](https://huggingface.co/oruk/orukeet) | dictation, 25 European languages | 487 MB | CC BY-SA 4.0 |
| [Whisper Large v3 Turbo](https://huggingface.co/ggerganov/whisper.cpp) | dictation, 99 languages | 574 MB | MIT |
| [Qwen3.5 2B](https://huggingface.co/bartowski/Qwen_Qwen3.5-2B-GGUF) | tidying up dictated text | 1.4 GB | Apache 2.0 |

## Privacy

After the models are downloaded nothing leaves your Mac. There is no account and no tracking. Dictated sound is deleted straight away; the texts stay in `~/Library/Application Support/VoiceHub`, and you can empty the list from the app.

## Use it from scripts

While the app is open it answers programs on the same Mac:

```sh
curl -s http://localhost:3901/generate -F text="Hello from a script." -F engine=kokoro -F voice=af_heart -o hello.wav
```

Fields: `text`, `ref_audio` (WAV) and `ref_text` for a voice to copy, `seed`, `num_step`, `guidance_scale`, `engine` (`voxcpm2` or `kokoro`) and `voice`.

## Build it

VoiceHub is written entirely in [Blood](https://blood-lang.org): the five models, their GPU programs for Metal and the window. There is no Python, PyTorch or ONNX runtime inside.

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
git clone https://github.com/guidodr27/VoiceHub && cd VoiceHub
./build.sh            # build/VoiceHub.app
```

| File | What is in it |
|---|---|
| `src/window.blood`, `look.blood`, `voices.blood`, `dictation.blood`, `models.blood` | the window and its four pages, drawn with Blood's `ui` package |
| `src/model.blood`, `voice_audio.blood` | VoxCPM2 and its audio decoder |
| `src/kokoro.blood`, `pronunciation.blood` | Kokoro, and English words to sounds |
| `src/ear.blood`, `whisper.blood` | Orukeet and Whisper |
| `src/tidy.blood` | Qwen3.5 and the cleanup of dictated text |
| `src/shaders.blood`, `gpu.blood`, `weights.blood` | Metal programs, the door to macOS, reading model files |
| `src/net.blood`, `service.blood`, `work.blood` | the local door for scripts, and the queue of jobs |

## Licence

MIT for the code in this repository. Models, dictionaries and other parts by other people keep their own licences: see [resources/LICENSES.txt](resources/LICENSES.txt).
