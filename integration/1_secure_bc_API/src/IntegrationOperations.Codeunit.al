codeunit 71212 "Integration Operations"
{
    procedure GetCustomerDisplayName(customerNumber: Code[20]): Text[100]
    var
        Customer: Record Customer;
    begin
        if customerNumber = '' then
            Error('Customer number must contain a value.');

        if not Customer.Get(customerNumber) then
            Error('Customer %1 does not exist.', customerNumber);

        exit(Customer.Name);
    end;
}