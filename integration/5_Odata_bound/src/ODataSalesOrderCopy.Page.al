using Microsoft.Sales.Document;
using Microsoft.Sales.Setup;
using Microsoft.Utilities;

page 71250 SalesInvoiceCopy
{
    Caption = 'Sales invoice copy';
    PageType = Card;
    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = const(Invoice));
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Id; Rec.SystemId)
                {
                    ApplicationArea = All;
                    Caption = 'Id';
                    ToolTip = 'Specifies the unique identifier of the sales invoice.';
                }

                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Caption = 'No.';
                    ToolTip = 'Specifies the sales invoice number.';
                }

                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = All;
                    Caption = 'Sell-to Customer No.';
                    ToolTip = 'Specifies the customer who receives the sales invoice.';
                }
            }
        }
    }

    [ServiceEnabled]
    procedure Copy(var ActionContext: WebServiceActionContext)
    var
        FromSalesHeader: Record "Sales Header";
        ToSalesHeader: Record "Sales Header";
        SalesSetup: Record "Sales & Receivables Setup";
        CopyDocumentMgt: Codeunit "Copy Document Mgt.";
    begin
        FromSalesHeader.Get(Rec."Document Type", Rec."No.");
        FromSalesHeader.TestField(
            "Document Type", FromSalesHeader."Document Type"::Invoice);
        FromSalesHeader.TestField("Sell-to Customer No.");

        SalesSetup.Get();
        CopyDocumentMgt.SetProperties(
            true, false, false, false, true,
            SalesSetup."Exact Cost Reversing Mandatory", false);

        ToSalesHeader.Init();
        ToSalesHeader."Document Type" :=
            ToSalesHeader."Document Type"::Invoice;
        ToSalesHeader.SetHideValidationDialog(true);
        ToSalesHeader.Insert(true);

        CopyDocumentMgt.CopySalesDoc(
            "Sales Document Type From"::Invoice,
            FromSalesHeader."No.", ToSalesHeader);

        ToSalesHeader.Get(
            ToSalesHeader."Document Type", ToSalesHeader."No.");

        // Set the action context for the newly created sales invoice copy.
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::SalesInvoiceCopy);
        ActionContext.AddEntityKey(
            Rec.FieldNo(SystemId), ToSalesHeader.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Created);
    end;
}