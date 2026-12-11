<#
.SYNOPSIS
    Valida mecanicamente as regras estruturais, frontmatters, links, paridade de agentes
    e sincronia documental do repositorio gct-resources.

.PARAMETER RepoRoot
    Caminho raiz do repositorio. Padrao: diretorio pai da pasta scripts/.

.PARAMETER SyncAgents
    Regenera ai-resources/agents/<nome>.json a partir de <nome>.agent.md (fonte unica
    de verdade), eliminando divergencia manual entre os dois formatos exigidos pelo Kiro.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = '',
    [switch]$SyncAgents
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $RepoRoot = Split-Path -Parent $PSScriptRoot
}

$errors = New-Object System.Collections.Generic.List[string]
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Add-CheckError {
    param([string]$Rule, [string]$Location, [string]$Message, [string]$Fix)
    $errors.Add("[$Rule] ${Location}: $Message -> Correcao: $Fix")
}

function Read-Utf8Text {
    param([string]$Path)
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Remove-FencedCodeBlocks {
    param([string]$Markdown)
    # Remove blocos cercados por 3 ou mais crases/tils para nao validar placeholders de exemplos
    return [regex]::Replace($Markdown, '(?ms)^[ \t]*(`{3,}|~{3,})[^\r\n]*\r?\n.*?^[ \t]*\1[ \t]*\r?$', '')
}

function Escape-JsonString {
    param([string]$Text)
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $Text.ToCharArray()) {
        $code = [int][char]$ch
        switch ($code) {
            0x22 { [void]$sb.Append('\"') }
            0x5C { [void]$sb.Append('\\') }
            0x08 { [void]$sb.Append('\b') }
            0x0C { [void]$sb.Append('\f') }
            0x0A { [void]$sb.Append('\n') }
            0x0D { [void]$sb.Append('\r') }
            0x09 { [void]$sb.Append('\t') }
            default {
                if ($code -lt 0x20) {
                    [void]$sb.Append(('\\u{0:x4}' -f $code))
                } else {
                    [void]$sb.Append($ch)
                }
            }
        }
    }
    return $sb.ToString()
}

function Parse-AgentMarkdown {
    param([string]$Path)
    $raw = Read-Utf8Text -Path $Path
    $m = [regex]::Match($raw, '(?s)\A---\r?\n(.*?)\r?\n---(?:\r?\n)+(.*)\z')
    if (-not $m.Success) {
        return $null
    }
    $fmText = $m.Groups[1].Value
    $body = ($m.Groups[2].Value -replace "`r`n", "`n").Trim("`n") + "`n"

    $meta = @{}
    foreach ($line in ($fmText -split "\r?\n")) {
        if ($line -match '^\s*([A-Za-z0-9_-]+)\s*:\s*(.+?)\s*$') {
            $meta[$Matches[1]] = $Matches[2]
        }
    }
    return [pscustomobject]@{
        FrontmatterRaw = $fmText
        Meta           = $meta
        Body           = $body
    }
}

$skillsRoot = Join-Path $RepoRoot 'ai-resources\skills'
$agentsRoot = Join-Path $RepoRoot 'ai-resources\agents'
$readmePath = Join-Path $RepoRoot 'README.md'
$agentsDocPath = Join-Path $RepoRoot 'AGENTS.md'
$changelogPath = Join-Path $RepoRoot 'CHANGELOG.md'

foreach ($req in @($skillsRoot, $agentsRoot, $readmePath, $agentsDocPath, $changelogPath)) {
    if (-not (Test-Path $req)) {
        Write-Error "Estrutura basica ausente: $req"
        exit 1
    }
}

# ==============================================================================
# 1. Agentes: Paridade .agent.md <-> .json e proibicao de allowedTools (Kiro)
# ==============================================================================
$agentMdFiles = @(Get-ChildItem -Path $agentsRoot -Filter '*.agent.md' -File)
$agentJsonFiles = @(Get-ChildItem -Path $agentsRoot -Filter '*.json' -File)

foreach ($mdFile in $agentMdFiles) {
    $base = $mdFile.Name -replace '\.agent\.md$', ''
    $relMd = "ai-resources/agents/$($mdFile.Name)"
    $jsonPath = Join-Path $agentsRoot "$base.json"
    $relJson = "ai-resources/agents/$base.json"

    $parsed = Parse-AgentMarkdown -Path $mdFile.FullName
    if ($null -eq $parsed) {
        Add-CheckError 'AGENT-FM' $relMd 'Frontmatter YAML ausente ou malformado.' 'Inicie o arquivo com bloco --- YAML --- seguido do corpo Markdown.'
        continue
    }

    if ($parsed.Meta.ContainsKey('allowedTools')) {
        Add-CheckError 'KIRO-ALLOWED-TOOLS' $relMd 'Campo proibido allowedTools encontrado.' 'Remova allowedTools (faz o Kiro ocultar o agente no IDE); mantenha includeMcpJson: true e tools: ["*"].'
    }

    if ($SyncAgents) {
        $toolsList = New-Object System.Collections.Generic.List[string]
        if ($parsed.Meta.ContainsKey('tools')) {
            foreach ($tm in [regex]::Matches($parsed.Meta['tools'], '"([^"]+)"')) {
                $toolsList.Add($tm.Groups[1].Value)
            }
        }
        if ($toolsList.Count -eq 0) { $toolsList.Add('*') }

        $incMcpStr = 'true'
        if ($parsed.Meta.ContainsKey('includeMcpJson') -and $parsed.Meta['includeMcpJson'].Trim().ToLowerInvariant() -eq 'false') {
            $incMcpStr = 'false'
        }
        $toolsJson = '[' + (($toolsList | ForEach-Object { '"' + (Escape-JsonString $_) + '"' }) -join ', ') + ']'
        $finalJson = @(
            '{'
            ('  "name": "{0}",' -f (Escape-JsonString $parsed.Meta['name']))
            ('  "description": "{0}",' -f (Escape-JsonString $parsed.Meta['description']))
            ('  "includeMcpJson": {0},' -f $incMcpStr)
            ('  "tools": {0},' -f $toolsJson)
            ('  "prompt": "{0}"' -f (Escape-JsonString $parsed.Body))
            '}'
        ) -join "`r`n"
        [System.IO.File]::WriteAllText($jsonPath, $finalJson + "`r`n", $utf8NoBom)
        Write-Host "Sincronizado: $relJson a partir de $relMd" -ForegroundColor Cyan
    }

    if (-not (Test-Path $jsonPath)) {
        Add-CheckError 'AGENT-PAIR' $relMd "Arquivo par $relJson nao encontrado." "Execute .\scripts\Validate-Repository.ps1 -SyncAgents para gerar $relJson."
        continue
    }

    try {
        $jsonObj = Read-Utf8Text -Path $jsonPath | ConvertFrom-Json
    } catch {
        Add-CheckError 'AGENT-JSON' $relJson "JSON invalido: $($_.Exception.Message)" 'Corrija a sintaxe JSON ou rode com -SyncAgents.'
        continue
    }

    if ($jsonObj.PSObject.Properties.Name -contains 'allowedTools') {
        Add-CheckError 'KIRO-ALLOWED-TOOLS' $relJson 'Campo proibido allowedTools encontrado no JSON.' 'Remova allowedTools; o Kiro deixa de listar agentes customizados com esse campo.'
    }

    if (-not ($jsonObj.PSObject.Properties.Name -contains 'tools') -or @($jsonObj.tools).Count -eq 0 -or @(@($jsonObj.tools) | Where-Object { $_ -isnot [string] }).Count -gt 0) {
        Add-CheckError 'AGENT-TOOLS' $relJson "Campo 'tools' deve ser um array JSON plano de strings (ex.: [""*""])." 'Corrija tools ou rode .\scripts\Validate-Repository.ps1 -SyncAgents.'
    }

    foreach ($prop in @('name', 'description')) {
        $mdVal = $parsed.Meta[$prop]
        $jsVal = [string]$jsonObj.$prop
        if ($mdVal -ne $jsVal) {
            Add-CheckError 'AGENT-SYNC' "$relMd <-> $relJson" "Campo '$prop' diverge entre .agent.md ('$mdVal') e .json ('$jsVal')." 'Alinhe em .agent.md e rode .\scripts\Validate-Repository.ps1 -SyncAgents.'
        }
    }

    $jsonPrompt = ([string]$jsonObj.prompt -replace "`r`n", "`n").Trim("`n") + "`n"
    if ($parsed.Body -ne $jsonPrompt) {
        Add-CheckError 'AGENT-SYNC' "$relMd <-> $relJson" 'O corpo Markdown de .agent.md diverge do campo prompt de .json.' 'Consolide o texto completo em .agent.md e rode .\scripts\Validate-Repository.ps1 -SyncAgents.'
    }
}

foreach ($jsFile in $agentJsonFiles) {
    $base = $jsFile.BaseName
    $mdCounterpart = Join-Path $agentsRoot "$base.agent.md"
    if (-not (Test-Path $mdCounterpart)) {
        Add-CheckError 'AGENT-PAIR' "ai-resources/agents/$($jsFile.Name)" "Arquivo par $base.agent.md nao encontrado." "Crie $base.agent.md ou remova o JSON orfao."
    }
}

# ==============================================================================
# 2. Skills: Frontmatter, kebab-case, gatilhos, SemVer e arquivos orfaos
# ==============================================================================
$skillDirs = @(Get-ChildItem -Path $skillsRoot -Directory)

foreach ($dir in $skillDirs) {
    $skillName = $dir.Name
    $relDir = "ai-resources/skills/$skillName"

    if ($skillName -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
        Add-CheckError 'SKILL-KEBAB' $relDir "Nome de pasta '$skillName' fora de kebab-case." 'Renomeie a pasta usando apenas letras minusculas, digitos e hifens.'
    }

    $skillMdPath = Join-Path $dir.FullName 'SKILL.md'
    $relSkillMd = "$relDir/SKILL.md"
    if (-not (Test-Path $skillMdPath)) {
        Add-CheckError 'SKILL-FILE' $relDir 'SKILL.md obrigatorio ausente.' "Crie $relSkillMd com frontmatter YAML e fluxo da skill."
        continue
    }

    $rawSkill = Read-Utf8Text -Path $skillMdPath
    $fmMatch = [regex]::Match($rawSkill, '(?s)\A---\r?\n(.*?)\r?\n---\r?\n')
    if (-not $fmMatch.Success) {
        Add-CheckError 'SKILL-FM' $relSkillMd 'Frontmatter YAML ausente no topo do SKILL.md.' 'Adicione bloco --- name, description, license, metadata --- no inicio do arquivo.'
        continue
    }

    $fm = $fmMatch.Groups[1].Value

    $nameMatch = [regex]::Match($fm, '(?m)^name:\s*[''"]?([^\r\n''"]+)[''"]?\s*$')
    if (-not $nameMatch.Success) {
        Add-CheckError 'SKILL-FM-NAME' $relSkillMd "Campo 'name' ausente no frontmatter." "Adicione 'name: $skillName'."
    } elseif ($nameMatch.Groups[1].Value.Trim() -ne $skillName) {
        Add-CheckError 'SKILL-FM-NAME' $relSkillMd "Campo name ('$($nameMatch.Groups[1].Value.Trim())') difere da pasta ('$skillName')." "Iguale 'name' ao nome exato da pasta ('$skillName')."
    }

    if ($fm -notmatch '(?m)^license:\s*\S+') {
        Add-CheckError 'SKILL-FM-LICENSE' $relSkillMd "Campo 'license' ausente no frontmatter." "Adicione 'license: MIT'."
    }

    if ($fm -notmatch '(?m)^description:\s*') {
        Add-CheckError 'SKILL-FM-DESC' $relSkillMd "Campo 'description' ausente no frontmatter." 'Descreva o que a skill faz e encerre com frases reais de acionamento.'
    } elseif ($fm -notmatch '(?is)Use quando\b') {
        Add-CheckError 'SKILL-TRIGGER' $relSkillMd "A 'description' nao contem clausula de acionamento ('Use quando...')." "Termine a description com 'Use quando o usuario disser: ...'."
    }

    if ($fm -notmatch '(?m)^metadata:\s*$') {
        Add-CheckError 'SKILL-FM-META' $relSkillMd "Bloco 'metadata:' ausente no frontmatter." 'Adicione metadata com domain, maintainer, version e category.'
    } else {
        foreach ($metaKey in @('domain', 'maintainer', 'version', 'category')) {
            if ($fm -notmatch "(?m)^\s+${metaKey}:\s*\S+") {
                Add-CheckError 'SKILL-FM-META' $relSkillMd "Campo 'metadata.$metaKey' ausente." "Preencha '$metaKey' dentro de metadata."
            }
        }
        $verMatch = [regex]::Match($fm, '(?m)^\s+version:\s*[''"]?([^\r\n''"]+)[''"]?\s*$')
        if ($verMatch.Success -and ($verMatch.Groups[1].Value.Trim() -notmatch '^\d+\.\d+\.\d+$')) {
            Add-CheckError 'SKILL-SEMVER' $relSkillMd "Versao '$($verMatch.Groups[1].Value.Trim())' fora do padrao SemVer (X.Y.Z)." 'Use formato SemVer como 1.0.0.'
        }
    }

    # Verifica se todo arquivo em references/ e scripts/ da skill e citado na propria skill (evita arquivos orfaos)
    $allSkillDocs = @(Get-ChildItem -Path $dir.FullName -Recurse -Filter '*.md' -File)
    $combinedText = ($allSkillDocs | ForEach-Object { Read-Utf8Text -Path $_.FullName }) -join "`n"
    foreach ($subFolder in @('references', 'scripts')) {
        $subPath = Join-Path $dir.FullName $subFolder
        if (Test-Path $subPath) {
            foreach ($child in (Get-ChildItem -Path $subPath -Recurse -File)) {
                if ($combinedText -notmatch [regex]::Escape($child.Name)) {
                    Add-CheckError 'SKILL-ORPHAN' "$relDir/$subFolder/$($child.Name)" 'Arquivo nao referenciado por nenhum .md da skill (nunca sera carregado sob demanda).' "Referencie $($child.Name) a partir de SKILL.md ou remova o arquivo orfao."
                }
            }
        }
    }
}

# ==============================================================================
# 3. Links Markdown locais e caminhos obsoletos pos-reestruturacao
# ==============================================================================
$mdToScan = @(Get-Item $readmePath, $agentsDocPath) + @(Get-ChildItem -Path (Join-Path $RepoRoot 'ai-resources') -Recurse -Filter '*.md' -File)

foreach ($md in $mdToScan) {
    $relPath = $md.FullName.Substring($RepoRoot.Length + 1) -replace '\\', '/'
    $cleanMd = Remove-FencedCodeBlocks -Markdown (Read-Utf8Text -Path $md.FullName)

    foreach ($linkMatch in [regex]::Matches($cleanMd, '(?<!!)\[[^\]]+\]\(([^)]+)\)')) {
        $target = $linkMatch.Groups[1].Value.Trim()
        if ($target -match '^(https?:|mailto:|#|file:|conversation:)') { continue }
        # Remove ancora (#L10, #secao) e query
        $pathPart = ($target -split '#')[0].Trim()
        if ([string]::IsNullOrWhiteSpace($pathPart)) { continue }
        if ($pathPart -match '[<>{}]') { continue } # placeholder

        $resolved = Join-Path $md.DirectoryName ($pathPart -replace '/', '\')
        if (-not (Test-Path $resolved)) {
            Add-CheckError 'BROKEN-LINK' $relPath "Link quebrado para '$target'." "Corrija o caminho relativo ou crie o arquivo apontado."
        }
    }
}

# Caminho legado pre-ai-resources em AGENTS.md
$agentsDocClean = Remove-FencedCodeBlocks -Markdown (Read-Utf8Text -Path $agentsDocPath)
if ($agentsDocClean -match '(?<![A-Za-z0-9_/-])skills/\*/SKILL\.md') {
    Add-CheckError 'STALE-PATH' 'AGENTS.md' "Referencia obsoleta a 'skills/*/SKILL.md' (anterior a reestruturacao para ai-resources/)." "Atualize para 'ai-resources/skills/*/SKILL.md'."
}

# ==============================================================================
# 4. Bloqueio de regressao para nomes legados de MCP (commit 2b68ef9)
# ==============================================================================
$legacyPatterns = @(
    @{ Id = 'LEGACY-MCP'; Pattern = '\badvpl-tlpp-mcp-docs\b'; Msg = "Servidor MCP legado 'advpl-tlpp-mcp-docs' citado."; Fix = "Substitua por 'totvs-protheus-mcp' (ou 'totvs-produtos-solucoes-cross-mcp' para get-jira-issue)." },
    @{ Id = 'LEGACY-TOOL'; Pattern = '\bget-code-chunks\b'; Msg = "Tool legada 'get-code-chunks' citada."; Fix = "Substitua por 'get-source-symbol' ou 'get-source-file'." },
    @{ Id = 'LEGACY-TOOL'; Pattern = '(?<![A-Za-z0-9_-])code-search\b'; Msg = "Tool legada 'code-search' citada."; Fix = "Substitua por 'source-code-search'." }
)

foreach ($md in $mdToScan) {
    $relPath = $md.FullName.Substring($RepoRoot.Length + 1) -replace '\\', '/'
    $raw = Read-Utf8Text -Path $md.FullName
    foreach ($rule in $legacyPatterns) {
        if ($raw -match $rule.Pattern) {
            Add-CheckError $rule.Id $relPath $rule.Msg $rule.Fix
        }
    }
}

# ==============================================================================
# 5. Sincronia de README.md (tabela de skills, agentes e arvore de estrutura)
# ==============================================================================
$readmeText = Read-Utf8Text -Path $readmePath

foreach ($dir in $skillDirs) {
    $sName = $dir.Name
    $expectedLink = "[$sName](ai-resources/skills/$sName/SKILL.md)"
    if ($readmeText -notmatch [regex]::Escape($expectedLink)) {
        Add-CheckError 'README-SKILL-TABLE' 'README.md' "Skill '$sName' ausente da tabela ## Skills." "Adicione uma linha com $expectedLink na tabela ## Skills do README.md."
    }
}

foreach ($tableLink in [regex]::Matches($readmeText, '\[([a-z0-9-]+)\]\(ai-resources/skills/([a-z0-9-]+)/SKILL\.md\)')) {
    $listedSkill = $tableLink.Groups[2].Value
    if (-not (Test-Path (Join-Path $skillsRoot $listedSkill))) {
        Add-CheckError 'README-GHOST-SKILL' 'README.md' "Skill '$listedSkill' listada no README.md nao existe em ai-resources/skills/." 'Remova ou renomeie a entrada na tabela ## Skills.'
    }
}

# Extrai o bloco da arvore em ## Estrutura e confere todos os arquivos reais de ai-resources/
$treeBlockMatch = [regex]::Match($readmeText, '(?s)## Estrutura\s+```\r?\n(.*?)\r?\n```')
if (-not $treeBlockMatch.Success) {
    Add-CheckError 'README-TREE' 'README.md' 'Bloco de arvore em ## Estrutura nao encontrado.' 'Mantenha o bloco cercado com a arvore de ai-resources/ em ## Estrutura.'
} else {
    $treeBlock = $treeBlockMatch.Groups[1].Value
    $allAiFiles = @(Get-ChildItem -Path (Join-Path $RepoRoot 'ai-resources') -Recurse -File)
    foreach ($f in $allAiFiles) {
        if ($treeBlock -notmatch "(?m)(?:\u251C\u2500\u2500 |\u2514\u2500\u2500 )$([regex]::Escape($f.Name))\s*$") {
            $relF = $f.FullName.Substring($RepoRoot.Length + 1) -replace '\\', '/'
            Add-CheckError 'README-TREE-MISSING' 'README.md' "Arquivo '$relF' nao aparece na arvore ## Estrutura." "Inclua '$($f.Name)' na posicao correspondente da arvore do README.md."
        }
    }
}

# ==============================================================================
# 6. CHANGELOG.md: Keep a Changelog e datas mensais YYYY-MM
# ==============================================================================
$changelogText = Read-Utf8Text -Path $changelogPath

$unreleasedLabel = "N$([char]0x00E3)o publicado"
if ($changelogText -notmatch '(?m)^## \[N\u00E3o publicado\]\s*$') {
    Add-CheckError 'CHANGELOG-UNRELEASED' 'CHANGELOG.md' "Secao '## [$unreleasedLabel]' ausente." "Mantenha '## [$unreleasedLabel]' no topo do historico para mudancas em andamento."
}

foreach ($relHeader in [regex]::Matches($changelogText, '(?m)^## \[(?!N\u00E3o publicado\])([^\]]+)\]\s*-\s*(\S+)\s*$')) {
    $ver = $relHeader.Groups[1].Value
    $dateStr = $relHeader.Groups[2].Value
    if ($dateStr -match '^\d{4}-\d{2}-\d{2}$') {
        Add-CheckError 'CHANGELOG-DATE' 'CHANGELOG.md' "Versao [$ver] usa data com dia ('$dateStr'), proibido pelo AGENTS.md." "Use apenas data mensal YYYY-MM (ex.: '$($dateStr.Substring(0,7))')."
    } elseif ($dateStr -notmatch '^\d{4}-\d{2}$') {
        Add-CheckError 'CHANGELOG-DATE' 'CHANGELOG.md' "Versao [$ver] usa formato de data invalido ('$dateStr')." 'Use formato mensal YYYY-MM (ex.: 2026-12).'
    }
}

$allowedCats = @('Adicionado', 'Modificado', 'Corrigido', 'Removido', "Seguran$([char]0x00E7)a")
foreach ($catMatch in [regex]::Matches($changelogText, '(?m)^### (.+?)\s*$')) {
    $cat = $catMatch.Groups[1].Value.Trim()
    if ($allowedCats -notcontains $cat) {
        Add-CheckError 'CHANGELOG-CATEGORY' 'CHANGELOG.md' "Categoria '### $cat' fora do padrao Keep a Changelog." "Use apenas: $($allowedCats -join ', ')."
    }
}

# ==============================================================================
# Resultado
# ==============================================================================
if ($errors.Count -gt 0) {
    Write-Host "`nVALIDACAO FALHOU -- $($errors.Count) violacao(oes) encontrada(s):" -ForegroundColor Red
    foreach ($err in $errors) {
        Write-Host "  - $err" -ForegroundColor Yellow
    }
    exit 1
}

Write-Host "VALIDACAO OK -- $($skillDirs.Count) skills, $($agentMdFiles.Count) agente(s), README.md, AGENTS.md e CHANGELOG.md consistentes." -ForegroundColor Green
exit 0
