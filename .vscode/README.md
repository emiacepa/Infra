# VSCode Settings

## Requirements

- Recent version of VSCode
- Pester 5.1.1 (Install-Module -Name pester -RequiredVersion 5.1.1)
- PSScriptAnalyzer (Install-Module -Name PSScriptAnalyzer -RequiredVersion 1.19.1))

## VSCode settings

The workspace will override your default settings ([details here](.vscode/../settings.json)) with the current baseline settings.

## VSCode Tasks

1. **Run code linting Tests** - Runs ARM-TTK, Pester and script anaylzer tests.  Pester will only run tests files you have created (*.build.tests.ps1), but script analyzer will run against all PowerShell Files
