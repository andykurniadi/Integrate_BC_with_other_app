using Microsoft.Sales.Customer;

page 71235 "Contact Proposal Dialog"
{
    PageType = PromptDialog;
    Extensible = false;
    Caption = 'Draft customer contact update';
    IsPreview = true;
    DataCaptionExpression = CustomerName;

    layout
    {
        area(Prompt)
        {
            field(UserInput; UserInput)
            {
                ApplicationArea = All;
                ShowCaption = false;
                MultiLine = true;
                InstructionalText =
                    'Describe the customer phone or email change.';
            }
        }

        area(Content)
        {
            field(CustomerName; CustomerName)
            {
                ApplicationArea = All;
                Caption = 'Customer';
                Editable = false;
            }

            field(ExistingPhoneNo; ExistingPhoneNo)
            {
                ApplicationArea = All;
                Caption = 'Current phone number';
                Editable = false;
            }

            field(ProposedPhoneNo; ProposedPhoneNo)
            {
                ApplicationArea = All;
                Caption = 'Proposed phone number';
            }

            field(ExistingEmail; ExistingEmail)
            {
                ApplicationArea = All;
                Caption = 'Current email';
                Editable = false;
            }

            field(ProposedEmail; ProposedEmail)
            {
                ApplicationArea = All;
                Caption = 'Proposed email';
            }
        }
    }

    actions
    {
        area(PromptGuide)
        {
            action(ContactNoteGuide)
            {
                ApplicationArea = All;
                Caption = 'Update contact details';

                trigger OnAction()
                begin
                    UserInput :=
                        'Update the phone number to [new phone number] ' +
                        'and the email to [new email address].';
                end;
            }
        }

        area(SystemActions)
        {
            systemaction(Generate)
            {
                Caption = 'Generate';

                trigger OnAction()
                begin
                    RunGeneration();
                end;
            }

            systemaction(Regenerate)
            {
                Caption = 'Regenerate';

                trigger OnAction()
                begin
                    RunGeneration();
                end;
            }

            systemaction(OK)
            {
                Caption = 'Keep it';
            }

            systemaction(Cancel)
            {
                Caption = 'Discard it';
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if CloseAction = CloseAction::OK then
            ApplyProposal();

        exit(true);
    end;

    procedure SetCustomer(Customer: Record Customer)
    begin
        HasValidProposal := false;
        Clear(ProposedPhoneNo);
        Clear(ProposedEmail);
        Clear(UserInput);

        CustomerSystemId := Customer.SystemId;
        CustomerName := Customer.Name;
        ExistingPhoneNo := Customer."Phone No.";
        ExistingEmail := Customer."E-Mail";
        SourceModifiedAt := Customer.SystemModifiedAt;
    end;

    local procedure RunGeneration()
    var
        Generator: Codeunit "Generate Contact Proposal";
        PromptData: JsonObject;
        Prompt: Text;
        NewPhoneNo: Text[30];
        NewEmail: Text[80];
    begin
        if UserInput = '' then
            Error('Enter a customer contact note.');

        if (StrPos(UserInput, '[new phone number]') > 0) or
           (StrPos(UserInput, '[new email address]') > 0)
        then
            Error(
                'Replace the prompt placeholders with the intended values.');

        PromptData.Add('currentPhone', ExistingPhoneNo);
        PromptData.Add('currentEmail', ExistingEmail);
        PromptData.Add('note', UserInput);
        PromptData.WriteTo(Prompt);

        Generator.SetInput(Prompt);

        if not Generator.Run() then
            Error(
                'Generation failed. Check capability availability, connection setup and input, then retry. Any previous valid proposal is unchanged.');

        Generator.GetResult(NewPhoneNo, NewEmail);
        ValidateProposalValues(NewPhoneNo, NewEmail);

        // Replace the visible proposal only after all checks succeed.
        ProposedPhoneNo := NewPhoneNo;
        ProposedEmail := NewEmail;
        HasValidProposal := true;
    end;

    local procedure ValidateProposalValues(
        PhoneNo: Text; Email: Text)
    begin
        // Clearing existing contact details is outside this exercise.
        if ((ExistingPhoneNo <> '') and (PhoneNo = '')) or
           ((ExistingEmail <> '') and (Email = ''))
        then
            Error(
                'A proposal cannot clear existing contact details in this exercise.');

        if (Email <> '') and (StrPos(Email, '@') = 0) then
            Error(
                'The proposed email address must contain an at sign (@).');

        if (PhoneNo = ExistingPhoneNo) and
           (Email = ExistingEmail)
        then
            Error('The proposal does not change the customer.');
    end;

    local procedure ApplyProposal()
    var
        Customer: Record Customer;
    begin
        if not HasValidProposal then
            Error(
                'Generate and review a valid proposal before choosing Keep it.');

        ValidateProposalValues(ProposedPhoneNo, ProposedEmail);

        // Lock only during acceptance, never during generation.
        Customer.LockTable();

        if not Customer.GetBySystemId(CustomerSystemId) then
            Error('The customer no longer exists.');

        if Customer.SystemModifiedAt <> SourceModifiedAt then
            Error(
                'The customer changed while the proposal was open. Close the dialog and try again.');

        Customer.Validate("Phone No.", ProposedPhoneNo);
        Customer.Validate("E-Mail", ProposedEmail);
        Customer.Modify(true);
    end;

    var
        CustomerSystemId: Guid;
        CustomerName: Text[100];
        ExistingPhoneNo: Text[30];
        ExistingEmail: Text[80];
        ProposedPhoneNo: Text[30];
        ProposedEmail: Text[80];
        UserInput: Text;
        SourceModifiedAt: DateTime;
        HasValidProposal: Boolean;
}