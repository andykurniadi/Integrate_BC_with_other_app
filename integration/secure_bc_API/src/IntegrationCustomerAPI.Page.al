page 71210 "Integration Customer API"
{
    PageType = API;
    APIPublisher = 'mandyk';
    APIGroup = 'integration';
    APIVersion = 'v1.0';
    EntityName = 'integrationCustomer';
    EntitySetName = 'integrationCustomers';
    EntityCaption = 'Integration customer';
    EntitySetCaption = 'Integration customers';
    SourceTable = Customer;
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(number; Rec."No.")
                {
                    Caption = 'Number';
                }
                field(displayName; Rec.Name)
                {
                    Caption = 'Display name';
                }
                field(email; Rec."E-Mail")
                {
                    Caption = 'Email';
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last modified date time';
                    Editable = false;
                }
            }
        }
    }

    [ServiceEnabled]
    procedure SetIntegrationEmail(
        var ActionContext: WebServiceActionContext; email: Text[80])
    begin
        if email = '' then
            Error('Email must contain a value.');

        Rec.Validate("E-Mail", email);
        Rec.Modify(true);

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Integration Customer API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}