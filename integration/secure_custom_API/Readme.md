# Secure Custom API

Source project: [Develop custom APIs in Dynamics 365 Business Central](https://learn.microsoft.com/en-gb/dynamics365/business-central/dev-itpro/developer/devenv-develop-custom-api?ns-enrollment-type=Collection&ns-enrollment-id=8q8fztg7nnr1q)

This Business Central AL sample exposes car brands and car models through custom API v1.0 endpoints. It demonstrates API pages, stable `SystemId` keys, an enum field, and a parent-child relationship that supports both standalone requests and creating models as part of a brand request.

## API Overview

The API publisher is `mandyk`, the API group is `demo`, and the version is `v1.0`. Requests use this base URL:

```text
https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environmentName}/api/mandyk/demo/v1.0/companies({companyId})
```

| Entity set | Endpoint | Description |
| --- | --- | --- |
| Car brands | `/carBrands` | Read and create car brands. |
| Car models | `/carModels` | Read and create car models. |
| Models for a brand | `/carBrands({brandId})/carModels` | Access a brand's related models through the navigation property. |

The API pages expose brand fields `id`, `name`, `description`, and `country`; model fields are `id`, `name`, `description`, `brandId`, `power`, and `fuelType`. Both API pages use the record `SystemId` as the OData key. Fuel type is an enum with `Petrol`, `Diesel`, and `Electric` values.

Car models reference their brand through `Brand Id`, which relates to the brand record's `SystemId`. The car brand API page exposes car models as a page part, so a request can create a brand with nested models.

## Project Contents

| Path | Purpose |
| --- | --- |
| `src/CarBrand.Table.al` | Defines the car brand table and fields. |
| `src/CarModel.Table.al` | Defines the car model table, brand relation, and `Fuel Type` enum. |
| `src/APICarBrand.Page.al` | Defines the car brand API page and related-model navigation property. |
| `src/APICarModel.Page.al` | Defines the car model API page. |
| `src/APICustomCarBrandModel.PermissionSet.al` | Grants API page execution and read, insert, modify, and delete access to both tables. |
| `custom-integration-api.http` | Contains HTTP examples for listing and creating brands and models, including nested model creation. |
| `custom-integration-api.http.ori` | Contains an original request example file with placeholder values. |
| `Note.md` | Documents API page concepts used by this sample, including enum metadata, `ODataKeyFields`, and navigation-property multiplicity. |

## Setup and Testing

1. Publish the extension containing these AL objects to the target Business Central environment.
2. Configure the Microsoft Entra application for Business Central access.
3. Assign the **API CAR BRAND MODEL** permission set to the application in Business Central.
4. Obtain an access token for the target tenant and environment. The sibling `secure_bc_API/generate_token.ps1` script is referenced in the project notes.
5. Set the tenant, environment, company, and token variables in `custom-integration-api.http`, then send the requests using an HTTP client that supports `.http` files.

The request file includes examples for retrieving brands and models, creating each entity, creating a car model with or without a brand ID, creating a brand with two nested models, and retrieving models through a brand's navigation property.

## Security

Treat access tokens as secrets. Use a short-lived token obtained for testing, do not commit a populated token to source control, and replace any token value in a request file with a local, untracked value or a secure environment variable.
