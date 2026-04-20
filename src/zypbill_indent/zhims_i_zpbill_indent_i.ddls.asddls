@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZPBILL_INDENT_I'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZPBILL_INDENT_I as select from zpbill_indent_i
association to parent ZHIMS_I_ZPBILL_INDENT as _parent on $projection.Patientid = _parent.Patientid
                                                        and $projection.Provbill = _parent.Provbill
{
    key patientid as Patientid,
    key provbill as Provbill,
    key itemno as Itemno,
    molecule as Molecule,
    material as Material,
    batch as Batch,
    expdate as Expdate,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    rate as Rate,
    unit_field as UnitField,
    @Semantics.quantity.unitOfMeasure: 'UnitField'
    zqty as Zqty,
    discount as Discount,
    @Semantics.amount.currencyCode: 'CukyField'
    netamt as Netamt,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _parent
}
