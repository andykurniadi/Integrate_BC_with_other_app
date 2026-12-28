# Custom Integration API

## How to Test the Custom Integration API

1. Add the **API CAR BRAND MODEL** permission set to the Microsoft Entra app card in Business Central online.
2. Use the `secure_bc_API/generate_token.ps1` script to generate the token.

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
