page 71201 "REST Integration Test"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Tasks;
    Caption = 'REST Integration Test';

    layout
    {
        area(Content)
        {
            group(Request)
            {
                Caption = 'Request';

                field(ExternalOrderNo; ExternalOrderNo)
                {
                    ApplicationArea = All;
                    Caption = 'External Order No.';
                }
                field(Description; Description)
                {
                    ApplicationArea = All;
                    Caption = 'Description';
                }
                field(Quantity; Quantity)
                {
                    ApplicationArea = All;
                    Caption = 'Quantity';
                    MinValue = 0;
                }
                field(PostId; PostId)
                {
                    ApplicationArea = All;
                    Caption = 'Post ID';
                    MinValue = 1;
                }
                field(UserId; UserId)
                {
                    ApplicationArea = All;
                    Caption = 'User ID';
                    MinValue = 1;
                }
            }
            group(Outcome)
            {
                Caption = 'Outcome';

                field(ResultText; ResultText)
                {
                    ApplicationArea = All;
                    Caption = 'Result';
                    Editable = false;
                    MultiLine = true;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateOrder)
            {
                ApplicationArea = All;
                Caption = 'Create order';
                Image = New;

                trigger OnAction()
                begin
                    ResultText := RestClient.CreateOrder(
                        ExternalOrderNo, Description, Quantity);
                end;
            }
            action(GetOrder)
            {
                ApplicationArea = All;
                Caption = 'Get order';
                Image = Find;

                trigger OnAction()
                begin
                    ResultText := RestClient.GetOrder(PostId);
                end;
            }
            action(GetOrderList)
            {
                ApplicationArea = All;
                Caption = 'Get order list';
                Image = List;

                trigger OnAction()
                begin
                    ResultText := RestClient.GetOrdersForUser(UserId);
                end;
            }
            action(TestMissingProperty)
            {
                ApplicationArea = All;
                Caption = 'Test missing property';
                Image = TestDatabase;

                trigger OnAction()
                var
                    MissingIdResponse: Text;
                begin
                    MissingIdResponse :=
                        '{"userId":1,"title":"Response without an identifier"}';

                    if RestClient.TryValidateResponse(MissingIdResponse) then
                        ResultText := 'Unexpected success.'
                    else
                        ResultText := GetLastErrorText();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ExternalOrderNo := 'SO-1001';
        Description := 'Sample fulfillment request';
        Quantity := 2;
        PostId := 1;
        UserId := 1;
    end;

    var
        RestClient: Codeunit "Fulfillment REST Client";
        ExternalOrderNo: Code[20];
        Description: Text[100];
        Quantity: Decimal;
        PostId: Integer;
        UserId: Integer;
        ResultText: Text[2048];
}