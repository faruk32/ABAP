@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZPBILL_INDENT_I'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZPBILL_INDENT_I
  as projection on ZHIMS_I_ZPBILL_INDENT_I
{
    key Patientid,
    key Provbill,
    key Itemno,
    Molecule,
    Material,
    Batch,
    Expdate,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Rate,
    UnitField,
    @Semantics.quantity.unitOfMeasure: 'UnitField'
    Zqty,
    Discount,
    @Semantics.amount.currencyCode: 'CukyField'
    Netamt,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
_parent : redirected to parent ZHIMS_C_ZPBILL_INDENT
}
