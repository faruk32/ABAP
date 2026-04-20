@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for OPD PACKAGE ITEM'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OPD_PACKAGE_IT
  as select from zopd_pack_it
  association to parent ZI_OPD_PACKAGE_HD as _header on  $projection.Material = _header.material
                                                     and $projection.location = _header.location
{
  key    material     as Material,
  key    location     as location,
  key    itmno        as Itmno,
  key    component    as Component,

         componentdes as Componentdes,
         unit_field   as UnitField,
         @Semantics.quantity.unitOfMeasure: 'UnitField'
         qty          as Qty,
         nature       as Nature,
         validfrom    as Validfrom,
         validto      as Validto,
         remarks      as Remarks,
         zlcllastchanged,
         zlastchanged,
         _header // Make association public
}
