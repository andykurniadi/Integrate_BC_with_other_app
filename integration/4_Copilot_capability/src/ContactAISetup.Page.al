page 71233 "Contact AI Setup"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    Caption = 'Contact AI Setup';

    layout
    {
        area(Content)
        {
            group(Connection)
            {
                Caption = 'Connection';

                field(Endpoint; Endpoint)
                {
                    ApplicationArea = All;
                    Caption = 'Azure OpenAI endpoint';
                }
                field(Deployment; Deployment)
                {
                    ApplicationArea = All;
                    Caption = 'Deployment name';
                }
                field(ApiKeyInput; ApiKeyInput)
                {
                    ApplicationArea = All;
                    Caption = 'API key';
                    ExtendedDatatype = Masked;
                }
                field(AuthorizationStored; AuthorizationStored)
                {
                    ApplicationArea = All;
                    Caption = 'Authorization stored';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SaveAuthorization)
            {
                ApplicationArea = All;
                Caption = 'Save authorization';
                Image = Save;

                trigger OnAction()
                begin
                    Setup.SaveAuthorization(Endpoint, Deployment, ApiKeyInput);
                    Clear(ApiKeyInput);
                    UpdateStatus();
                end;
            }
            action(DeleteAuthorization)
            {
                ApplicationArea = All;
                Caption = 'Delete authorization';
                Image = Delete;

                trigger OnAction()
                begin
                    Setup.DeleteAuthorization();
                    Clear(ApiKeyInput);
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
        AuthorizationStored := Setup.HasAuthorization();
        CurrPage.Update(false);
    end;

    var
        Setup: Codeunit "Contact AI Setup";
        Endpoint: Text[250];
        Deployment: Text[100];
        ApiKeyInput: Text[250];
        AuthorizationStored: Boolean;
}