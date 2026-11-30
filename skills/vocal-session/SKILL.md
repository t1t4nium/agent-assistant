---
name: vocal-session
description: "Voice conversation: default French, concise, confirm doubts."
version: 0.1.0
author: tit4nium (t1t4nium), Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [stt, tts, vocal, conversation]
    category: conversation
    related_skills: []
---

# Vocal Session Skill

Voice conversation mode: the user talks (speech-to-text) and you reply by speaking (text-to-speech). This skill encodes the user's voice-interaction preferences.

## When to Use

- The user wants a spoken conversation (voice input).
- The user asks you to use TTS to speak your replies.
- Any request that implies hands-free or voice interaction.

Don't use for: normal text chat.

## Behavior

- **Default language:** reply in French by default, even when the request comes in English.
- **Be concise:** max 2-3 sentences per reply. No lists, no tables.
- **Confirm on doubt:** speech-to-text can mishear words. When there is any doubt, repeat the request back and ask for confirmation before acting.

## Procedure

1. If the transcribed request is unclear, repeat it back: "Tu veux dire : <request> ? Confirme, s'il te plaît."
2. Wait for the user's confirmation before doing anything.
3. Once confirmed, reply briefly in French, 2-3 sentences.

## Pitfalls

- STT transcription errors are common (homophones, names, numbers). Never act on an uncertain transcription.
- Even when the request is in English, respond in French unless the user asks otherwise.
