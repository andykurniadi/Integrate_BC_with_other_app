using System.AI;

codeunit 71231 "Contact AI Install"
{
    Subtype = Install;
    Access = Internal;
    InherentEntitlements = X;
    InherentPermissions = X;

    trigger OnInstallAppPerDatabase()
    var
        CopilotCapability: Codeunit "Copilot Capability";
        LearnMoreUrlLbl: Label 'https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/ai-build-capability-in-al', Locked = true;
    begin
        if not CopilotCapability.IsCapabilityRegistered(
            Enum::"Copilot Capability"::"Draft customer contact update")
        then
            CopilotCapability.RegisterCapability(
                Enum::"Copilot Capability"::"Draft customer contact update",
                Enum::"Copilot Availability"::Preview,
                Enum::"Copilot Billing Type"::"Custom Billed",
                LearnMoreUrlLbl);
    end;
}