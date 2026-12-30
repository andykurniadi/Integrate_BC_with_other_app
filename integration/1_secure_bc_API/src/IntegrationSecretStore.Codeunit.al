codeunit 71213 "Integration Secret Store"
{
    [NonDebuggable]
    procedure StoreCredential(CredentialText: Text)
    var
        Credential: SecretText;
    begin
        if CredentialText = '' then
            Error('Credential must contain a value.');

        Credential := CredentialText;
        if IsolatedStorage.Contains(CredentialKeyLbl, DataScope::Company)
        then
            IsolatedStorage.Delete(CredentialKeyLbl, DataScope::Company);

        if not IsolatedStorage.Set(
            CredentialKeyLbl, Credential, DataScope::Company)
        then
            Error('The credential could not be stored.');
    end;

    procedure GetCredential() Credential: SecretText
    begin
        if not IsolatedStorage.Get(
            CredentialKeyLbl, DataScope::Company, Credential)
        then
            Error('No integration credential is configured for this company.');
    end;

    procedure AddAuthorizationHeader(var Headers: HttpHeaders)
    var
        Credential: SecretText;
        AuthorizationValue: SecretText;
    begin
        Credential := GetCredential();
        AuthorizationValue := SecretStrSubstNo('Bearer %1', Credential);
        Headers.Add('Authorization', AuthorizationValue);
    end;

    procedure HasCredential(): Boolean
    begin
        exit(IsolatedStorage.Contains(
            CredentialKeyLbl, DataScope::Company));
    end;

    procedure DeleteCredential()
    begin
        if IsolatedStorage.Contains(CredentialKeyLbl, DataScope::Company)
        then
            IsolatedStorage.Delete(CredentialKeyLbl, DataScope::Company);
    end;

    var
        CredentialKeyLbl: Label 'IntegrationCredential', Locked = true;
}