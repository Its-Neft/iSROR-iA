# Script Samples

## Local reference scripts

- `F:\Blender Conect\chat_cooldown.lua`
- `F:\Blender Conect\captcha_goods.lua`
- `F:\Blender Conect\kill_tracker.lua`
- `F:\Blender Conect\teleport_control.lua`

## What each sample teaches

### chat_cooldown.lua

- `OnChat_Control`
- Redis TTL throttling
- fail-open if Redis is unavailable
- notice then block

### captcha_goods.lua

- `OnSellGoods_Control`
- `OnCaptchaValidated`
- short-lived verification windows
- anti-bot flow before economy action

### kill_tracker.lua

- `OnMonsterKilled`
- increment in Redis
- threshold milestone logic
- player-facing notices

### teleport_control.lua

- `OnTeleport_Control`
- job-based access rule
- direct block with notice
- local use of `API_GetPlayerJobType` pending official revalidation
