## Create Token for BC API

https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication

### Quick Summary

- Entra ID: Register application.
- Entra ID: Generate client secret.
- Entra ID: Assign API permissions and grant consent.
- Business Central: Register and enable application, then assign permission sets.
- OAuth: Request access token using client credentials.
- API: Call Business Central API using the access token.

### Key point: Two permission layers are required:

- Microsoft Entra ID: Authorizes the application to access Business Central APIs.
- Business Central: Controls what data and operations the application can access.
  - Open page Microsoft Entra Application.
    Register new Client ID:
  - "Click here to create the app.." link to initialized the app user
    (user id,name, telementry id will auto generate)
  - Add Permission set "API Integration"

## BC API End Point Structure

https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/api-endpoint-structure

### Important Points to Remember

- Base URL: Always starts with https://api.businesscentral.dynamics.com/v2.0.
- Environment: Identifies the Business Central environment, such as Production, Sandbox, or DEV.
- Tenant ID: Optional in the URL.
- Standard API: Uses /api/v2.0.
- Custom API: Uses /api/{publisher}/{group}/{version}.
- Company ID: Required for most company-specific resources.
- Endpoint: Identifies the resource, such as customers or items.

### How to Specify a Company

Most Business Central API operations require a company.
There are two ways to specify it.

#### Option 1: Company in URL path

```http
GET .../api/v2.0/companies({companyId})/customers
```

#### Option 2: Company as query parameter

```http
GET .../api/v2.0/customers?company={companyId}
```

Both methods identify the company whose data you want to access.

### Key takeaway

Remember these three patterns:

#### Standard API

```text
/{environment}/api/v2.0/{endpoint}
```

#### Automation API

```text
/{environment}/api/microsoft/automation/v2.0/{endpoint}
```

#### Custom API

```text
/{environment}/api/{publisher}/{group}/{version}/{endpoint}
```

All three use the same Business Central base URL.

## Run Test REST Client http

Require Rest Client Extension by Huachao Mao

## Integration Secret Setup

The stored credential would be relevant if AL code made an authenticated outbound request and called the header method.
The secret store also has a method to add it as a bearer token to an HTTP header.
