using Microsoft.Sales.Customer;

permissionset 71237 "Contact AI"
{
    Assignable = true;
    Caption = 'Contact AI';

    Permissions =
        tabledata Customer = RM,
        page "Contact AI Setup" = X,
        page "Contact Proposal Dialog" = X,
        codeunit "Contact AI Setup" = X,
        codeunit "Generate Contact Proposal" = X;
}