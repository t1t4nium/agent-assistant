#!/usr/bin/env bash

# Ask profile name
read -r -p "Profile [assistant]: " profile
profile=${profile:-assistant}

# Ask default provider
select provider in nousapi hfapi orapi aimlapi; do
  [[ -n $provider ]] && break
done
provider=${provider:-orapi}

# Ask default model
read -r -p "Default model [deepseek/deepseek-v4-pro]: " model
model=${model:-deepseek/deepseek-v4-pro}

# Create the profile
hermes profile show $profile || hermes profile create $profile
hermes profile use $profile

# Put env vars into .env file
# They must be filled after configuration
env_path=~/.hermes/profiles/$profile/.env
for var in NOUS_API_KEY HF_TOKEN OPENROUTER_API_KEY AIML_API_KEY GITHUB_TOKEN
do
    ! grep $var $env_path > /dev/null 2>&1 && echo "$var=***" >> $env_path
done

# Providers
hermes config set providers.nousapi "{'base_url': 'https://inference-api.nousresearch.com/v1', 'key_env': 'NOUS_API_KEY', 'default_model': $model}"
hermes config set providers.hfapi "{'base_url': 'https://router.huggingface.co/v1', 'key_env': 'HF_TOKEN', 'default_model': 'deepseek-ai/DeepSeek-V4-Pro:cheapest'}"
hermes config set providers.orapi "{'base_url': 'https://openrouter.ai/api/v1', 'key_env': 'OPENROUTER_API_KEY', 'default_model': $model}"
hermes config set providers.aimlapi "{'base_url': 'https://api.aimlapi.com/v1', 'key_env': 'AIML_API_KEY', 'default_model': $model}"

# Fallback
hermes config set fallback_providers "[{'provider': 'hfapi', 'base_url': 'https://router.huggingface.co/v1', 'model': 'deepseek-ai/DeepSeek-V4-Pro:cheapest'}, {'provider': 'orapi', 'base_url': 'https://openrouter.ai/api/v1', 'model': $model}, {'provider': 'aimlapi', 'base_url': 'https://api.aimlapi.com/v1', 'model': $model}]"

# Model
hermes config unset model.base_url
hermes config set model.provider $provider
hermes config set model.default $model

# Model for auxiliary tasks
hermes config set auxiliary.vision.provider $provider
hermes config set auxiliary.vision.model minimax/minimax-m3
hermes config set auxiliary.skills_hub.provider $provider
hermes config set auxiliary.skills_hub.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.approval.provider $provider
hermes config set auxiliary.approval.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.mcp.provider $provider
hermes config set auxiliary.mcp.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.title_generation.provider $provider
hermes config set auxiliary.title_generation.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.memory_query_rewrite.provider $provider
hermes config set auxiliary.memory_query_rewrite.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.tts_audio_tags.provider $provider
hermes config set auxiliary.tts_audio_tags.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.triage_specifier.provider $provider
hermes config set auxiliary.triage_specifier.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.kanban_decomposer.provider $provider
hermes config set auxiliary.kanban_decomposer.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.profile_describer.provider $provider
hermes config set auxiliary.profile_describer.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.goal_judge.provider $provider
hermes config set auxiliary.goal_judge.model deepseek/deepseek-v4.1-flash-1017
hermes config set auxiliary.monitor.provider $provider
hermes config set auxiliary.monitor.model deepseek/deepseek-v4.1-flash-1017

# Security, privacy and approvals
hermes config set security.redact_secrets true
hermes config set telemetry.shared_metrics.enabled false
hermes config set telemetry.shared_metrics.send false
hermes config set approvals.mode manual
hermes config set approvals.timeout 300
hermes config set approvals.cron_mode deny
hermes config set approvals.deny '["cat*.env*", "less*.env*", "more*.env*", "head*.env*", "tail*.env*", "grep*.env*", "sed*.env*", "awk*.env*", "cut*.env*", "base64*.env*", "strings*.env*", "od*.env*", "xxd*.env*", "diff*.env*", "cat*auth.json*", "less*auth.json*", "more*auth.json*", "head*auth.json*", "tail*auth.json*", "grep*auth.json*", "sed*auth.json*", "awk*auth.json*", "cut*auth.json*", "base64*auth.json*", "strings*auth.json*", "od*auth.json*", "xxd*auth.json*", "diff*auth.json*", "cat*.ssh*", "less*.ssh*", "more*.ssh*", "head*.ssh*", "tail*.ssh*", "grep*.ssh*", "sed*.ssh*", "awk*.ssh*", "cut*.ssh*", "base64*.ssh*", "strings*.ssh*", "od*.ssh*", "xxd*.ssh*", "diff*.ssh*", "cat*id_rsa*", "less*id_rsa*", "more*id_rsa*", "head*id_rsa*", "tail*id_rsa*", "grep*id_rsa*", "sed*id_rsa*", "awk*id_rsa*", "cut*id_rsa*", "base64*id_rsa*", "strings*id_rsa*", "od*id_rsa*", "xxd*id_rsa*", "diff*id_rsa*", "cat*id_ed25519*", "less*id_ed25519*", "more*id_ed25519*", "head*id_ed25519*", "tail*id_ed25519*", "grep*id_ed25519*", "sed*id_ed25519*", "awk*id_ed25519*", "cut*id_ed25519*", "base64*id_ed25519*", "strings*id_ed25519*", "od*id_ed25519*", "xxd*id_ed25519*", "diff*id_ed25519*"]'

# Agent
hermes config set memory.nudge_interval 0
hermes config set memory.write_approval true
hermes config set gateway.message_timestamps.enabled true
hermes config set terminal.cwd /workspace
hermes config set terminal.backend docker
hermes config set terminal.container_cpu 4
hermes config set terminal.container_memory 4096
hermes config set terminal.docker_run_as_host_user true
for path in $HOME/workspace $HOME/.hermes/profiles/$profile/home/.config $HOME/.hermes/profiles/$profile/home/.ssh $HOME/.hermes/profiles/$profile/home/wiki
do
  [ ! -d "$path" ] && mkdir -p $path && chmod 700 $path
done
hermes config set terminal.docker_volumes "['$HOME/workspace:/workspace', '$HOME/.hermes/profiles/$profile/home/.config:/home/pn/.config', '$HOME/.hermes/profiles/$profile/home/.ssh:/home/pn/.ssh', $HOME/.hermes/profiles/$profile/home/wiki:/home/pn/wiki]"

# Skills
hermes config set curator.prune_builtins false
hermes config set skills.creation_nudge_interval 30
hermes config set skills.write_approval false
for skill in airtable architecture-diagram arxiv ascii-video baoyu-infographic blocked-page-recovery claude-code claude-design codebase-inspection codex competitor-news-monitor design-md dogfood gif-search github grounded-citations hermes-agent hermes-agent-skill-authoring humanizer inspecting-hermes-desktop-dom llm-wiki maps node-inspect-debugger opencode p5js pdf popular-web-designs product-price-monitor python-debugpy requesting-code-review simplify-code spike systematic-debugging test-driven-development xlsx xurl youtube-content
do
  hermes curator lock $skill
done
hermes config set skills.disabled '[box, computer-use, document-to-action-items, docx, email-inbox-triage, google-workspace, himalaya, manim-video, meeting-action-items, microsoft-office, obsidian, powerpoint, songsee, songwriting-and-ai-music, teams-meeting-pipeline, weekly-review-planning]'

# Toolsets and plugins
hermes tools enable --platform cli browser
hermes tools enable --platform cli clarify
hermes tools enable --platform cli code_execution
hermes tools enable --platform cli cronjob
hermes tools enable --platform cli delegation
hermes tools enable --platform cli file
hermes tools enable --platform cli image_gen
hermes tools enable --platform cli session_search
hermes tools enable --platform cli skills
hermes tools enable --platform cli terminal
hermes tools enable --platform cli todo
hermes tools enable --platform cli vision
hermes tools enable --platform cli web
hermes config set agent.disabled_toolsets '["video", "video_gen", "x_search", "kanban", "memory", "context_engine", "connections", "yuanbao", "computer_use", "a2a"]'
hermes plugins enable disk-cleanup
hermes plugins install --enable --yes-deps hermes_otel
hermes plugins install --enable --yes-deps hermes-memory-wiki
hermes plugins install --enable t1t4nium/hermes-agent-env-secret-redactor

# Sessions
hermes config set sessions.auto_archive false
hermes config set sessions.auto_archive_days 7
hermes config set sessions.auto_prune true
hermes config set sessions.retention_days 90
hermes config set sessions.vacuum_after_prune true

# STT
hermes pm install --extra stt-whisper
hermes config set stt.enabled true
hermes config set stt.local.model medium
hermes config set stt.local.device cpu
hermes config set stt.local.compute_type int8
hermes config set stt.local.language fr
hermes config set stt.provider local

# TTS
hermes tools enable --platform cli tts
hermes tools post-setup piper
hermes config set tts.piper.voice fr_FR-siwis-medium
hermes config set tts.piper.length_scale 1
hermes config set tts.provider piper
hermes config set voice.auto_tts false

# Display
hermes config set display.language en
hermes config set display.streaming true
hermes config set display.timestamps true
hermes config set display.show_reasoning false
hermes config set display.platforms.cli.show_reasoning false
hermes config set display.message_reactions false
hermes config set display.in_app_tips false
hermes config set display.in_app_tours false
hermes config set display.pet.enabled false

# List skills and tools
hermes skills list
hermes tools list

# Switch on default profile
hermes profile use default
