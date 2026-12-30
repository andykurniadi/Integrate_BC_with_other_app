# OData V4 unbound actions: miscellaneous operations

This example publishes a Business Central codeunit as an OData V4 web service. Its public procedures can be called without addressing a particular record.

## Project files

| File | Purpose |
| --- | --- |
| [OdataMiscOperation.codeunit.al](src/OdataMiscOperation.codeunit.al) | Defines codeunit `71251 MiscOperations` and its procedures. |
| [Unbound-integration-Odata.http.ori](Unbound-integration-Odata.http.ori) | REST Client request template. |
| [Unbound-integration-Odata.http](Unbound-integration-Odata.http) | Local REST Client requests; ignored by Git. |

## Prerequisites

- Publish the root extension to a compatible Business Central test environment. Its [app.json](../../app.json) specifies application version `29.0.0.0` and AL runtime `18.0`.
- Use an identity authorized to publish web services. The calling user or application needs permission to execute the codeunit.
- For Business Central online, configure OAuth authentication for the calling identity. See the [authentication setup](../secure_bc_API/Readme.md#set-up-authentication).
- Install the VS Code **REST Client** extension to run the request template.

## Publish the web service

1. In Business Central, open **Web Services** and choose **New**.
2. Set **Object Type** to **Codeunit**, **Object ID** to `71251`, and **Service Name** to `MyOperations`.
3. Select **Published**.

![Published MyOperations web service](img/UnBound_MyOperations.png)

The action URL uses the published service name, not the codeunit name. If you choose another name, update `serviceName` in the request file. For a codeunit, the OData V4 URL shown on the Web Services page may point to documentation rather than an action endpoint.

## Configure and send requests

Copy the `.http.ori` template to `Unbound-integration-Odata.http` if the local file does not already exist. Set the tenant, environment, URL-encoded company name, and published service name. The template uses `{{aadV2TenantId}}` and `{{$aadV2Token appOnly }}`; configure the REST Client Microsoft Entra application settings for those variables, or use an appropriate Business Central OAuth bearer token. Do not commit access tokens, client secrets, or credential settings.

For Business Central online, actions use this URL pattern:

```text
https://api.businesscentral.dynamics.com/v2.0/<tenant-id>/<environment>/ODataV4/<service-name>_<procedure-name>?company=<url-encoded-company-name>
```

Send each request as a POST with a JSON body. Parameter names are case-sensitive and must match the procedure. The template includes:

| Action | Input | Expected result |
| --- | --- | --- |
| `Ping` | `input: 42` | `200 OK`, with `-42` in `value`. |
| `Delay` | `delayMilliseconds: 100` | `204 No Content` after the delay. |
| `GetLengthOfStringWithConfirmation` | JSON text containing `str: "Hello world!"` and `confirm: true` | `200 OK`, with `12` in `value`. |
| `GetLengthOfStringWithConfirmation` | Confirmation is false or missing, or `str` is missing | `-1` in `value`. |

`inputJson` is a **string containing JSON**, not a nested JSON object. For example:

```json
{
  "inputJson": "{\"str\":\"Hello world!\",\"confirm\":true}"
}
```

When supplied, `confirm` must be a Boolean and `str` must be a string. Invalid JSON or incompatible values can cause a runtime error instead of returning `-1`.

Use small nonnegative values for `Delay`: `-1` can wait indefinitely and values below `-1` cause an error. For `Ping`, avoid the minimum Integer value (`-2147483648`), which cannot be negated within the Integer range.

## Troubleshooting

- **Action not found:** Confirm the codeunit is published, use POST, and join the exact service and procedure names with an underscore. Check the environment's OData `$metadata` for exposed actions.
- **Unauthorized or forbidden:** Check the token, application registration, consent, and calling identity's Business Central permissions.
- **Invalid parameters or JSON:** Check the parameter names and casing. For `inputJson`, validate both the outer request and the JSON text inside the string.

## Source

Microsoft Learn: [Creating and interacting with an OData V4 unbound action](https://learn.microsoft.com/en-gb/dynamics365/business-central/dev-itpro/developer/devenv-creating-and-interacting-with-odatav4-unbound-action?ns-enrollment-type=Collection&ns-enrollment-id=8q8fztg7nnr1q).
