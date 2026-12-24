using System.AI;
using System.Utilities;

codeunit 71232 "Contact AI Setup"
{
    [NonDebuggable]
    procedure SaveAuthorization(
        Endpoint: Text; Deployment: Text; ApiKeyText: Text)
    var
        ApiKey: SecretText;
    begin
        if (Endpoint = '') or
           (Deployment = '') or
           (ApiKeyText = '')
        then
            Error(
                'Endpoint, deployment, and API key must contain values.');

        if StrLen(ApiKeyText) > 215 then
            Error(
                'This exercise supports API keys of up to 215 ASCII characters.');

        ValidateEndpoint(Endpoint);
        ApiKey := ApiKeyText;

        if not IsolatedStorage.Set(
            EndpointKeyLbl, Endpoint, DataScope::Module)
        then
            Error('The endpoint could not be stored.');

        if not IsolatedStorage.Set(
            DeploymentKeyLbl, Deployment, DataScope::Module)
        then
            Error('The deployment could not be stored.');

        if not IsolatedStorage.SetEncrypted(
            ApiKeyLbl, ApiKey, DataScope::Module)
        then
            Error('The API key could not be stored.');
    end;

    procedure ApplyAuthorization(
        var AzureOpenAI: Codeunit "Azure OpenAI")
    var
        Endpoint: Text;
        Deployment: Text;
        ApiKey: SecretText;
    begin
        if not IsolatedStorage.Get(
            EndpointKeyLbl, DataScope::Module, Endpoint)
        then
            Error('The Azure OpenAI endpoint is not configured.');

        if not IsolatedStorage.Get(
            DeploymentKeyLbl, DataScope::Module, Deployment)
        then
            Error('The Azure OpenAI deployment is not configured.');

        if not IsolatedStorage.Get(
            ApiKeyLbl, DataScope::Module, ApiKey)
        then
            Error('The Azure OpenAI API key is not configured.');

        ValidateEndpoint(Endpoint);

        AzureOpenAI.SetAuthorization(
            Enum::"AOAI Model Type"::"Chat Completions",
            Endpoint,
            Deployment,
            ApiKey);
    end;

    procedure HasAuthorization(): Boolean
    begin
        exit(
            IsolatedStorage.Contains(
                EndpointKeyLbl, DataScope::Module) and
            IsolatedStorage.Contains(
                DeploymentKeyLbl, DataScope::Module) and
            IsolatedStorage.Contains(
                ApiKeyLbl, DataScope::Module));
    end;

    procedure DeleteAuthorization()
    begin
        if IsolatedStorage.Contains(
            EndpointKeyLbl, DataScope::Module)
        then
            IsolatedStorage.Delete(
                EndpointKeyLbl, DataScope::Module);

        if IsolatedStorage.Contains(
            DeploymentKeyLbl, DataScope::Module)
        then
            IsolatedStorage.Delete(
                DeploymentKeyLbl, DataScope::Module);

        if IsolatedStorage.Contains(
            ApiKeyLbl, DataScope::Module)
        then
            IsolatedStorage.Delete(
                ApiKeyLbl, DataScope::Module);
    end;

    local procedure ValidateEndpoint(Endpoint: Text)
    var
        EndpointUri: Codeunit Uri;
        Host: Text;
        NormalizedEndpoint: Text;
        ResourceName: Text;
        EndpointErr: Label 'Use an approved public Azure OpenAI HTTPS resource root without a path, query, credentials, or explicit port.';
    begin
        if not EndpointUri.IsWellFormedUriString(Endpoint, Enum::UriKind::Absolute) then
            Error(EndpointErr);

        EndpointUri.Init(Endpoint);
        Host := LowerCase(EndpointUri.GetHost());
        NormalizedEndpoint := LowerCase(Endpoint);

        if not Host.EndsWith('.openai.azure.com') then
            Error(EndpointErr);

        if (NormalizedEndpoint <> 'https://' + Host) and
           (NormalizedEndpoint <> 'https://' + Host + '/')
        then
            Error(EndpointErr);

        ResourceName := CopyStr(Host, 1, StrLen(Host) - StrLen('.openai.azure.com'));
        if (ResourceName = '') or (StrLen(ResourceName) > 63) then
            Error(EndpointErr);

        if ResourceName.StartsWith('-') or
           ResourceName.EndsWith('-') or
           (DelChr(ResourceName, '=', 'abcdefghijklmnopqrstuvwxyz0123456789-') <> '')
        then
            Error(EndpointErr);
    end;

    var
        EndpointKeyLbl: Label 'ContactAIEndpoint', Locked = true;
        DeploymentKeyLbl: Label 'ContactAIDeployment', Locked = true;
        ApiKeyLbl: Label 'ContactAIApiKey', Locked = true;
}