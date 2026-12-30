permissionset 71244 "API Car Brand Model"
{
    Assignable = true;
    Caption = 'API Custom Car Brand Model';

    Permissions =
        tabledata "Car Brand" = RIMD,
        tabledata "Car Model" = RIMD,
        page "API Car Brand" = X,
        page "API Car Model" = X;
}
