page 71214 "Integration Secret Setup"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    Caption = 'Integration Secret Setup';

    layout
    {
        area(Content)
        {
            group(Setup)
            {
                Caption = 'Setup';

                field(CredentialInput; CredentialInput)
                {
                    ApplicationArea = All;
                    Caption = 'Credential';
                    ExtendedDatatype = Masked;
                }
                field(CredentialStored; CredentialStored)
                {
                    ApplicationArea = All;
                    Caption = 'Credential stored';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(StoreCredential)
            {
                ApplicationArea = All;
                Caption = 'Store credential';
                Image = Save;

                trigger OnAction()
                begin
                    SecretStore.StoreCredential(CredentialInput);
                    Clear(CredentialInput);
                    UpdateStatus();
                end;
            }
            action(DeleteCredential)
            {
                ApplicationArea = All;
                Caption = 'Delete credential';
                Image = Delete;

                trigger OnAction()
                begin
                    SecretStore.DeleteCredential();
                    Clear(CredentialInput);
                    UpdateStatus();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        UpdateStatus();
    end;

    local procedure UpdateStatus()
    begin
        CredentialStored := SecretStore.HasCredential();
        CurrPage.Update(false);
    end;

    var
        SecretStore: Codeunit "Integration Secret Store";
        CredentialInput: Text[250];
        CredentialStored: Boolean;
}