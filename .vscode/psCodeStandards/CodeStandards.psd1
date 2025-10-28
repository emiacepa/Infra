@{
    Severity            = @(
        'Error',
        'Warning'
    );
    IncludeDefaultRules = $true
    # 'PSAlignAssignmentStatement', - removed as unable to fix the rule in the code formatting
    #  'PSUseBOMForUnicodeEncodedFile',
    IncludeRules        = @(

        'PSAvoidAssignmentToAutomaticVariable',
        'PSAvoidDefaultValueForMandatoryParameter',
        'PSAvoidDefaultValueSwitchParameter',
        'PSAvoidExclaimOperator',
        'PSAvoidGlobalAliases1',
        'PSAvoidGlobalFunctions',
        'PSAvoidGlobalVars',
        'PSAvoidInvokingEmptyMembers',
        'PSAvoidLongLines',
        'PSAvoidMultipleTypeAttributes1',
        'PSAvoidNullOrEmptyHelpMessageAttribute',
        'PSAvoidOverwritingBuiltInCmdlets',
        'PSAvoidSemicolonsAsLineTerminators',
        'PSAvoidShouldContinueWithoutForce',
        'PSAvoidTrailingWhitespace',
        'PSAvoidUsingAllowUnencryptedAuthentication',
        'PSAvoidUsingBrokenHashAlgorithms',
        'PSAvoidUsingCmdletAliases',
        'PSAvoidUsingComputerNameHardcoded',
        'PSAvoidUsingConvertToSecureStringWithPlainText',
        'PSAvoidUsingDeprecatedManifestFields',
        'PSAvoidUsingDoubleQuotesForConstantString',
        'PSAvoidUsingEmptyCatchBlock',
        'PSAvoidUsingInvokeExpression',
        'PSAvoidUsingPlainTextForPassword',
        'PSAvoidUsingPositionalParameters',
        'PSAvoidUsingUsernameAndPasswordParams',
        'PSAvoidUsingWMICmdlet',
        'PSAvoidUsingWriteHost',
        'PSDSCDscExamplesPresent',
        'PSDSCDscTestsPresent',
        'PSDSCReturnCorrectTypesForDSCFunctions',
        'PSDSCStandardDSCFunctionsInResource',
        'PSDSCUseIdenticalMandatoryParametersForDSC',
        'PSDSCUseIdenticalParametersForDSC',
        'PSDSCUseVerboseMessageInDSCResource',
        'PSMisleadingBacktick',
        'PMissingModuleManifestField',
        'PSPlaceCloseBrace',
        'PSPlaceOpenBrace',
        'PSPossibleIncorrectComparisonWithNull',
        'PSPossibleIncorrectUsageOfAssignmentOperator',
        'PSPossibleIncorrectUsageOfRedirectionOperator',
        'PSProvideCommentHelp',
        'PSReservedCmdletChar',
        'PSReservedParams',
        'PSReviewUnusedParameter'
        'PSShouldProcess',
        'PSUseApprovedVerbs',
        'PSUseCmdletCorrectly',
        'PSUseCompatibleCmdlets',
        'PSUSECompatibleCommands',
        'PSUSECompatibleSyntax',
        'PSUSECompatibleTypes',
        'PSUSEConsistentIndentation',
        'PSUSEConsistentWhitespace',
        'PSUSECorrectCasing',
        'PSUSEDeclaredVarsMoreThanAssignments',
        'PSUSELiteralInitializerForHashtable',
        'PSUSEOutputTypeCorrectly',
        'PSUSEProcessBlockForPipelineCommand',
        'PSUSEPSCredentialType',
        'PSUSEShouldProcessForStateChangingFunctions',
        'PSUSESingularNouns',
        'PSUSESupportsShouldProcess',
        'PSUSEToExportFieldsInManifest',
        'PSUSEUsingScopeModifierInNewRunspaces',
        'PSUSEUTF8EncodingForHelpFile'
    );
    ExcludeRules        = @(
        'PSAvoidUsingWriteHost',
        'PSUseToExportFieldsInManifest',
        'PSUseShouldProcessForStateChangingFunctions',
        'PSAvoidUsingConvertToSecureStringWithPlainText',
        'PSReviewUnusedParameter',
        'PSAvoidUsingEmptyCatchBlock',
        'PSPossibleIncorrectComparisonWithNull'
    )
    Rules               = @{
        PSUseCompatibleCmdlets     = @{
            Compatibility = @('4.0')
        };
        PSPlaceOpenBrace           = @{
            Enable             = $true
            OnSameLine         = $true
            NewLineAfter       = $true
            IgnoreOneLineBlock = $true
        };
        PSPlaceCloseBrace          = @{
            Enable             = $false
            NewLineAfter       = $true
            IgnoreOneLineBlock = $true
            NoEmptyLineBefore  = $false
        };
        PSUseConsistentIndentation = @{
            Enable              = $false
            Kind                = 'space'
            IndentationSize     = 4
            PipelineIndentation = 'IncreaseIndentationForFirstPipeline'
        };
        PSUseConsistentWhitespace  = @{
            Enable                                  = $true
            CheckInnerBrace                         = $true
            CheckOpenBrace                          = $true
            CheckOpenParen                          = $true
            CheckOperator                           = $false
            CheckPipe                               = $true
            CheckPipeForRedundantWhitespace         = $true
            CheckSeparator                          = $true
            CheckParameter                          = $false
            IgnoreAssignmentOperatorInsideHashTable = $true
        };
        PSAlignAssignmentStatement = @{
            Enable         = $true
            CheckHashtable = $true
        };
        PSUseCorrectCasing         = @{
            Enable = $true
        };
        PSUseCompatibleCommands    = @{
            # Turns the rule on
            Enable         = $false

            # Lists the PowerShell platforms we want to check compatibility with
            TargetProfiles = @(
                'win-8_x64_10.0.17763.0_6.1.3_x64_4.0.30319.42000_core',
                'win-8_x64_10.0.17763.0_5.1.17763.316_x64_4.0.30319.42000_framework'
            )
        };
        PSUseCompatibleSyntax      = @{
            # This turns the rule on (setting it to false will turn it off)
            Enable         = $false

            # Simply list the targeted versions of PowerShell here
            TargetVersions = @(
                '7.0'
            )
        };
    }
}
