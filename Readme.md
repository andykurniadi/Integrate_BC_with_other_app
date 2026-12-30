# Business Central integration examples

This repository contains an AL extension with examples of integrating Microsoft Dynamics 365 Business Central with external applications and services.

## Examples

| Example | Overview |
| --- | --- |
| [Secure Business Central API](integration/1_secure_bc_API/Readme.md) | Customer APIs, operations, OAuth authentication, and credential storage. |
| [Custom API](integration/2_secure_custom_API/Readme.md) | Car brand and model APIs with a parent-child relationship. |
| [External REST service](integration/3_access_external_REST/Readme.md) | Outbound HTTP and JSON requests from AL. |
| [Copilot capability](integration/4_Copilot_capability/Readme.md) | AI-assisted customer contact updates with user review. |
| [OData bound action](integration/5_Odata_bound/Readme.md) | Copy an unposted sales invoice through a record-bound action. |
| [OData unbound actions](integration/6_Odata_unbound/Readme.md) | Invoke codeunit procedures without a specific record. |

## Getting started

The extension's [app.json](app.json) specifies Business Central application version `29.0.0.0` and AL runtime `18.0`. Open the repository in VS Code with the AL Language extension and publish to a compatible test environment. Follow each example's README for its prerequisites, configuration, and testing instructions.

Use test data and review permissions before running the examples. Never commit tokens, client secrets, API keys, or other credentials.
