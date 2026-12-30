# AL HTTP and JSON Types

JSON, XML, and HTTP types are located under the System Application.

## HTTP Types

| AL Type | Responsibility |
| --- | --- |
| `HttpClient` | Sends a request and receives an `HttpResponseMessage`. |
| `HttpRequestMessage` | Holds a request-specific method, URI, headers, and content. |
| `HttpContent` | Holds the request or response body and its content headers. |
| `HttpHeaders` | Holds request, content, or response headers. |
| `HttpResponseMessage` | Holds the response status, reason phrase, headers, and content. |

## Transforming JSON Payloads in AL

| JSON Structure | AL Type | Example |
| --- | --- | --- |
| Object | `JsonObject` | `{ "orderNo": "SO-1001" }` |
| Array | `JsonArray` | `[1, 2, 3]` |
| Any JSON node | `JsonToken` | An object, array, value, or null node. |
| Scalar value | `JsonValue` | Text, number, Boolean, date, or null. |

## POST, PATCH, and PUT Pattern

Use an `HttpContent` object to prepare the request.

- Use `JsonObject` to construct the payload for posting data.
- Use `WriteTo` to generate text and `Content.WriteFrom(JsonText)`.
- Use `Content.GetHeader()` to access the request headers and set the content type.
- A security bearer token may be added to the header, but it is not required in this lab.
- `HttpClient` calls `Post` with the endpoint, request content, and response parameters.
- Always check `Response.IsSuccessStatusCode()` before processing the response content.
- This is a synchronous process, so it waits for the response.

## GET and DELETE Pattern

- Use the endpoint to represent the base URL with path key parameters.
- Check for a transport failure using the `Get` method.
- Use `Get` and `Delete` respectively.
- Always check `Response.IsSuccessStatusCode()` before processing the response content.
