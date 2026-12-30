codeunit 71251 "MiscOperations"
{
    procedure Ping(input: Integer): Integer
    begin
        exit(-input);
    end;

    procedure Delay(delayMilliseconds: Integer)
    begin
        Sleep(delayMilliseconds);
    end;

    procedure GetLengthOfStringWithConfirmation(inputJson: Text): Integer
    var
        InputObject: JsonObject;
        ConfirmToken: JsonToken;
        StringToken: JsonToken;
    begin
        InputObject.ReadFrom(inputJson);
        // Check if the 'confirm' field exists and is true
        if not InputObject.Get('confirm', ConfirmToken) then
            exit(-1);
        // Check if ConfirmToken is true
        if not ConfirmToken.AsValue().AsBoolean() then
            exit(-1);
        // Check if the 'str' field exists
        if not InputObject.Get('str', StringToken) then
            exit(-1);
        // Return the length of the 'str' field
        exit(StrLen(StringToken.AsValue().AsText()));
    end;
}