<#
Publish project to GitHub (PowerShell script)
USAGE:
1. Place this script in your project folder (root with index.html).
2. Edit the variables $GitHubUser and $RepoName below.
3. Open PowerShell, navigate to the project folder and run:
   .\publish_to_github.ps1
4. If you don't have GitHub CLI (gh), the script will attempt to use git only.
NOTE: You will need to authenticate. Recommended: install GitHub CLI and run `gh auth login` first.
#>

param()

# --- CONFIGURE THESE ---
$GitHubUser = 'd-albin'      
$RepoName = 'projeto-ia-risco-documental'  
$CommitMessage = 'Publicação inicial do Projeto Risco IA'
# -----------------------

function Check-Command($cmd) {
    $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue)
}

Write-Host "Iniciando publicação do projeto..." -ForegroundColor Cyan

# Check if git is available
if (-not (Check-Command git)) {
    Write-Error "git não encontrado. Instale o Git (https://git-scm.com/) e tente novamente."
    exit 1
}

# Initialize git repo if not exists
if (-not (Test-Path .git)) {
    git init
    Write-Host "Repositório Git inicializado."
} else {
    Write-Host "Repositório Git já existe."
}

git add .
git commit -m "$CommitMessage" 2>$null

# Try to use GitHub CLI if available
if (Check-Command gh) {
    Write-Host "GitHub CLI detectado. Tentando criar repositório remoto..." -ForegroundColor Green
    # Check if repo exists under user
    $exists = gh repo view $GitHubUser/$RepoName 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Repositório remoto já existe. Fazendo push para o origin/main..."
        git remote remove origin 2>$null
        git remote add origin "https://github.com/$GitHubUser/$RepoName.git"
        git branch -M main
        git push -u origin main
        Write-Host "Push concluído."
    } else {
        Write-Host "Criando repositório no GitHub via gh..."
        gh repo create $GitHubUser/$RepoName --public --source=. --remote=origin --push
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Repositório criado e conteúdo enviado com sucesso!"
        } else {
            Write-Error "Falha ao criar repositório via gh. Você pode criar manualmente no site e executar o push."
        }
    }
} else {
    Write-Host "GitHub CLI (gh) não encontrado. Tentando configurar remoto com git..."
    $remoteUrl = "https://github.com/$GitHubUser/$RepoName.git"
    # Try to add remote and push (repo must exist)
    git remote remove origin 2>$null
    git remote add origin $remoteUrl
    git branch -M main
    Write-Host "Tentando push para $remoteUrl"
    git push -u origin main
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Push concluído com sucesso."
    } else {
        Write-Warning "Push falhou. Se o repositório não existir, crie-o manualmente em https://github.com/new e rode o script novamente."
    }
}

Write-Host "Pronto! Acesse: https://$GitHubUser.github.io/$RepoName" -ForegroundColor Yellow
