# ================================
# Llama.cpp Server Launcher
# ================================

# ---- Model paths ----
# $ModelPath  = "C:\llama.cpp\models\qwen35b\Qwen3.5-35B-A3B-Q4_K_M.gguf"
# $MMProjPath = "C:\llama.cpp\models\qwen35b\mmproj-F16.gguf"
# $ModelPath  = "C:\llama.cpp\models\qwen36b\Qwen3.6-35B-A3B-UD-Q4_K_M.gguf"
# $MMProjPath = "C:\llama.cpp\models\qwen36b\mmproj-F16.gguf"
$ModelPath  = "C:\llama.cpp\models\qwen36b-q8\Qwen3.6-35B-A3B-UD-Q8_K_XL.gguf"
$MMProjPath = "C:\llama.cpp\models\qwen36b-q8\mmproj-F16.gguf"
$Alias      = "qwen36b"

# ---- Network ----
$BindHost = "0.0.0.0"
$Port     = 8080
$ApiKey   = "sk-your-secret-key"

# ---- Performance tuning ----
# 97 GB VRAM (RTX PRO 6000 Blackwell) — full model fits, plenty of headroom
# 262144 = 256k context (native max for Qwen3.6)
$ContextSize = 262144
$GpuLayers   = 999
$Parallel    = 1
$BatchSize   = 4096

# ---- KV cache ----
# q8_0 is the recommended sweet spot for Qwen3.6 (per community testing)
# Use f16 if you encounter tool-call JSON errors and want maximum precision
$KV_K = "q8_0"
$KV_V = "q8_0"

# ---- Sampling (Unsloth recommended for thinking + coding mode) ----
# Use temp 1.0 if you experience looping at 0.6
$Temperature = 0.6
$TopP        = 0.95
$TopK        = 20
$MinP        = 0.0
$RepeatPenalty = 1.0   # no penalty — recommended by Unsloth and community

# ---- Reasoning ----
$ReasoningBudget = 4096

# ---- Optional flags ----
$UseFlashAttention = $true
$AutoRestart       = $true

# ---- Logging ----
$LogFile = "C:\llama.cpp\server.log"

# ================================
# Validation
# ================================
if (!(Test-Path $ModelPath)) {
    Write-Error "Model not found: $ModelPath"
    exit 1
}

if (!(Test-Path $MMProjPath)) {
    Write-Error "MMProj not found: $MMProjPath"
    exit 1
}

# ================================
# Build Arguments
# ================================
$serverArgs = @(
    "-m",          $ModelPath,
    "--mmproj",    $MMProjPath,
    "--host",      $BindHost,
    "--port",      "$Port",
    "--alias",     $Alias,
    "--api-key",   $ApiKey,
    "-c",          "$ContextSize",
    "--parallel",  "$Parallel",
    "-ngl",        "$GpuLayers",
    "-b",          "$BatchSize",
    "-ctk",        $KV_K,
    "-ctv",        $KV_V,
    "--temp",      "$Temperature",
    "--top-p",     "$TopP",
    "--top-k",     "$TopK",
    "--min-p",     "$MinP",
    "--repeat-penalty", "$RepeatPenalty",
    "--reasoning-budget", "$ReasoningBudget"
)

if ($UseFlashAttention) {
    $serverArgs += @("-fa", "on")
}

# ================================
# Launch Loop
# ================================
Write-Host "================================"
Write-Host " Llama.cpp Server"
Write-Host "================================"
Write-Host "Model   : $Alias"
Write-Host "File    : $ModelPath"
Write-Host "Context : $ContextSize tokens"
Write-Host "Endpoint: http://${BindHost}:$Port"
Write-Host "================================"
Write-Host ""

do {
    & "C:\llama.cpp\llama-server.exe" @serverArgs 2>&1 | Tee-Object -FilePath $LogFile -Append

    if ($AutoRestart) {
        Write-Host ""
        Write-Host "Server stopped. Restarting in 3 seconds..."
        Start-Sleep -Seconds 3
    }

} while ($AutoRestart)