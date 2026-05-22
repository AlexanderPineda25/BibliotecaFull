param(
    [string]$ResourceGroup = "rg-biblioteca-demo-eastus2",
    [string]$Location = "eastus2",
    [string]$VmName = "vm-biblioteca-demo",
    [string]$VmSize = "Standard_B2s",
    [string]$AdminUsername = "azureuser",
    [string]$HfApiToken = "",
    [string]$HfModel = "facebook/bart-large-mnli",
    [string]$ChatbotProvider = "",
    [string]$GeminiApiKey = "",
    [string]$GeminiModel = "gemini-2.5-flash",
    [string]$GroqApiKey = "",
    [string]$GroqModel = "llama-3.1-8b-instant",
    [string]$OpenRouterApiKey = "",
    [string]$OpenRouterModel = "mistralai/mistral-7b-instruct:free"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$ArchivePath = Join-Path $ProjectRoot "biblioteca-deploy.tar.gz"
$EnvPath = Join-Path $ProjectRoot ".env.azure.generated"
$CloudInitPath = Join-Path $PSScriptRoot "cloud-init-docker.yml"

function Get-AzCli {
    $azCommand = Get-Command az -ErrorAction SilentlyContinue
    if ($azCommand) {
        return $azCommand.Source
    }

    $defaultAzPath = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"
    if (Test-Path $defaultAzPath) {
        return $defaultAzPath
    }

    throw "Azure CLI was not found. Install it or add az.cmd to PATH."
}

function Read-DotEnvValue {
    param(
        [string[]]$Paths,
        [string]$Name
    )

    foreach ($path in $Paths) {
        if (-not (Test-Path $path)) {
            continue
        }

        $match = Select-String -Path $path -Pattern "^$Name=(.+)$" | Select-Object -First 1
        if ($match) {
            return $match.Matches[0].Groups[1].Value.Trim()
        }
    }

    return ""
}

try {
    $Az = Get-AzCli
    $EnvCandidates = @(
        (Join-Path $ProjectRoot ".env"),
        (Join-Path $ProjectRoot "Biblioteca-Frontend\.env"),
        (Join-Path $ProjectRoot ".env.docker-verify")
    )

    if (-not $HfApiToken) {
        $HfApiToken = $env:HF_API_TOKEN
    }

    if (-not $HfApiToken) {
        $HfApiToken = Read-DotEnvValue -Paths $EnvCandidates -Name "HF_API_TOKEN"
    }

    if (-not $HfApiToken -or $HfApiToken -eq "replace_with_your_huggingface_token") {
        throw "HF_API_TOKEN was not found. Set it in .env, Biblioteca-Frontend\.env, or the HF_API_TOKEN environment variable."
    }

    $configuredModel = Read-DotEnvValue -Paths $EnvCandidates -Name "HF_MODEL"
    if ($configuredModel) {
        $HfModel = $configuredModel
    }

    if (-not $ChatbotProvider) {
        $ChatbotProvider = $env:CHATBOT_PROVIDER
    }
    if (-not $ChatbotProvider) {
        $ChatbotProvider = Read-DotEnvValue -Paths $EnvCandidates -Name "CHATBOT_PROVIDER"
    }
    if (-not $ChatbotProvider) {
        $ChatbotProvider = Read-DotEnvValue -Paths $EnvCandidates -Name "CHAT_PROVIDER"
    }

    if (-not $GeminiApiKey) {
        $GeminiApiKey = $env:GEMINI_API_KEY
    }
    if (-not $GeminiApiKey) {
        $GeminiApiKey = Read-DotEnvValue -Paths $EnvCandidates -Name "GEMINI_API_KEY"
    }
    $configuredGeminiModel = Read-DotEnvValue -Paths $EnvCandidates -Name "GEMINI_MODEL"
    if ($configuredGeminiModel) {
        $GeminiModel = $configuredGeminiModel
    }

    if (-not $GroqApiKey) {
        $GroqApiKey = $env:GROQ_API_KEY
    }
    if (-not $GroqApiKey) {
        $GroqApiKey = Read-DotEnvValue -Paths $EnvCandidates -Name "GROQ_API_KEY"
    }
    $configuredGroqModel = Read-DotEnvValue -Paths $EnvCandidates -Name "GROQ_MODEL"
    if ($configuredGroqModel) {
        $GroqModel = $configuredGroqModel
    }

    if (-not $OpenRouterApiKey) {
        $OpenRouterApiKey = $env:OPENROUTER_API_KEY
    }
    if (-not $OpenRouterApiKey) {
        $OpenRouterApiKey = Read-DotEnvValue -Paths $EnvCandidates -Name "OPENROUTER_API_KEY"
    }
    $configuredOpenRouterModel = Read-DotEnvValue -Paths $EnvCandidates -Name "OPENROUTER_MODEL"
    if ($configuredOpenRouterModel) {
        $OpenRouterModel = $configuredOpenRouterModel
    }

    & $Az account show --output none

    & $Az group create `
        --name $ResourceGroup `
        --location $Location `
        --output table

    $existingVm = & $Az vm list `
        --resource-group $ResourceGroup `
        --query "[?name=='$VmName'].name | [0]" `
        --output tsv
    $vmExists = -not [string]::IsNullOrWhiteSpace($existingVm)

    if (-not $vmExists) {
        & $Az vm create `
            --resource-group $ResourceGroup `
            --name $VmName `
            --image Ubuntu2204 `
            --size $VmSize `
            --admin-username $AdminUsername `
            --generate-ssh-keys `
            --custom-data $CloudInitPath `
            --output table

        if ($LASTEXITCODE -ne 0) {
            throw "Azure VM creation failed in $Location."
        }
    }

    $ports = @(4173, 3002, 3003, 5132, 15672)
    for ($index = 0; $index -lt $ports.Count; $index++) {
        $Port = $ports[$index]
        & $Az vm open-port `
            --resource-group $ResourceGroup `
            --name $VmName `
            --port $Port `
            --priority (1100 + $index) `
            --output none
    }

    $PublicIp = & $Az vm show `
        --resource-group $ResourceGroup `
        --name $VmName `
        --show-details `
        --query publicIps `
        --output tsv

    if (-not $PublicIp) {
        $PublicIp = & $Az vm list `
            --resource-group $ResourceGroup `
            --show-details `
            --query "[?name=='$VmName'].publicIps | [0]" `
            --output tsv
    }

    if (-not $PublicIp) {
        $PublicIp = & $Az network public-ip list `
            --resource-group $ResourceGroup `
            --query "[?contains(name, '$VmName')].ipAddress | [0]" `
            --output tsv
    }

    if (-not $PublicIp) {
        throw "Azure did not return a public IP for $VmName."
    }

    @"
POSTGRES_DB=catalog_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres123
FRONTEND_PORT=4173
IDENTITY_PORT=5132
CATALOG_PORT=3002
CHATBOT_PORT=3003
POSTGRES_PORT=5432
REDIS_PORT=6379
VITE_AUTH_SERVICE_URL=http://${PublicIp}:5132
VITE_CATALOG_SERVICE_URL=http://${PublicIp}:3002
VITE_CHATBOT_SERVICE_URL=http://${PublicIp}:3003
CORS_ORIGINS=http://${PublicIp}:4173
AI_PROVIDER=huggingface
HF_API_TOKEN=$HfApiToken
HF_MODEL=$HfModel
CHAT_PROVIDER=$ChatbotProvider
CHATBOT_PROVIDER=$ChatbotProvider
GEMINI_API_KEY=$GeminiApiKey
GEMINI_MODEL=$GeminiModel
GROQ_API_KEY=$GroqApiKey
GROQ_MODEL=$GroqModel
OPENROUTER_API_KEY=$OpenRouterApiKey
OPENROUTER_MODEL=$OpenRouterModel
OPENROUTER_REFERER=http://${PublicIp}:4173
OPENROUTER_TITLE=Biblioteca U
REDIS_URL=redis://localhost:6379
CHATBOT_STREAM_NAME=chatbot_events
CHATBOT_STREAM_GROUP=chatbot_logger
"@ | Set-Content -Path $EnvPath -Encoding utf8

    if (Test-Path $ArchivePath) {
        Remove-Item -LiteralPath $ArchivePath -Force
    }

    tar `
        --exclude="./Biblioteca-Frontend/node_modules" `
        --exclude="./.env" `
        --exclude="./.env.docker-verify" `
        --exclude="./Biblioteca-Frontend/.env" `
        --exclude="./biblioteca-deploy.tar.gz" `
        --exclude="./.env.azure.generated" `
        -czf $ArchivePath `
        -C $ProjectRoot .

    $Remote = "$AdminUsername@$PublicIp"
    ssh -o StrictHostKeyChecking=accept-new $Remote "mkdir -p ~/biblioteca-app"
    scp $ArchivePath "${Remote}:~/biblioteca-deploy.tar.gz"
    scp $EnvPath "${Remote}:~/biblioteca-app/.env"
    ssh $Remote "sudo cloud-init status --wait && tar -xzf ~/biblioteca-deploy.tar.gz -C ~/biblioteca-app && cd ~/biblioteca-app && sudo docker compose --env-file .env up -d --build"

    Write-Host ""
    Write-Host "Deployment finished."
    Write-Host "Frontend: http://${PublicIp}:4173"
    Write-Host "Catalog API health: http://${PublicIp}:3002/api/catalog/health"
    Write-Host "Chatbot API health: http://${PublicIp}:3003/api/chatbot/health"
    Write-Host "Identity API: http://${PublicIp}:5132/swagger"
    Write-Host "RabbitMQ Management: http://${PublicIp}:15672"
} finally {
    if (Test-Path $ArchivePath) {
        Remove-Item -LiteralPath $ArchivePath -Force
    }
    if (Test-Path $EnvPath) {
        Remove-Item -LiteralPath $EnvPath -Force
    }
}
