# Business Central outbound REST example

This example demonstrates how AL code in Business Central calls an external REST service using `HttpClient`, sends JSON, and reads JSON responses. It uses [JSONPlaceholder](https://jsonplaceholder.typicode.com/), a public test service, not a real fulfillment system.

The sample's "orders" are JSONPlaceholder posts. Creating one is simulated by the service: it does not persist the new post, and the returned ID cannot be assumed to identify a subsequently retrievable order. Do not send sensitive or real business data to this public endpoint.

## Components

| Component | Purpose |
| --- | --- |
| [Fulfillment REST Client](src/FulfillmentRestClient.Codeunit.al) | Sends requests, checks responses, and parses the expected JSON. |
| [REST Integration Test](src/RestIntegrationTest.Page.al) | Provides a Business Central page for running the sample operations. |
| [Note.txt](Note.txt) | Additional notes about AL HTTP and JSON types. |

These objects belong to the extension defined by the repository's [app.json](../../app.json), which specifies Business Central application version `29.0.0.0` and AL runtime `18.0`.

## Prerequisites

1. Publish the extension to a compatible Business Central test environment.
2. In Business Central, open **Extension Management**, select **Integrate BC with other app**, and enable **Allow HttpClient Requests** in its extension settings.
3. Ensure the user has permission to run the test page and codeunit, and that Business Central can reach `https://jsonplaceholder.typicode.com` over HTTPS.
4. Search for **REST Integration Test** in Business Central.

## Run the examples

The test page initializes its inputs when opened: external order number `SO-1001`, description `Sample fulfillment request`, quantity `2`, post ID `1`, and user ID `1`. The **Result** field displays the operation's output.

| Action | What it does |
| --- | --- |
| **Create order** | Sends a POST using the external order number, description, and quantity. |
| **Get order** | Retrieves the post identified by **Post ID**. Try `1`. |
| **Get order list** | Retrieves posts filtered by **User ID**. Try `1`; displays the count and first post's ID. |
| **Test missing property** | Tests a local JSON response with no `id` and displays the validation error. This action makes no HTTP request. |

### Create order

`CreateOrder` posts to `https://jsonplaceholder.typicode.com/posts` with `Content-Type: application/json`. For the default inputs, the request body has this structure:

```json
{
  "userId": 1,
  "title": "SO-1001",
  "body": "Sample fulfillment request",
  "quantity": 2
}
```

The `userId` in the POST is fixed at `1`; the page's **User ID** field is used only by **Get order list**. On success, the result includes the HTTP status, parsed response `id`, and response text.

### Read orders

`GetOrder` sends `GET /posts/{postId}` and displays the response and its parsed `id`. `GetOrdersForUser` sends `GET /posts?userId={userId}`, parses the response as an array, and displays its count and the first item's `id`. An empty array is treated as an error by this example.

## Response handling

The client distinguishes a transport failure from an HTTP error response. For an HTTP response, it reads the body and checks `IsSuccessStatusCode()` before parsing JSON. Error messages may include up to 250 characters of the response body.

For single-post responses, the client expects a JSON object with an `id` that can be converted to an integer. For collections, it expects a nonempty JSON array whose first item is an object with an integer-convertible `id`. The **Test missing property** action demonstrates handling a missing `id` using an AL try function.

## Authentication and security

The example endpoint is fixed in the codeunit and requires no authentication. The code does **not** obtain a token or add an authorization header. A real integration would need its own endpoint, authentication, permissions, and response contract; don't treat this sample as a production-ready fulfillment client.

The separate [secure BC API example](../secure_bc_API/Readme.md) contains a credential store, but this REST client does not call it. Avoid putting secrets in source code or sending sensitive information to a test service. Because results and errors can include response content, avoid displaying or logging sensitive responses.

## Troubleshooting

- **The platform could not complete the REST request:** Verify **Allow HttpClient Requests**, the endpoint, network access, TLS certificate, and timeout.
- **The service returned an HTTP error:** Check the status, reason, and response text in the error. For GET, verify the post ID.
- **Invalid JSON or missing/invalid ID:** Check the response against the expected object or array structure. An empty collection is an error in this sample.
- **The test page cannot be opened:** Confirm the extension is published and the user has permission to run the page and codeunit.

For AL HTTP client details, see Microsoft's [HttpClient documentation](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-data-type).
