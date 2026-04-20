@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of OPD REFUND ITEJM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_OPD_REFUND_ITEM as projection on ZHIMS_I_OPD_REFUND_ITEM
{
    key Zbillno,
    key Zrefundno,
    key Itemno,
    Itmdesc,
    UnitField,
    @Semantics.quantity.unitOfMeasure: 'UnitField'
    Quntity,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Itmamount,
    /* Associations */
    _parent : redirected to parent ZHIMS_C_OPD_REFUND
}
