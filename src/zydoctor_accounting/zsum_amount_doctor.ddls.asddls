@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum total amount for doctor'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSUM_AMOUNT_DOCTOR
  as select from ZHIMS_I_DOC_FEES_HD
{
  key    uuid,
  key    _feesitem.doctorid,
  key    _feesitem.doctorname,
         _feesitem.cukyfield,
         @Semantics.amount.currencyCode: 'cukyfield'
         sum(_feesitem.billcharge) as Totalbillcharge,
         @Semantics.amount.currencyCode: 'cukyfield'
         sum(_feesitem.grossamt)   as TotalGross,
         @Semantics.amount.currencyCode: 'cukyfield'
         sum(_feesitem.tds)        as TotalTds,
         @Semantics.amount.currencyCode: 'cukyfield'
         sum(_feesitem.netamt)     as TotalNet

}
group by
  uuid,
  _feesitem.doctorid,
  _feesitem.cukyfield,
  _feesitem.doctorname
