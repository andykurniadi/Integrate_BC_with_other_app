query 71211 "Customer Snapshot API"
{
    QueryType = API;
    APIPublisher = 'mandyk';
    APIGroup = 'integration';
    APIVersion = 'v1.0';
    EntityName = 'customerSnapshot';
    EntitySetName = 'customerSnapshots';
    Caption = 'Customer snapshots';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(Customer; Customer)
        {
            column(id; SystemId)
            {
                Caption = 'Id';
            }
            column(number; "No.")
            {
                Caption = 'Number';
            }
            column(displayName; Name)
            {
                Caption = 'Display name';
            }
            column(email; "E-Mail")
            {
                Caption = 'Email';
            }
            column(lastModifiedDateTime; SystemModifiedAt)
            {
                Caption = 'Last modified date time';
            }
        }
    }
}