using System.AI;
using Microsoft.Sales.Customer;

pageextension 71236 "Customer Card Contact AI" extends "Customer Card"
{
    actions
    {
        addlast(Prompting)
        {
            action(DraftContactUpdate)
            {
                ApplicationArea = All;
                Caption = 'Draft contact update';
                ToolTip = 'Propose customer phone and email changes with Copilot.';
                Image = Sparkle;
                Visible = CapabilityEnabled;

                trigger OnAction()
                var
                    ContactProposal: Page "Contact Proposal Dialog";
                    AzureOpenAI: Codeunit "Azure OpenAI";
                begin
                    if not AzureOpenAI.IsEnabled(
                        Enum::"Copilot Capability"::"Draft customer contact update",
                        true)
                    then
                        Error(
                            'This Copilot capability is unavailable or disabled. Contact your administrator.');

                    ContactProposal.SetCustomer(Rec);
                    ContactProposal.RunModal();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        AzureOpenAI: Codeunit "Azure OpenAI";
    begin
        CapabilityEnabled := AzureOpenAI.IsEnabled(
            Enum::"Copilot Capability"::"Draft customer contact update",
            true);
    end;

    var
        CapabilityEnabled: Boolean;
}