# OData V4 bound action: copy a sales invoice

This example exposes an OData V4 bound action that copies an existing **unposted** sales invoice to a new unposted invoice in Business Central. It is based on Microsoft's [OData V4 bound action example](https://learn.microsoft.com/en-gb/dynamics365/business-central/dev-itpro/developer/devenv-creating-and-interacting-with-odatav4-bound-action?ns-enrollment-type=Collection&ns-enrollment-id=8q8fztg7nnr1q).

## Project files

| File | Purpose |
| --- | --- |
| [ODataSalesOrderCopy.Page.al](src/ODataSalesOrderCopy.Page.al) | Defines page `71250 SalesInvoiceCopy` and its `Copy` action. Despite the file name, the page handles sales invoices, not sales orders. |
| [bound-integration-OData.http.ori](bound-integration-OData.http.ori) | REST Client request template. |
| [bound-integration-OData.http](bound-integration-OData.http) | Local REST Client requests and settings. |
| [Note.md](Note.md) | Notes on the action and its expected response. |

## How it works

The card page reads the `Sales Header` table, filtered to invoices. It exposes the record's `SystemId` as `Id` and uses it as the OData key. Direct inserts, modifications, and deletions through the page are disabled.

The `[ServiceEnabled]` `Copy` procedure is bound to the selected invoice. It checks the source invoice and customer, creates a new invoice, and uses the standard `Copy Document Mgt.` codeunit to copy the document. The action context identifies the new invoice by `SystemId` and sets the result to `Created`.

The action creates real business data and suppresses standard dialogs. Review the copied invoice and its lines afterward: a successful response does not guarantee every line was copied.

## Prerequisites

- Publish the root extension to a compatible test environment. Its [app.json](../../app.json) specifies Business Central application version `29.0.0.0` and AL runtime `18.0`.
- Use a sandbox or test company with Sales & Receivables Setup, appropriate number series, and an unposted sales invoice with a customer.
- Use an identity authorized to publish web services. The calling user or application also needs permissions for the page, sales documents, setup, number series, and copy-document operation. Publishing the service does not grant these permissions.
- For Business Central online, configure OAuth authentication for the calling identity. See the [secure API authentication setup](../secure_bc_API/Readme.md#set-up-authentication).
- Install the **REST Client** extension for VS Code to use the included request files.

## Publish the web service

1. In Business Central, open **Web Services** and choose **New**.
2. Set **Object Type** to **Page**, **Object ID** to `71250`, and **Service Name** to `SalesInvoiceCopy`.
3. Select **Published** and note the **OData V4 URL**.

![Published SalesInvoiceCopy web service](img/webservice_invoiceCopy.png)

If you use another service name, update the REST Client `serviceName` variable accordingly. Publish the custom page, not the standard Sales Invoice page.

## Test the action

Configure the request file with your tenant, environment, URL-encoded company name, and published service name. The template uses the REST Client `{{$aadV2Token appOnly }}` token variable, which requires the extension's Microsoft Entra application authentication settings. Alternatively, supply a Business Central access token as a bearer token. Never commit tokens, client secrets, or populated credential settings.

For Business Central online, the OData base URL is:

```text
https://api.businesscentral.dynamics.com/v2.0/<tenant-id>/<environment-name>/ODataV4
```

1. Send a list-invoices request and find the source invoice. Set `salesInvoiceId` to its `Id` GUID, not its invoice number.
2. Send the **Copy an unposted sales invoice** POST request. The action takes no parameters; the platform supplies `ActionContext`.
3. On success, expect `201 Created` and a `Location` header identifying the new invoice. Retrieve that URL to inspect the copy.

For example:

```http
GET <base-url>/Company('<url-encoded-company-name>')/SalesInvoiceCopy
Authorization: Bearer <access-token>

###

POST <base-url>/Company('<url-encoded-company-name>')/SalesInvoiceCopy(<source-invoice-id>)/NAV.Copy
Authorization: Bearer <access-token>
Content-Length: 0
```

Escape company names as OData strings and URL-encode them. Use the actual GUID without quotation marks. To retrieve the copy, use the new GUID from the `Location` header, not the source invoice's GUID. In the local request file, ensure the final GET uses `copiedSalesInvoiceId`; the template already does so.

## Troubleshooting

- **Action or service not found:** Confirm page `71250` is published with the expected service name and call `NAV.Copy` with POST.
- **Incorrect key:** Use the source invoice's `Id` (`SystemId`), not its document number. Inspect the OData `$metadata` if necessary.
- **Unauthorized or forbidden:** Check the Business Central access token, application registration, consent, and the calling identity's permissions.
- **Copy fails:** Check the source invoice, customer, company setup, and number series.
