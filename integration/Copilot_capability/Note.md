# Registering the Copilot Capability

Two registration options are available:

- **Install subtype codeunit**: Use this when uploading and installing the extension for the first time.
- **Upgrade subtype codeunit**: Use this when updating an existing extension by increasing its version.

# Azure AI Resources

## Resource Reference

Refer to the Microsoft documentation:

[Build and Integrate Copilot Capabilities into Dynamics 365 Business Central](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/ai-build-capability-in-al)

## Configuration from Azure Microsoft Foundry Project

- Obtain the API key token.
- Obtain the Azure OpenAI endpoint:

  `https://<project-resource>.openai.azure.com/openai/v1`

- When registering the endpoint in Business Central, remove `openai/v1`.
- GPT-4.1 mini is supported, as tested.
- GPT-5.1 mini is not supported for the `max_token` parameter.
  - The newer model uses `max_completion_tokens`.
  - Verify the supported parameters in the Model Playground.
- The Business Central codeunit method does not appear to have been updated to support recent models, including the GPT-5 model family.

## Token Count Method

`AzureOpenAI.ApproximateTokenCount` is no longer available and has been replaced by:

`AOAToken.GetGPT4TokenCount`

# Prompting

The `area` is used to define Copilot actions on a page control. These actions are not displayed in the action bar.

# Contact Proposal Dialog Page

In `ContactProposalDialog.Page.al`, visibility is controlled by the `PromptDialog` page type, not by explicit `Visible` properties:

- **Prompt mode:** The page opens in this mode by default and displays `area(Prompt)`, where the user enters a note.
- **Generate mode:** Selecting **Generate** runs `RunGeneration()`. The platform then displays a progress indicator.
- **Content mode:** After generation, the platform displays `area(Content)` with the current and proposed contact details. The user can return to prompt mode to change the input.

`IsPreview = true` displays a preview label. It does not control which area is shown.

For additional information, refer to Microsoft's **PromptDialog** documentation.
