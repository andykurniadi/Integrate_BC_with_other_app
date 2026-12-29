## Declare the OData bound action

- Add the `[ServiceEnabled]` attribute to the declared procedure.
- Use `WebServiceActionContext` to identify the new invoice and set `WebServiceActionResultCode::Created`.
- Add the page object to the Web Services page.

## Expected response of the `Copy` bound action

```http
HTTP/1.1 201 Created
Transfer-Encoding: chunked
Location: https://api.businesscentral.dynamics.com/v2.0/<tenantid>/DEV/ODataV4/SalesInvoiceCopy(513eef03-8b03-f211-b00f-7c1e52c3373a)?company='My%20Company%202'
```

`513eef03-8b03-f211-b00f-7c1e52c3373a` is the `NewInvoiceGuid`.

Use the `NewInvoiceGuid` above to retrieve the copied invoice.