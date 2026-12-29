# Custom Integration API

## How to Test the Custom Integration API

1. Add the **API CAR BRAND MODEL** permission set to the Microsoft Entra app card in Business Central online.
2. Use the `secure_bc_API/generate_token.ps1` script to generate the token for the manual API requests.
3. Send the API requests that use `{{token}}` in `custom-integration-api.http`.

Only the **Get API metadata** request uses the Microsoft Entra app credentials in the `$shared` REST Client environment variables in `.vscode/settings.json`. The REST Client `{{$aadV2Token appOnly}}` variable obtains or refreshes the app-only access token when this request is sent:

```json
{
  "rest-client.environmentVariables": {
    "$shared": {
      "aadV2ClientSecret": "<client-secret>",
      "aadV2AppUri": "https://api.businesscentral.dynamics.com",
      "aadV2ClientId": "<application-client-id>",
      "aadV2TenantId": "<directory-tenant-id>"
    }
  }
}
```

```http
### Get API metadata
GET {{baseUrl}}/{{tenantId}}/{{environmentName}}/api/mandyk/demo/v1.0/$metadata
Authorization: Bearer {{$aadV2Token appOnly}}
```

This makes one request perform both token acquisition and API testing. The `aadV2TenantId`, `aadV2ClientId`, `aadV2ClientSecret`, and `aadV2AppUri` shared settings must match the Microsoft Entra app configured for Business Central. Keep the client secret out of source control and replace it with a secure local value if the settings file is shared.

## API Metadata (EDMX)

The custom API publishes an OData v4 metadata document at:

```text
https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environmentName}/api/mandyk/demo/v1.0/$metadata
```

Replace `{tenantId}` and `{environmentName}`, then send the request with a valid Business Central access token. The URL is also included in [`custom_API_Edmx.http`](custom_API_Edmx.http).

The saved [`custom_API_Edmx.http`](custom_API_Edmx.http) content is an EDMX model that describes the published API contract. It includes entity types and keys, properties and data types, the `fuelType` enum, navigation relationships, entity sets, and OData capability annotations.

- `carModel` and `carBrand` are the custom API entities. Their `id` properties are the primary keys.
- `carModel.brandId` references `carBrand.id`, and the `carModels`/`carBrand` navigation properties describe the parent-child relationship.
- `fuelType` defines `Petrol`, `Diesel`, and `Electric`; client code should send and compare these enum names as strings.
- The entity container maps the types to API sets such as `carModels` and `carBrands`.
- Capability annotations indicate whether operations such as insert, update, delete, filter, and sort are supported.

Client developers can use this metadata to generate typed SDK models, validate property names and types, discover entity sets and navigation paths, and construct `$filter`, `$expand`, and `$select` requests. Metadata should be read from the target tenant and environment because published entities and capabilities can change with extensions or API versions.

## Using Enum Field Types in API Pages

Enums have their own types, and all available enum members are generated in the metadata:

```xml
<Property Name="fuelType" Type="Microsoft.NAV.fuelType"/>
```

## `ODataKeyFields` Property

It is recommended to set the `ODataKeyFields` property to `SystemId`. A `SystemId` field is a GUID data type field that specifies a unique, immutable (read-only) identifier for records in the table.

Only when integrating with a system that has different requirements should you specify a list of fields of different types in the `ODataKeyFields` property. For example:

```al
ODataKeyFields = Name, "Brand Id";
```

## `Multiplicity` Property

Page parts are defined as a 1-N relationship by default.

This generates the following `ReferentialConstraints` property in the metadata:

```xml
<NavigationProperty Name="carModels" Type="Collection(Microsoft.NAV.carModel)" Partner="carBrand" ContainsTarget="true">
    <ReferentialConstraint Property="id" ReferencedProperty="brandId"/>
</NavigationProperty>
```

You can, however, define the relationship as 1-0 or 1-1. To do so, add `Multiplicity = ZeroOrOne;`.

Example:

```al
part(carModels; "API Car Model")
{
    Multiplicity = ZeroOrOne;
    EntityName = 'carModel';
    SubPageLink = "Brand Id" = Field(SystemId);
}
```

This changes the `NavigationProperty` in the metadata to an object:

```xml
<NavigationProperty Name="carModel" Type="Microsoft.NAV.carModel" ContainsTarget="true">
    <ReferentialConstraint Property="id" ReferencedProperty="brandId"/>
</NavigationProperty>
```

## Replacing the `ODataEDMType` Property

The `ODataEDMType` property was used to create nested JSON objects in the API response. Fields using this property were also called complex types.

In API v2.0, all complex types are replaced with first-level properties or navigation properties.
