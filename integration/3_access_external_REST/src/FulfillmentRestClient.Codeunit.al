codeunit 71200 "Fulfillment REST Client"
{
    procedure CreateOrder(
        ExternalOrderNo: Code[20]; Description: Text[100]; Quantity: Decimal) ResultText: Text
    var
        Client: HttpClient;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        RequestBody: JsonObject; 
        RequestText: Text;
        ResponseText: Text;
        ExternalId: Integer;

    begin
        RequestBody.Add('userId', 1);
        RequestBody.Add('title', ExternalOrderNo);
        RequestBody.Add('body', Description);
        RequestBody.Add('quantity', Quantity);
        RequestBody.WriteTo(RequestText);

        Content.WriteFrom(RequestText);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        if not Client.Post(PostsEndpointLbl, Content, Response) then
            Error(TransportErr);

        Response.Content().ReadAs(ResponseText);
        EnsureSuccessfulResponse(Response, ResponseText);

        ExternalId := ReadRequiredId(ResponseText);
        ResultText := StrSubstNo(
            'POST succeeded. Status: %1. External ID: %2. Response: %3',
            Response.HttpStatusCode(), ExternalId, ResponseText);
    end;

    procedure GetOrder(PostId: Integer) ResultText: Text
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        ResponseText: Text;
        Endpoint: Text;
        ExternalId: Integer;
    begin
        Endpoint := StrSubstNo('%1/%2', PostsEndpointLbl, PostId);

        if not Client.Get(Endpoint, Response) then
            Error(TransportErr);

        Response.Content().ReadAs(ResponseText);
        EnsureSuccessfulResponse(Response, ResponseText);

        ExternalId := ReadRequiredId(ResponseText);
        ResultText := StrSubstNo(
            'GET succeeded. Status: %1. External ID: %2. Response: %3',
            Response.HttpStatusCode(), ExternalId, ResponseText);
    end;

    procedure GetOrdersForUser(UserId: Integer) ResultText: Text
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        ResponseText: Text;
        Endpoint: Text;
        FirstExternalId: Integer;
        OrderCount: Integer;
    begin
        Endpoint := StrSubstNo('%1?userId=%2', PostsEndpointLbl, UserId);

        if not Client.Get(Endpoint, Response) then
            Error(TransportErr);

        Response.Content().ReadAs(ResponseText);
        EnsureSuccessfulResponse(Response, ResponseText);

        ReadOrderArray(ResponseText, OrderCount, FirstExternalId);
        ResultText := StrSubstNo(
            'GET collection succeeded. Status: %1. Count: %2. First external ID: %3.',
            Response.HttpStatusCode(), OrderCount, FirstExternalId);
    end;

    [TryFunction]
    procedure TryValidateResponse(ResponseText: Text)
    var
        ExternalId: Integer;
    begin
        ExternalId := ReadRequiredId(ResponseText);
    end;

    local procedure EnsureSuccessfulResponse(
        Response: HttpResponseMessage; ResponseText: Text)
    begin
        if Response.IsSuccessStatusCode() then
            exit;

        Error(
            ServiceErr,
            Response.HttpStatusCode(),
            Response.ReasonPhrase(),
            CopyStr(ResponseText, 1, 250));
    end;

    local procedure ReadRequiredId(ResponseText: Text) ExternalId: Integer
    var
        ResponseObject: JsonObject;
        IdToken: JsonToken;
    begin
        if not ResponseObject.ReadFrom(ResponseText) then
            Error(InvalidJsonErr, CopyStr(ResponseText, 1, 250));

        if not ResponseObject.Get('id', IdToken) then
            Error(MissingIdErr, CopyStr(ResponseText, 1, 250));

        if not IdToken.IsValue() then
            Error(InvalidIdErr, CopyStr(ResponseText, 1, 250));

        ExternalId := IdToken.AsValue().AsInteger();
    end;

    local procedure ReadOrderArray(
        ResponseText: Text; var OrderCount: Integer; var FirstExternalId: Integer)
    var
        Orders: JsonArray;
        FirstOrderToken: JsonToken;
        FirstOrder: JsonObject;
        IdToken: JsonToken;
    begin
        if not Orders.ReadFrom(ResponseText) then
            Error(InvalidArrayErr, CopyStr(ResponseText, 1, 250));

        OrderCount := Orders.Count();
        if OrderCount = 0 then
            Error(EmptyArrayErr);

        Orders.Get(0, FirstOrderToken);
        if not FirstOrderToken.IsObject() then
            Error(InvalidArrayItemErr);

        FirstOrder := FirstOrderToken.AsObject();
        if not FirstOrder.Get('id', IdToken) or not IdToken.IsValue() then
            Error(MissingArrayIdErr, CopyStr(ResponseText, 1, 250));

        FirstExternalId := IdToken.AsValue().AsInteger();
    end;

    var
        PostsEndpointLbl: Label 'https://jsonplaceholder.typicode.com/posts', Locked = true;
        TransportErr: Label 'The Business Central platform could not complete the REST request. Check the endpoint, network, certificate, timeout, and Allow HttpClient Requests setting.';
        ServiceErr: Label 'The service returned status %1 (%2). Response: %3';
        InvalidJsonErr: Label 'The service response is not valid JSON. Response: %1';
        MissingIdErr: Label 'The service response does not contain the required id property. Response: %1';
        InvalidIdErr: Label 'The id property is not a JSON value. Response: %1';
        InvalidArrayErr: Label 'The service response is not a valid JSON array. Response: %1';
        EmptyArrayErr: Label 'The service returned an empty order array.';
        InvalidArrayItemErr: Label 'The first order array item is not a JSON object.';
        MissingArrayIdErr: Label 'The first order array item does not contain a valid id. Response: %1';
}