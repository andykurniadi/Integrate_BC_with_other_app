# Business Central secure API integration

This example exposes customer data and operations from a Business Central extension and demonstrates Microsoft Entra OAuth authentication for an external client. It also includes a separate credential store for potential outbound integrations.

## Components

| Component | Purpose |
| --- | --- |
| [Integration Customer API](src/IntegrationCustomerAPI.Page.al) | Writable customer API page and `SetIntegrationEmail` bound action. |
| [Customer Snapshot API](src/CustomerSnapshotAPI.Query.al) | Read-only customer API query. |
| [Integration Operations](src/IntegrationOperations.Codeunit.al) | Codeunit with a customer display-name lookup, available as an unbound action when published as a web service. |
| [Integration Secret Setup](src/IntegrationSecretSetup.Page.al) and [Integration Secret Store](src/IntegrationSecretStore.Codeunit.al) | Store, check, and delete an outbound credential in company-scoped isolated storage. |
| [API Integration permission set](src/APIIntegration.PermissionSet.al) | Grants the objects execute access and Customer table data read, insert, modify, and delete access. |
| [generate_token.ps1](generate_token.ps1) | Requests an OAuth access token using client credentials. |
| `integration-api.http` | Local REST Client examples for the APIs and actions. |

The extension's root [app.json](../../app.json) specifies Business Central application version `29.0.0.0` and AL runtime `18.0`. Publish the extension to a compatible **test environment** before using the APIs. The `API Integration` permission set is broad enough to modify and delete customer data; review and reduce permissions as appropriate for production.

## Set up authentication

The examples use service-to-service authentication: Microsoft Entra authorizes the application, and Business Central permission sets control its access to objects and data.

1. In Microsoft Entra ID, register an application in the Business Central tenant. Copy its **Application (client) ID**.
2. Under **Certificates & secrets**, create a client secret and copy its **Value**. The secret ID is not the secret value.
3. Under **API permissions**, add **Dynamics 365 Business Central** > **Application permissions** > **API.ReadWrite.All**, and have an administrator grant consent.
4. In the Business Central environment, open **Microsoft Entra applications** and create a record with the same client ID and a description. Initialize the application user using the link on the card, assign the **API Integration** permission set, and set the state to **Enabled**.
5. Grant consent from the Business Central card only if it has not already been granted in Entra. If using the BC consent action for Business Central online, register `https://businesscentral.dynamics.com/OAuthLanding.htm` as a **Web** redirect URI for the app.

![Microsoft Entra application card with identifiers masked](img/redacted-entra-application.png)

See Microsoft's [service-to-service authentication guide](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication) for the full setup and consent requirements.

## Request an access token

Configure the tenant and client IDs using one of these options:

- **Workspace settings:** Add the following to the repository root's `.vscode/settings.json`, merging it with any existing settings and `$shared` variables:

  ```json
  {
    "rest-client.environmentVariables": {
      "$shared": {
        "aadV2TenantId": "<tenant-id>",
        "aadV2ClientId": "<client-id>"
      }
    }
  }
  ```

  Replace the placeholders with the IDs from your app registration. The script reads this file as JSON, so it must not contain comments or trailing commas. The repository ignores `.vscode/`, but settings are stored locally in plain text.
- **Hardcoded IDs:** Alternatively, edit `generate_token.ps1` to replace the settings-reading block and the `$tenantId` and `$clientId` assignments with literal assignments. The commented examples at the top alone do not enable this option. Do not commit environment-specific values; hardcoding is not recommended for production.

Neither option stores the client secret. On Windows, from the repository root, run:

```powershell
.\integration\secure_bc_API\generate_token.ps1
```

Copy the client secret **Value** to the clipboard, then press Enter at the prompt. The script reads the secret from the clipboard and replaces it with the access token on success. Use the returned token as `Authorization: Bearer <access-token>`. Microsoft Entra determines the token lifetime; request a new token when it expires.

Treat both secrets and tokens as passwords. Do not commit them, share them, or leave them in screenshots or logs. The clipboard and local HTTP file can expose credentials to other processes or users; clear the clipboard and remove the token from the local file after testing. If a secret is exposed, revoke it and create a new one.

## API endpoints

The custom API route uses publisher `mandyk`, group `integration`, and version `v1.0`:

```text
https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environmentName}/api/mandyk/integration/v1.0
```

Replace the placeholders with your tenant, environment, and company identifiers. The customer `id` is the record's **SystemId**, not its customer number.

| Request | Purpose |
| --- | --- |
| `GET /companies({companyId})/integrationCustomers` | Read customers from the writable API page. |
| `GET /companies({companyId})/customerSnapshots` | Read customers through the read-only API query. |
| `POST /companies({companyId})/integrationCustomers({customerId})/Microsoft.NAV.SetIntegrationEmail` | Update a customer's email using a bound action. |

Both customer endpoints expose `id`, `number`, `displayName`, `email`, and `lastModifiedDateTime`. The snapshot query declares `DataAccessIntent = ReadOnly`; the sample request also supplies `Data-Access-Intent: ReadOnly`. The bound action requires a nonempty `email`, validates it through the Customer table, and modifies the record. It changes real data: use a test customer in a sandbox.

### Unbound lookup action

To use the included `IntegrationOperations_GetCustomerDisplayName` example, open **Web Services** in Business Central and publish object type **Codeunit**, object ID **71212**, with service name `IntegrationOperations`. The caller needs permission to execute the codeunit and read Customer data.

```http
POST https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environmentName}/ODataV4/IntegrationOperations_GetCustomerDisplayName?company={companyId}
Authorization: Bearer <access-token>
Content-Type: application/json

{
  "customerNumber": "10000"
}
```

Replace the customer number with an existing number. The procedure returns the customer's name and reports an error for an empty or nonexistent number. The `company` parameter can be a company ID or URL-encoded company name. See Microsoft's [unbound action documentation](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-and-interacting-with-odatav4-unbound-action).

## Test with REST Client

1. Install the **REST Client** extension by Huachao Mao for VS Code.
2. Open `integration-api.http` and set `tenantId`, `environmentName`, `companyId`, `customerId`, and `token` for your test environment. The token must be a Business Central access token, not a client secret or Microsoft Graph token.
3. Use **Send Request** above an example. Start with the two GET requests; use the returned customer `id` for the bound action.
4. The valid bound-action example changes the email address. The empty-email example is intended to return an error. Publish the codeunit as described above before testing the unbound action.

The local HTTP file is ignored by this repository's `.gitignore`; keep it local and never commit a copy containing a token.

## Outbound credential setup

The **Integration Secret Setup** page offers a masked input and actions to store or delete a credential for the current company. Its status indicates whether a value is stored. The input is limited to 250 characters.

![Integration Secret Setup page](img/Integration%20Secret%20Setup.png)

The secret store has a helper that reads the stored value and adds it to an HTTP `Authorization: Bearer` header. **No code in this example currently calls that helper for an outbound request.** This setup is separate from authentication of incoming API requests; storing a client secret here does not generate or refresh an OAuth token.

## Troubleshooting

- **Invalid client secret (`AADSTS7000215`):** Use the secret **Value**, not its ID; check that it belongs to the configured client and has not expired.
- **No reply address (`AADSTS500113`):** If using the BC **Grant Consent** action, configure the web redirect URI above. Portal-based admin consent is an alternative.
- **401 Unauthorized:** Request a fresh token for the Business Central scope and confirm the bearer header and tenant.
- **403 Forbidden:** Check Entra admin consent, the enabled BC application, its company access, and required permission sets.
- **404 Not Found:** Check the environment, publisher, group, version, company and customer IDs. For the unbound action, verify the web service is published with the expected service name.

Further notes are in [Note.md](Note.md). See also Microsoft's [OAuth overview](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/authenticate-web-services-using-oauth) and [API endpoint structure](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/api-endpoint-structure).
