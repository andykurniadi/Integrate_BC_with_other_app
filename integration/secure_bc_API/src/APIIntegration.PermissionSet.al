permissionset 71215 "API Integration"
{
    Assignable = true;
    Caption = 'API integration';

    Permissions =
        tabledata Customer = RIMD,
        page "Integration Customer API" = X,
        query "Customer Snapshot API" = X,
        codeunit "Integration Operations" = X,
        codeunit "Integration Secret Store" = X,
        page "Integration Secret Setup" = X;
}