@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of OPD REFUND ITEJM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_REFUND_ITEM as select from zopd_refund_item
association to parent ZHIMS_I_OPD_REFUND as _parent on $projection.Zbillno = _parent.Zbillno
                                                    and $projection.Zrefundno = _parent.Zrefundno
{ 
    key zbillno as Zbillno,
    key zrefundno as Zrefundno,
    key itemno as Itemno,
    itmdesc as Itmdesc,
    unit_field as UnitField,
    @Semantics.quantity.unitOfMeasure: 'UnitField'
    quntity as Quntity,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    itmamount as Itmamount,
    _parent
}
